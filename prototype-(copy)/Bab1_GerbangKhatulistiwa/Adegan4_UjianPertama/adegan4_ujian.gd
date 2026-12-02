# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 1 - ADEGAN 4: UJIAN PERTAMA  (gameplay, Aula Utama Karantina) - Usulan A "potong & kurung" (revisi dosen: tanpa pertarungan)
# Naskah: storyline Bab 1 Adegan 4. Urutan:
#   1. Pintu otomatis terbuka ke aula luas. Cahaya merah memenuhi ruangan; tiga mutan awal bangkit dari bayang-bayang.
#      NARA / AKSA "Alya, tetap di belakangku." / ALYA. Alya berjaga di langkan dekat pintu (jaga_di).
#   2. Prompt [Shift] Perfect Dodge (teks naskah) + NARA (pola serangan; dialog persis naskah).
#   3. DIGANTI (bertarung melawan tiga mutan): mutan 1 mengejar; setelah satu terjangan dihindari, tujuan: pancing
#      mutan ke sel lubang di lantai (menerjang ke arah Aksa di seberang lubang -> terperosok & pusing) -> tebas 3 kabel
#      -> jeruji menutup lubang (jadi lantai). Setelah sel pertama, dua mutan lain ikut mengejar. 3 sel = selesai.
#   4. DIGANTI ("setelah musuh terakhir mati"): setelah jeruji sel terakhir menutup, energi pedang mereda perlahan.
#      AKSA / ALYA / AKSA / NARA (tersenyum bangga) / AKSA / NARA.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const BUNYI_ALARM := preload("res://SFX/UI/error_02.wav")

@export var tujuan_lewati := "Hindari terjangan mutan"                     # BUKAN dari naskah (teks HUD)
@export var tujuan_sel := "Pancing mutan ke sel lantai (%d/3)"            # BUKAN dari naskah (teks HUD)
@export var tujuan_akhir := "Cari akses lift menuju Rimba Niskala"        # BUKAN dari naskah (teks HUD)
## Adegan 5 (Pintu Rimba): true = pintu di ujung aula terbuka setelah ujian selesai (false = tetap terkunci).
@export var adegan5_siap := true

@onready var mutan := [get_node("../Aula/Mutan1"), get_node("../Aula/Mutan2"), get_node("../Aula/Mutan3")]
@onready var sel := [get_node("../Aula/Sel1"), get_node("../Aula/Sel2"), get_node("../Aula/Sel3")]
@onready var merah := [get_node("../Aula/Merah0"), get_node("../Aula/Merah1"), get_node("../Aula/Merah2"), get_node("../Aula/Merah3")]
@onready var titik_alya: Node2D = get_node("../Aula/TitikAlya")

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var _sin
var mulai := false
var selesai := false
var terkurung := 0
var _fase_sel := false
var _t := 0.0

func _ready() -> void:
	_akar = get_parent()
	get_node("../Aula/PemicuMasuk").body_entered.connect(_masuk)
	for s in sel:
		s.terkurung.connect(_satu_terkurung)
	for m in mutan:
		m.dihindari.connect(_terjangan_dihindari)
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(delta: float) -> void:
	_t += delta
	if mulai and not selesai:
		for i in merah.size():          # lampu darurat merah berdenyut
			merah[i].energy = 0.75 + 0.25 * sin(_t * 3.0 + i)
	# tujuan sel juga terpasang bila Aksa sudah melewati mutan pertama tanpa menghindar
	if mulai and not _fase_sel and _pemain and _pemain.global_position.x + 70.0 > sel[0].global_position.x - 60.0:
		_mulai_fase_sel()

