# PROLOG (Bab 0) - pembuka versi LAYAR TEKS (gaya 1, keputusan tim 6 Des 2026):
# Adegan 1 (Inti Aksara, 3170) lalu Adegan 2 (Pulang, Dermaga Saranjana) sebagai teks di layar hitam.
# Isi: Adegan1_IntiAksara/adegan1_teks.gd, Adegan2_Pulang/adegan2_teks.gd. Mesin: Umum_Prolog/layar_teks.gd.
# [E] lanjut, tahan [E] = lewati. Dibuka dari tombol [Prolog] di menu (meta "prolog_teks_ke_menu") -> kembali ke menu.
# Tombol [Mulai] langsung ke Adegan 3 (prolog_saranjana.tscn), tanpa layar teks (keputusan tim 7 Des 2026).
extends Node2D

const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const LayarTeks = preload("res://Bab0_Prolog/Umum_Prolog/layar_teks.gd")
const Adegan1 = preload("res://Bab0_Prolog/Adegan1_IntiAksara/adegan1_teks.gd")
const Adegan2 = preload("res://Bab0_Prolog/Adegan2_Pulang/adegan2_teks.gd")
const AMB := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const LatarProlog = preload("res://Bab0_Prolog/Umum_Prolog/latar_prolog.gd")

@export var scene_berikut := "res://Bab0_Prolog/prolog_saranjana.tscn"
@export var scene_menu := "res://Scene/opening.tscn"

var sin
var layar
var latar
var amb: AudioStreamPlayer
var _pindah := false

func _ready() -> void:
	Aksi.pastikan()
	latar = LatarProlog.new()
	add_child(latar)
	layar = LayarTeks.new()
	add_child(layar)
	layar.atur_alpha_latar(0.4)       # latar video/parallax terlihat, teks tetap terbaca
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
	await latar.ke_saranjana(1.2)     # Adegan 2: kota Saranjana saat fajar
	await layar.mainkan(Adegan2.NASKAH)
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
		var ke_menu := Engine.has_meta("prolog_teks_ke_menu")
		if ke_menu:
			Engine.remove_meta("prolog_teks_ke_menu")
		get_tree().change_scene_to_file(scene_menu if ke_menu else scene_berikut)
