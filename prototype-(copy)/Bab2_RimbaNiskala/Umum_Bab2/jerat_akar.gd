# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# JERAT AKAR (Bab 2 Adegan 3 & 5): pengganti "mengalahkan mutan" (revisi dosen, pola "potong & kurung" Bab 1).
# Lingkar akar di lantai (origin = lantai di tepi kiri, lebar `lebar`). Di tiang kanan ada 3 SIMPUL PENAHAN.
#   - Simpul penahan hanya bisa ditebas Sword Saber saat ada Mutan Adaptif GOYAH di dalam lingkar jerat.
#   - 3 simpul putus -> sangkar akar (anak "Sangkar", akar_tumbuh.gd) tumbuh menutup -> mutan.lenyap() (debu energi terserap akar).
#   - Jerat yang sudah dipakai tidak bisa dipakai lagi.
# Anak (dibuat generator): Sangkar (Node2D berisi akar_tumbuh), Penahan (Node2D: Simpul1..3 Sprite2D), Cahaya (PointLight2D).
extends Node2D

signal dijerat(mutan)
signal ditolak
signal satu_putus(sisa)

const BUNYI_PUTUS := [preload("res://SFX/Environment/wood_creak_01.wav"), preload("res://SFX/Environment/wood_creak_02.wav")]
const BUNYI_TOLAK := preload("res://SFX/Environment/metal_clang_02.wav")
const BUNYI_TUTUP := preload("res://SFX/Environment/rubble_fall_02.wav")

@export var lebar := 120.0
@export var titik_penahan := Vector2(136, -38)       # lokal: letak simpul penahan (tiang kanan)

var terpakai := false
var sisa := 3
var _t := 0.0
var _goyang := 0.0

@onready var penahan: Node2D = $Penahan
@onready var cahaya: PointLight2D = $Cahaya

func _ready() -> void:
	add_to_group("bisa_ditebas")
	add_to_group("jerat_akar")
	set_meta("titik_tebas", titik_penahan)

func berisi_x(x: float) -> bool:
	return x > global_position.x + 6.0 and x < global_position.x + lebar - 6.0

## Mutan Adaptif yang goyah di dalam jerat (atau null).
func mutan_di_dalam():
	for m in get_tree().get_nodes_in_group("mutan_adaptif"):
		if is_instance_valid(m) and m.bisa_dijerat() and berisi_x(m.global_position.x):
			return m
	return null

func boleh() -> bool:
	return not terpakai and mutan_di_dalam() != null

func ditebas(_saber) -> void:
	if terpakai or sisa <= 0:
		return
	if not boleh():
		_goyang = 0.3
		_bunyi(BUNYI_TOLAK, -10.0)
		ditolak.emit()
		return
	sisa -= 1
	var s := penahan.get_node_or_null("Simpul%d" % (3 - sisa)) as CanvasItem
	if s:
		var tw := create_tween()
		tw.tween_property(s, "modulate", Color(2, 2, 2, 1), 0.06)
		tw.tween_property(s, "modulate:a", 0.0, 0.3)
	_bunyi(BUNYI_PUTUS[sisa % 2], -4.0)
	satu_putus.emit(sisa)
	if sisa <= 0:
		_tutup()

func _tutup() -> void:
	terpakai = true
	remove_from_group("bisa_ditebas")
	var m = mutan_di_dalam()
	_bunyi(BUNYI_TUTUP, -6.0)
	for a in get_node("Sangkar").get_children():
		if a.has_method("tumbuh_ke"):
			a.tumbuh_ke(1.0, 0.6)
	if m:
		var tengah := global_position.x + lebar / 2.0
		m.create_tween().tween_property(m, "global_position:x", tengah, 0.4)
		m.lenyap()
		dijerat.emit(m)
	create_tween().tween_property(cahaya, "energy", 0.15, 2.0)

func _process(delta: float) -> void:
	_t += delta
	if terpakai:
		return
	var siap := boleh()
	_goyang = maxf(_goyang - delta, 0.0)
	penahan.position.x = sin(_t * 60.0) * 2.0 if _goyang > 0.0 else 0.0
	# simpul penahan berdenyut saat siap ditebas (ada mutan goyah di dalam)
	for i in 3:
		var s := penahan.get_node_or_null("Simpul%d" % (i + 1)) as CanvasItem
		if s and s.modulate.a > 0.05:
			s.modulate = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(2.0, 1.8, 0.8, 1.0), (0.5 + 0.5 * sin(_t * 8.0)) if siap else 0.0)
	cahaya.energy = (0.7 + 0.3 * sin(_t * 8.0)) if siap else 0.35

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = s
	p.volume_db = db
	p.max_distance = 700.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