# ------------------------------------------------------------------ ALUR
func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	var a3 = get_node("../Adegan3")
	if not a3.selesai:
		return
	mulai = true
	_pemain.terkunci = true
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	# cahaya merah memenuhi ruangan; tiga mutan bangkit dari bayang-bayang
	_bunyi(BUNYI_ALARM, -10.0)
	for l in merah:
		create_tween().tween_property(l, "energy", 0.9, 1.2)
	for i in mutan.size():
		mutan[i].bangkit(1.2)
		await _tunggu(0.45)
	await _tunggu(0.8)
	await Percakapan.putar(self, [
		"NARA|Tiga target mendekat. Mereka bergerak merespons suara dan fluktuasi energi.",
		"AKSA|Alya, tetap di belakangku.",
		"ALYA|Jangan khawatirkan aku, aku bisa menjaga diriku sendiri. Pikirkan saja bagaimana cara tidak terbunuh!",
	])
	if _alya:
		_alya.jaga_di(titik_alya.global_position)       # Alya berjaga di langkan dekat pintu
	var a3_saber = get_node("../Adegan3").saber
	if a3_saber:
		a3_saber.nyalakan()
	# tutorial tempur lanjutan -> Perfect Dodge (teks prompt dari naskah)
	_petunjuk("[Shift] Menghindar tepat sebelum serangan musuh untuk melakukan Perfect Dodge", false)
	var p = _p_aktif
	await Percakapan.putar(self, ["NARA|Aksa, perhatikan pola serangan mereka. Hindari saat kristal di tubuh mereka menyala terang, lalu serang dari titik butanya!"])
	_sin.bilah(false)
	_pemain.terkunci = false
	_atur_tujuan(tujuan_lewati)
	mutan[0].kejar(true)
	await _tunggu(5.0)
	if is_instance_valid(p):
		p.tutup()

func _terjangan_dihindari(_sempurna: bool) -> void:
	if not _fase_sel:
		await _tunggu(1.0)
		_mulai_fase_sel()

func _mulai_fase_sel() -> void:
	if _fase_sel:
		return
	_fase_sel = true
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == tujuan_lewati:
		hud.selesai()
		await _tunggu(2.6)
	_atur_tujuan(tujuan_sel % terkurung)
	_petunjuk("Lompati lubang sel, tunggu mutan menerjang ke arahmu", false, 5.0)

func _satu_terkurung(_m) -> void:
	terkurung += 1
	if terkurung == 1:
		mutan[1].kejar(true)
		mutan[2].kejar(true)
	if terkurung < 3:
		_atur_tujuan(tujuan_sel % terkurung)
		return
	if selesai:
		return
	selesai = true
	_tutup_petunjuk()
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	# energi dari pedang mereda perlahan; lampu merah padam
	var a3_saber = get_node("../Adegan3").saber
	if a3_saber:
		a3_saber.redupkan(0.15, 2.5)
	for l in merah:
		create_tween().tween_property(l, "energy", 0.0, 2.5)
	await _tunggu(2.2)
	_pemain.terkunci = true
	await Percakapan.putar(self, ["AKSA|Selesai."])                 # (mengatur napas)
	await Percakapan.putar(self, [
		"ALYA|Kau bergerak seperti penari, Aksa. Atau... seperti orang yang sering dikejar-kejar anjing di ruang observasi.",
		"AKSA|Kalau anjing itu punya gigi kristal, mungkin perbandingannya pas.",
	])
	if _nara:
		_nara.menyala_penuh(3.0)                                    # (tersenyum bangga)
	await Percakapan.putar(self, [
		"NARA|Kau melakukannya dengan sangat baik, Aksa. Luka-luka kecil akan sembuh berkat Resonansimu. Jangan paksakan dirimu.",
		"AKSA|Nara, kau aneh. Terkadang kau bicara seperti sistem militer, tapi terkadang kau... sangat perhatian.",
		"NARA|Tugasku adalah memastikan kau selamat sampai akhir.",
	])
	if _alya:
		_alya.jaga_di(null)
	_pemain.terkunci = false
	await _tunggu(0.8)
	_atur_tujuan(tujuan_akhir)
	if adegan5_siap:
		var pintu := get_node("../Aula/PintuRimba")
		PintuGeser.buka(pintu.get_node("Daun"), 1.0)
		(pintu.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)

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
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, true, false, true).timeout
