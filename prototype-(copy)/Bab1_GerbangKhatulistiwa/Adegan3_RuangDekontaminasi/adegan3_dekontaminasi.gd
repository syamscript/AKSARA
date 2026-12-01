# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 1 - ADEGAN 3: RUANG DEKONTAMINASI  (sinematik -> gameplay)  - Usulan A "potong & kurung" (revisi dosen: tanpa pertarungan)
# Naskah: storyline Bab 1 Adegan 3. Urutan:
#   0. Pintu dekontaminasi terbuka setelah peringatan Nara (Adegan 2); masuk -> pintu menutup di belakang.
#   1. Ruangan bundar besar; mayat penjaga memegang gagang logam. Mutan kristal jatuh dari ventilasi di belakang Aksa.
#      ALYA (mundur) "Aksa, di belakangmu!" -> waktu melambat + prompt [Shift]: AKSA (menghindar) "Gerakannya lebih lambat..."
#   2. Mutan menerjang; Aksa berguling ke mayat penjaga & mengambil gagang. Prompt [Klik Kiri]: bilah energi biru menyala
#      (kilat menyilaukan mutan) -> "SWORD SABER DIPEROLEH". NARA / AKSA.
#   3. DIGANTI (tutorial serangan 3 hit): pancing mutan menerjang ke dalam bilik dekontaminasi (Aksa di balik dinding kaca
#      rendah) -> mutan menabrak kaca & pusing -> tebas 3 kabel penahan -> rana jatuh -> mutan terkurung (bukan melebur).
#   4. ALYA / AKSA / NARA ("Simpan senjatamu"). Bilah dipadamkan. Pintu ke aula terbuka.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const SwordSaber = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/sword_saber.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const BUNYI_JATUH := preload("res://SFX/Player/land_heavy_02.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_KILAT := preload("res://SFX/Resonansi/resonance_activate.wav")

@export var tujuan_bilik := "Pancing mutan ke dalam bilik dekontaminasi"   # BUKAN dari naskah (teks HUD)
@export var tujuan_akhir := "Masuki aula utama"                            # BUKAN dari naskah (teks HUD)
@export var x_berhenti := 3730.0        # kaki Aksa saat mutan jatuh
@export var x_mayat := 3862.0           # kaki Aksa setelah berguling ke mayat penjaga

@onready var pintu_masuk: Node2D = get_node("../Koridor/PintuDekontaminasi")
@onready var ventilasi: Node2D = get_node("../Dekontaminasi/Ventilasi")
@onready var mutan = get_node("../Dekontaminasi/Mutan")
@onready var bilik = get_node("../Dekontaminasi/Bilik")
@onready var kabel = get_node("../Dekontaminasi/KabelBilik")
@onready var gagang: Line2D = get_node("../Dekontaminasi/Gagang")
@onready var pintu_aula: Node2D = get_node("../Dekontaminasi/PintuAula")

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var _sin
var saber
var pintu_terbuka := false
var mulai := false
var selesai := false
var _petunjuk_tebas := false
var _petunjuk_pusing := false

