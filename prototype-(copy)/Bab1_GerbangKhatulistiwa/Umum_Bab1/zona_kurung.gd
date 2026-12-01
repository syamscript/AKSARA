# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# ZONA KURUNG: bilik dekontaminasi (Adegan 3) / sel karantina (Adegan 4). Pengganti "membunuh mutan" (revisi dosen).
# Bentuk (koordinat lokal, origin = lantai di tepi kiri zona):
#   - bukaan di sisi `arah_buka` (-1 kiri, 1 kanan), dinding belakang RENDAH di sisi lain (Aksa bisa melompatinya,
#     mutan tidak) -> mutan yang menerjang ke arah Aksa masuk zona & menabrak dinding belakang lalu pusing.
#   - rana/jeruji di atas bukaan, tertahan kabel (node KabelPenahan). Kabel putus -> rana jatuh -> mutan terkurung.
# Jenis "lubang" (sel Adegan 4): sel berupa lubang di lantai sedalam `kedalaman`. Mutan berhenti di tepi saat berjalan,
#   tetapi terperosok bila MENERJANG melintasinya (pusing di dasar). Jeruji menutup lubang dari atas -> jadi lantai
#   yang bisa dilewati (sel di lantai akan menutup jalan, jadi dipakai lubang).
# Anak (dibuat generator): DindingBelakang (StaticBody2D, khusus bilik), Rana (Node2D: Gambar + Penghalang StaticBody2D)
extends Node2D

signal terkurung(mutan)

const BUNYI_JATUH := preload("res://SFX/Environment/blast_door.wav")

@export var lebar := 128.0
@export_enum("kiri:-1", "kanan:1") var arah_buka := -1
@export var tinggi_rana := 128.0
@export var kabel: NodePath                         # node KabelPenahan yang menahan rana
@export_enum("bilik", "lubang") var jenis := "bilik"
@export var kedalaman := 64.0                       # khusus lubang

var tertutup := false
var mutan_pusing: Node2D = null                     # mutan yang sedang pusing di dalam (boleh ditebas kabelnya)
var penghuni: Node2D = null

@onready var rana: Node2D = $Rana

func _ready() -> void:
	add_to_group("zona_kurung")
	var p := rana.get_node_or_null("Penghalang/Bentuk") as CollisionShape2D
	if p:
		p.disabled = true
	rana.position.y = -tinggi_rana - 8.0             # tersimpan di atas bukaan
	var k := get_node_or_null(kabel)
	if k:
		k.zona = self
		k.putus.connect(tutup)

func x_bukaan() -> float:
	return global_position.x + (0.0 if arah_buka == -1 else lebar)

func x_belakang() -> float:
	return global_position.x + (lebar if arah_buka == -1 else 0.0)

func berisi_x(x: float) -> bool:
	return x > global_position.x and x < global_position.x + lebar

## Dinding yang menghalangi MUTAN (x dunia).
## Bilik: dinding belakang selalu; bukaan hanya setelah tertutup.
## Lubang: tepi lubang menghalangi saat BERJALAN (mutan tidak mau masuk); saat menerjang tidak (terperosok).
func dinding_mutan(terjang := false) -> Array:
	if jenis == "lubang":
		if tertutup or terjang:
			return []
		return [global_position.x + 2.0, global_position.x + lebar - 2.0]
	var d := [x_belakang()]
	if tertutup:
		d.append(x_bukaan())
	return d

## Boleh menebas kabel? Hanya saat ada mutan pusing di dalam zona.
func boleh_ditebas() -> bool:
	return not tertutup and mutan_pusing != null and is_instance_valid(mutan_pusing) and mutan_pusing.sedang_pusing()

func tutup() -> void:
	if tertutup:
		return
	tertutup = true
	var s := AudioStreamPlayer.new()
	s.stream = BUNYI_JATUH
	s.volume_db = -4.0
	add_child(s)
	s.play()
	var tw := create_tween()
	tw.tween_property(rana, "position:y", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	var p := rana.get_node_or_null("Penghalang/Bentuk") as CollisionShape2D
	if p:
		p.set_deferred("disabled", false)
	# mutan yang ada di dalam zona ikut terkurung
	for m in get_tree().get_nodes_in_group("mutan_kristal"):
		if berisi_x(m.global_position.x):
			penghuni = m
			m.kurung(self)
			terkurung.emit(m)
			break
