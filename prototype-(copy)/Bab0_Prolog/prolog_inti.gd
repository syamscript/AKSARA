# PROLOG (Bab 0) - sinematik pembuka: Adegan 1 (Inti Aksara, 3170) lalu Adegan 2 (Pulang, Dermaga Saranjana).
# Sinematik penuh (tanpa kendali pemain). Tahan [E] untuk melewati -> langsung ke Adegan 3 (prolog_saranjana.tscn).
# Tombol [Mulai] di menu membuka scene ini (Script/opening.gd).
extends Node2D

const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const AMB := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")

@export var scene_berikut := "res://Bab0_Prolog/prolog_saranjana.tscn"

var sin
var amb: AudioStreamPlayer
var musik: AudioStreamPlayer
var _pindah := false

func _ready() -> void:
	Aksi.pastikan()
	sin = Sinematik.new()
	add_child(sin)
	sin.langsung_hitam()
	sin.bilah(true, 0.01)
	sin.boleh_lewati = true
	sin.minta_lewati.connect(_lanjut)
	amb = AudioStreamPlayer.new()
	amb.stream = AMB
	amb.volume_db = -16.0
	amb.finished.connect(amb.play)
	add_child(amb)
	amb.play()
	musik = AudioStreamPlayer.new()
	musik.volume_db = -60.0
	add_child(musik)
	_jalankan.call_deferred()

func _jalankan() -> void:
	await get_node("Adegan1").mainkan()
	if _pindah:
		return
	await get_node("Adegan2").mainkan()
	_lanjut()

## Putar musik dengan masuk perlahan (dipakai adegan).
func putar_musik(s: AudioStream, db := -12.0, lama := 2.0) -> void:
	musik.stream = s
	musik.volume_db = -40.0
	musik.play()
	create_tween().tween_property(musik, "volume_db", db, lama)

func hentikan_musik(lama := 1.5) -> void:
	create_tween().tween_property(musik, "volume_db", -60.0, lama)

func _lanjut() -> void:
	if _pindah:
		return
	_pindah = true
	sin.boleh_lewati = false
	await sin.pudar(false, 0.8)
	if is_inside_tree():
		get_tree().change_scene_to_file(scene_berikut)
