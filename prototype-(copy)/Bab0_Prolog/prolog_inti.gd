# PROLOG (Bab 0) - seluruhnya LAYAR TEKS (gaya 1, keputusan tim 6 Des 2026), lalu langsung Bab 1.
# Adegan 1 (Inti Aksara, 3170), Adegan 2 (Pulang), Adegan 3-7 (Saranjana 3187, versi ringkas) sebagai teks di layar hitam.
# Isi: Adegan1_IntiAksara/adegan1_teks.gd, Adegan2_Pulang/adegan2_teks.gd, Adegan3_7_Saranjana/adegan3_7_teks.gd.
# Mesin: Umum_Prolog/layar_teks.gd. [E] lanjut, tahan [E] = lewati -> Bab 1 Adegan 1. Tombol [Mulai] di menu membuka scene ini.
extends Node2D

const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const LayarTeks = preload("res://Bab0_Prolog/Umum_Prolog/layar_teks.gd")
const Adegan1 = preload("res://Bab0_Prolog/Adegan1_IntiAksara/adegan1_teks.gd")
const Adegan2 = preload("res://Bab0_Prolog/Adegan2_Pulang/adegan2_teks.gd")
const Adegan3_7 = preload("res://Bab0_Prolog/Adegan3_7_Saranjana/adegan3_7_teks.gd")
const AMB := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")

@export var scene_berikut := "res://Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn"

var sin
var layar
var amb: AudioStreamPlayer
var _pindah := false

func _ready() -> void:
	Aksi.pastikan()
	layar = LayarTeks.new()
	add_child(layar)
	sin = Sinematik.new()
	add_child(sin)
	sin.boleh_lewati = true
	sin.minta_lewati.connect(_lanjut)
	amb = AudioStreamPlayer.new()
	amb.stream = AMB
	amb.volume_db = -18.0
	amb.finished.connect(amb.play)
	add_child(amb)
	amb.play()
	_jalankan.call_deferred()

func _jalankan() -> void:
	await layar.mainkan(Adegan1.NASKAH)
	if _pindah:
		return
	create_tween().tween_property(amb, "volume_db", -60.0, 1.5)
	await layar.mainkan(Adegan2.NASKAH)
	if _pindah:
		return
	await layar.mainkan(Adegan3_7.NASKAH)
	_lanjut()

func _lanjut() -> void:
	if _pindah:
		return
	_pindah = true
	layar.hentikan()
	sin.boleh_lewati = false
	create_tween().tween_property(layar.musik, "volume_db", -60.0, 0.8)
	await sin.pudar(false, 0.8)
	if is_inside_tree():
		get_tree().change_scene_to_file(scene_berikut)
