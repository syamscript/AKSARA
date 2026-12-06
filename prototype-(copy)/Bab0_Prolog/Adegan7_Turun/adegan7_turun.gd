# PROLOG - ADEGAN 7: TURUN  (sinematik penutup, Lift Tambat-9, 3187)
# Naskah: "Keputusan untuk turun, judul game muncul" - naskah BELUM punya dialog untuk adegan ini, jadi dibuat
# TANPA DIALOG (keputusan tim 5 Des 2026): lift kargo turun di sepanjang tiang tambat, menembus lautan awan; Aksa menatap
# gelang (Nara menyala); langit berubah gelap ke permukaan dunia; judul AKSARA muncul; lanjut ke Bab 1 Adegan 1
# (kabin lift jatuh di Titik Jatuh). Tanda Engine.meta "prolog_selesai" -> tutorial Bab 1 tidak mengulang kontrol dasar.
extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"

const AMB_ANGIN := preload("res://SFX/Ambience/amb_wind_ruins_loop.wav")
const BUNYI_LIFT := preload("res://SFX/Environment/metal_debris_01.wav")
const BUNYI_GELANG := preload("res://SFX/Interaction/nara_comm_open.wav")

@export var jarak_turun := 1950.0
@export var lama_turun := 16.0
@export var turun_penuh := false     # false (keputusan tim 7 Des 2026): Prolog berakhir di lift. Lift mulai turun, layar langsung gelap, judul, Bab 1
@export var bab_berikut := "res://Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn"

var selesai := false

func _ready() -> void:
	_siapkan_dasar.call_deferred()

func mainkan() -> void:
	_pemain.terkunci = true
	var dek := _akar.get_node("Dek")
	var lift := dek.get_node("Lift") as Node2D
	var alya := get_tree().get_first_node_in_group("alya") as Node2D
	if alya == null:
		for n in _akar.get_children():
			if n is CharacterBody2D and n != _pemain:
				alya = n
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.limit_bottom = int(lift.global_position.y + jarak_turun + 260.0)
	_akar.guncangan_jauh = false
	# gerak fisika dihentikan; lift membawa Aksa & Alya turun
	_pemain.set_physics_process(false)
	if alya:
		alya.set_physics_process(false)
		alya.set_process(false)
	var angin := AudioStreamPlayer.new()
	angin.stream = AMB_ANGIN
	angin.volume_db = -30.0
	add_child(angin)
	angin.play()
	create_tween().tween_property(angin, "volume_db", -12.0, 3.0)
	_bunyi(BUNYI_LIFT, -6.0)
	_guncang(3.0)
	_akar.lagu_ke(-12.0, 4.0)
	var tw := create_tween().set_parallel()
	tw.tween_property(lift, "global_position:y", lift.global_position.y + jarak_turun, lama_turun).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_pemain, "global_position:y", _pemain.global_position.y + jarak_turun, lama_turun).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if alya:
		tw.tween_property(alya, "global_position:y", alya.global_position.y + jarak_turun, lama_turun).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not turun_penuh:
		# lift tersentak lalu mulai turun; layar menggelap selagi lift bergerak (tidak ada lift yang diam)
		await _tunggu(1.4)
		var sin0 = _sinematik()
		await sin0.pudar(false, 1.4)
		tw.kill()
		await _judul()
		_akar.lagu_ke(-60.0, 2.0)
		await _tunggu(1.0)
		selesai = true
		Engine.set_meta("prolog_selesai", true)
		if is_inside_tree() and bab_berikut != "":
			get_tree().change_scene_to_file(bab_berikut)
		return
	# Aksa menatap gelang: Nara menyala di atas pergelangan
	await _tunggu(lama_turun * 0.4)
	_hadapkan(true)
	_bunyi(BUNYI_GELANG, -10.0)
	var nara = get_tree().get_first_node_in_group("nara")
	if nara:
		nara.kilat_gelang(3.0)
		nara.menyala_penuh(3.0)
	await tw.finished
	await _tunggu(0.8)
	# judul game
	var sin = _sinematik()
	await sin.pudar(false, 1.6)
	await _judul()
	_akar.lagu_ke(-60.0, 2.0)
	await _tunggu(1.0)
	selesai = true
	Engine.set_meta("prolog_selesai", true)
	if is_inside_tree() and bab_berikut != "":
		get_tree().change_scene_to_file(bab_berikut)

func _judul() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 46
	add_child(lapis)
	var kotak := VBoxContainer.new()
	kotak.size = Vector2(576, 324)
	kotak.alignment = BoxContainer.ALIGNMENT_CENTER
	lapis.add_child(kotak)
	var besar := Label.new()
	besar.text = "AKSARA"
	besar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	besar.add_theme_font_size_override("font_size", 40)
	besar.add_theme_color_override("font_color", Color(0.98, 0.82, 0.45))
	besar.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	kotak.add_child(besar)
	var kecil := Label.new()
	kecil.text = "Prolog · The Child Beneath the World"
	kecil.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kecil.add_theme_font_size_override("font_size", 8)
	kecil.add_theme_color_override("font_color", Color(0.6, 0.92, 0.86))
	kotak.add_child(kecil)
	kotak.modulate.a = 0.0
	var tw := kotak.create_tween()
	tw.tween_property(kotak, "modulate:a", 1.0, 1.4)
	tw.tween_interval(3.0)
	tw.tween_property(kotak, "modulate:a", 0.0, 1.2)
	await tw.finished