func _ready() -> void:
	_akar = get_parent()
	SwordSaber.pastikan_aksi()
	get_node("../Dekontaminasi/PemicuMasuk").body_entered.connect(_masuk)
	bilik.terkurung.connect(_terkurung)
	kabel.ditolak.connect(_kabel_ditolak)
	mutan.pusing_dimulai.connect(_mutan_pusing)
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(_d: float) -> void:
	# pintu dekontaminasi terbuka setelah peringatan Nara (akhir Adegan 2) saat Aksa mendekat
	if pintu_terbuka or _pemain == null:
		return
	var a2 = get_node("../Adegan2")
	if a2.peringatan_selesai and _kaki().x > pintu_masuk.global_position.x - 120.0:
		pintu_terbuka = true
		_bunyi(BUNYI_PINTU, -6.0)
		PintuGeser.buka(pintu_masuk.get_node("Daun"), 1.0)
		(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
		var hud = get_tree().get_first_node_in_group("tujuan_hud")
		if hud:
			hud.selesai()

# ------------------------------------------------------------------ ALUR
func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	mulai = true
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	_tutup_pintu_masuk()
	if _alya and _alya.global_position.x < pintu_masuk.global_position.x + 40.0:
		_alya.global_position = Vector2(pintu_masuk.global_position.x + 90.0, 612.0)
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	# Aksa melangkah ke tengah ruangan, menatap mayat penjaga
	await _jalan_ke(x_berhenti)
	await _tunggu(0.6)
	# 1 - mutan kristal jatuh dari ventilasi di belakang Aksa
	mutan.global_position = ventilasi.global_position + Vector2(0, 30)
	mutan.modulate = Color.WHITE
	mutan.keadaan = mutan.Keadaan.DIAM
	var tw := create_tween()
	tw.tween_property(mutan, "global_position:y", 640.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_bunyi(BUNYI_JATUH, -2.0)
	_guncang()
	if _alya:
		_alya.pergi_ke(_alya.global_position.x - 40.0, 0.8)        # (mundur)
	await Percakapan.putar(self, ["ALYA|Aksa, di belakangmu!"])
	if _alya:
		_alya.lepas_arahan()
	# AKSA (menghindar): waktu melambat, prompt [Shift]
	mutan.keadaan = mutan.Keadaan.BERSIAP
	mutan.set("_sisa", 99.0)
	mutan.set("_terang", 1.0)
	Engine.time_scale = 0.25
	_petunjuk("[Shift] Menghindar")
	_pemain.terkunci = false
	_pemain.boleh_menghindar = true
	_pemain.facing = "walk_R"
	await _pemain.menghindar_dimulai
	Engine.time_scale = 1.0
	_tutup_petunjuk()
	await _tunggu(0.35)
	_pemain.terkunci = true
	mutan.keadaan = mutan.Keadaan.DIAM
	await Percakapan.putar(self, ["AKSA|Gerakannya lebih lambat dari yang di atas, tapi..."])
	# 2 - mutan menerjang; Aksa berguling ke mayat penjaga & mengambil gagang logam
	mutan.terjang_ke(_kaki().x - 40.0)
	_pemain.menghindar = true                      # berguling = tidak terkena
	await _berguling_ke(x_mayat)
	gagang.visible = false
	saber = SwordSaber.new()
	_pemain.add_child(saber)
	saber.visible = true
	_pemain.menghindar = false
	mutan.diam()
	await _tunggu(0.4)
	_petunjuk("[Klik Kiri] Nyalakan Sword Saber")          # DIGANTI: naskah "[Klik Kiri] untuk Serang"
	while Input.is_action_pressed("tebas"):           # tunggu dilepas dulu, lalu ditekan
		await _frame()
	while not Input.is_action_pressed("tebas"):
		await _frame()
	_tutup_petunjuk()
	saber.nyalakan()
	_bunyi(BUNYI_KILAT, -4.0)
	_kilat_layar()
	mutan.silau(80.0)
	await PetunjukLayar.spanduk(self, "SWORD SABER DIPEROLEH", 2.0)
	await Percakapan.putar(self, [
		"NARA|Itu Sword Saber tipe standar. Pegangannya dirancang agar selaras dengan aliran energi penggunanya. Jangan ragu, Aksa! Ayunkan!",
		"AKSA|Baiklah, mari kita coba benda ini!",
	])
	# 3 - tutorial (pengganti serangan 3 hit): pancing ke bilik, tebas 3 kabel penahan
	_sin.bilah(false)
	_pemain.terkunci = false
	_atur_tujuan(tujuan_bilik)
	if _alya:
		_alya.jaga_di(Vector2(pintu_masuk.global_position.x + 120.0, 612.0))   # Alya tetap mundur di dekat pintu
	mutan.kejar(true)
	_petunjuk("Masuk bilik, lompati kaca. Kristal menyala = mutan akan menerjang", false, 6.0)

func _mutan_pusing(z) -> void:
	if z != bilik or _petunjuk_pusing or selesai:
		return
	_petunjuk_pusing = true
	_petunjuk("[Klik Kiri] x3 di kotak kabel: putuskan kabel penahan rana")   # DIGANTI: tutorial serangan 3 hit
	var p = _p_aktif
	while is_instance_valid(p) and not selesai and mutan.sedang_pusing():
		await _frame()
	if is_instance_valid(p):
		p.tutup()
	if not selesai:
		_petunjuk_pusing = false

func _kabel_ditolak() -> void:
	if not _petunjuk_tebas:
		_petunjuk_tebas = true
		_petunjuk("Kabel hanya bisa diputus saat mutan pusing di dalam bilik", false, 3.0)

func _terkurung(_m) -> void:
	if selesai:
		return
	selesai = true
	mutan.kejar(false)
	_tutup_petunjuk()
	if _alya:
		_alya.jaga_di(null)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	await _tunggu(1.2)
	_pemain.terkunci = true
	await Percakapan.putar(self, [
		"ALYA|Wow. Aku tidak tahu uji coba di Sektor 07 termasuk latihan pedang.",
		"AKSA|Gerakanku hanya insting. Seolah-olah... lenganku tahu cara mengayunkannya.",
		"NARA|Tubuhmu menyimpan memori lebih dari yang kau sadari. Simpan senjatamu, Aksa. Ada lebih banyak dari mereka di depan.",
	])
	saber.redupkan(0.0, 0.6)                        # "Simpan senjatamu"
	_pemain.terkunci = false
	# pintu otomatis menuju aula terbuka
	_bunyi(BUNYI_PINTU, -6.0)
	PintuGeser.buka(pintu_aula.get_node("Daun"), 1.0)
	(pintu_aula.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
	await _tunggu(2.4)
	_atur_tujuan(tujuan_akhir)

# ------------------------------------------------------------------ pembantu
## Petunjuk layar: yang baru menutup yang lama. lama > 0 = tutup otomatis.
var _p_aktif = null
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

func _kaki() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)

func _jalan_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	var arah := signf(x - dari)
	aksa.play("walk_R" if arah > 0.0 else "walk_L")
	_pemain.facing = "walk_R" if arah > 0.0 else "walk_L"
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + (x - dari), maxf(absf(x - dari) / 120.0, 0.2))
	_pemain.velocity = Vector2(arah * 60.0, 0)
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	aksa.play("idle")

## Berguling: gerak cepat + sprite berputar sekali (pose berguling = slot tim)
func _berguling_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	var tw := create_tween().set_parallel()
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + (x - dari), 0.4).set_trans(Tween.TRANS_SINE)
	var putar_awal := aksa.rotation
	tw.tween_property(aksa, "rotation", putar_awal + TAU * signf(x - dari), 0.4)
	await tw.finished
	aksa.rotation = 0.0
	_bunyi(preload("res://SFX/Player/cloth_move_01.wav"), -8.0)

func _tutup_pintu_masuk() -> void:
	var daun := pintu_masuk.get_node("Daun") as Sprite2D
	_bunyi(BUNYI_PINTU, -6.0)
	var tinggi := float(daun.texture.get_height())
	var lebar := float(daun.texture.get_width())
	daun.region_enabled = true
	daun.visible = true
	var tw := create_tween()
	tw.tween_method(func(h: float) -> void:
		daun.region_rect = Rect2(0, tinggi - h, lebar, h)
		daun.position.y = -33.0 - tinggi / 2.0 + h / 2.0, 0.0, tinggi, 0.6)
	(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", false)

func _guncang() -> void:
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var tw := create_tween()
	for i in 6:
		tw.tween_property(cam, "offset", Vector2(randf_range(-4, 4), randf_range(-4, 4)), 0.04)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)

func _kilat_layar() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = Color(0.7, 0.95, 1, 0.7)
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

func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, true, false, true).timeout
