# SIMPUL ARENA Sanctum Akar (Bab 2 Adegan 6): tahan [E] selama `lama` detik saat simpul SIAP untuk menyalurkan Resonansi.
# Keadaan: MATI (abu-abu), SIAP (berdenyut hijau, hanya saat jeda serangan Penjaga), TERTUTUP (ungu, ditutup Penjaga),
# NYALA (terang, sudah dipakai). Lingkar kemajuan digambar script.
# Anak: Gambar (Sprite2D), Cahaya (PointLight2D), Prompt (Sprite2D).
extends Node2D

signal terisi(simpul)

enum Keadaan { MATI, SIAP, TERTUTUP, NYALA }

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const BUNYI_ISI := preload("res://SFX/Interaction/resonance_charge_01.wav")
const BUNYI_PENUH := preload("res://SFX/Resonansi/resonance_note_6.wav")

@export var lama := 1.0
@export var jangkau := Vector2(44.0, 90.0)       # jarak kaki Aksa dari simpul (x, ke bawah)

var keadaan := Keadaan.MATI
var isi := 0.0
var _t := 0.0
var _pemain: CharacterBody2D
var _suara: AudioStreamPlayer

@onready var gambar: Sprite2D = $Gambar
@onready var cahaya: PointLight2D = $Cahaya
@onready var prompt: CanvasItem = $Prompt

func _ready() -> void:
	add_to_group("petunjuk_aksi")
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.stream = BUNYI_ISI
	_suara.volume_db = -10.0
	add_child(_suara)
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m

func atur(k: Keadaan) -> void:
	keadaan = k
	isi = 0.0
	queue_redraw()

func _dekat() -> bool:
	if _pemain == null:
		var sc := get_tree().current_scene
		_pemain = sc.find_child("Player", true, false) as CharacterBody2D if sc else null
		if _pemain == null:
			return false
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	var kaki := s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	var d := kaki - global_position
	return absf(d.x) < jangkau.x and d.y > -10.0 and d.y < jangkau.y

func sedang_dekat() -> bool:
	return keadaan == Keadaan.SIAP and _dekat()

## Dipakai alat uji: isi penuh tanpa input.
func isi_penuh() -> void:
	if keadaan == Keadaan.SIAP:
		_penuh()

func _penuh() -> void:
	keadaan = Keadaan.NYALA
	isi = 0.0
	_suara.stop()
	var p := AudioStreamPlayer.new()
	p.stream = BUNYI_PENUH
	p.volume_db = -4.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	queue_redraw()
	terisi.emit(self)

func _process(delta: float) -> void:
	_t += delta
	var dekat := _dekat()
	prompt.visible = false
	if keadaan == Keadaan.SIAP:
		if dekat and Input.is_action_pressed("interaksi") and not Aksi.terkunci(self):
			if not _suara.playing:
				_suara.play()
			isi += delta
			if isi >= lama:
				_penuh()
		else:
			isi = maxf(isi - delta * 2.0, 0.0)
			if isi <= 0.0 and _suara.playing:
				_suara.stop()
		queue_redraw()
	var d := 0.5 + 0.5 * sin(_t * 7.0)
	match keadaan:
		Keadaan.MATI:
			gambar.modulate = Color(0.55, 0.58, 0.6)
			cahaya.energy = 0.05
			cahaya.color = Color(0.45, 1, 0.8)
		Keadaan.SIAP:
			gambar.modulate = Color(0.8, 1.0, 0.85).lerp(Color(1.4, 1.8, 1.4), d)
			cahaya.energy = 0.4 + 0.6 * d
			cahaya.color = Color(0.45, 1, 0.8)
		Keadaan.TERTUTUP:
			gambar.modulate = Color(0.8, 0.5, 1.3)
			cahaya.energy = 0.35
			cahaya.color = Color(0.7, 0.4, 1.0)
		Keadaan.NYALA:
			gambar.modulate = Color(1.5, 1.9, 1.7)
			cahaya.energy = 1.0
			cahaya.color = Color(0.5, 1, 0.9)

func _draw() -> void:
	if keadaan == Keadaan.SIAP and isi > 0.0:
		draw_arc(Vector2.ZERO, 16.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(isi / lama, 0.0, 1.0), 24, Color(1, 0.95, 0.6), 2.5)
