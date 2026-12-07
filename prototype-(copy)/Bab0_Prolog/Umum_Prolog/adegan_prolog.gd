# Dasar script adegan Prolog: pembantu yang dipakai bersama (petunjuk layar, gerak Aksa saat sinematik, bunyi, tunggu).
# Script adegan: extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"
extends Node2D

const EfekResonansi = preload("res://Bab0_Prolog/Umum_Prolog/efek_resonansi.gd")
const GerakAman = preload("res://Umum/Gerak/gerak_aman.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")

var _akar: Node2D
var _pemain: CharacterBody2D
var _sin
var _p_aktif = null

func _siapkan_dasar() -> void:
	_akar = get_parent()
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	Aksi.pastikan()

## Petunjuk layar: yang baru menutup yang lama. lama > 0 = tutup otomatis.
func _petunjuk(teks: String, kedip := true, lama := 0.0) -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()
	var p = PetunjukLayar.tampil(self, teks, kedip)
	_p_aktif = p
	if lama > 0.0:
		await _tunggu(lama)
		if is_instance_valid(p):
			p.tutup()

func _tutup_petunjuk() -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()
	_p_aktif = null

func _sinematik() -> Node:
	if _sin == null or not is_instance_valid(_sin):
		_sin = Sinematik.new()
		add_child(_sin)
	return _sin

## Kaki Aksa (titik di lantai).
func _kaki() -> Vector2:
	return _pemain.global_position + Vector2(70, 142)

func _jalan_ke(x: float, kecepatan := 120.0) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	if absf(x - dari) < 2.0:
		return
	var arah := signf(x - dari)
	aksa.play("walk")                                       # sprite Aksa baru: "walk" + flip_h
	aksa.flip_h = arah < 0.0
	_pemain.facing = "kanan" if arah > 0.0 else "kiri"
	var dx := GerakAman.dx_aman(_pemain, x - dari)          # jangan menembus dinding
	_pemain.set("_aksi_sisa", absf(dx) / kecepatan + 0.1)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + dx, maxf(absf(dx) / kecepatan, 0.2))
	await tw.finished
	_pemain.set("_aksi_sisa", 0.0)
	aksa.play("idle")

func _hadapkan(kanan: bool) -> void:
	_pemain.facing = "kanan" if kanan else "kiri"
	(_pemain.get_node("Aksa") as AnimatedSprite2D).flip_h = not kanan

## Berguling (menghindar): gerak cepat + sprite berputar sekali.
func _berguling_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	var dx := GerakAman.dx_aman(_pemain, x - dari)          # jangan menembus dinding
	var tw := create_tween().set_parallel()
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + dx, 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(aksa, "rotation", TAU * signf(x - dari), 0.4)
	await tw.finished
	aksa.rotation = 0.0
	_bunyi(preload("res://SFX/Player/cloth_move_01.wav"), -8.0)

## Resonansi: pola aksara emas menjalar dari telapak ke lengan Aksa (BENTUK SEDERHANA digambar script, sementara
## sampai ada efek dari tim). Mengembalikan node efek; panggil .queue_free() atau biarkan memudar sendiri (lama > 0).
func _resonansi_lengan(lama := 2.0) -> Node2D:
	# Resonansi di tangan Aksa: cincin emas, titik aksara mengorbit, guratan berdenyut, serbuk cahaya (efek_resonansi.gd)
	var kaki_lokal := Vector2(70, 142) / _pemain.scale
	var arah := 1.0 if _pemain.facing == "kanan" else -1.0
	var efek := EfekResonansi.new()
	efek.arah = arah
	efek.kaki_lokal = kaki_lokal
	efek.z_index = 6
	efek.scale = Vector2.ONE / _pemain.scale             # digambar dalam piksel dunia
	efek.position = kaki_lokal + Vector2(14 * arah, -28) / _pemain.scale.x
	_pemain.add_child(efek)
	var cahaya := PointLight2D.new()
	cahaya.texture = preload("res://Umum/Cahaya/cahaya_radial.tres")
	cahaya.color = Color(1.0, 0.8, 0.3)
	cahaya.energy = 0.0
	cahaya.texture_scale = 1.0
	efek.add_child(cahaya)
	var tw := create_tween()
	tw.tween_property(cahaya, "energy", 1.6, 0.4)
	tw.parallel().tween_property(efek, "kuat", 1.0, 0.4)
	if lama > 0.0:
		tw.tween_interval(lama)
		tw.tween_property(efek, "modulate:a", 0.0, 0.6)
		tw.tween_callback(efek.queue_free)
	return efek

func _guncang(kuat := 4.0) -> void:
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var tw := create_tween()
	for i in 6:
		tw.tween_property(cam, "offset", Vector2(randf_range(-kuat, kuat), randf_range(-kuat, kuat)) * float(Engine.get_meta("getaran", 1.0)), 0.04)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)

func _kilat_layar(warna := Color(1, 0.95, 0.8, 0.7)) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = warna
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.5)
	tw.tween_callback(lapis.queue_free)

func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false, false, true).timeout
