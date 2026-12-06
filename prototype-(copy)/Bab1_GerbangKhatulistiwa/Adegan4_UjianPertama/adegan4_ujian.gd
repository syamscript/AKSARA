# BAB 1 - ADEGAN 4: UJIAN PERTAMA  (gameplay, Aula Utama Karantina) - Fight Mode mengetik
# Naskah: storyline Bab 1 Adegan 4. Urutan:
#   1. Pintu otomatis terbuka ke aula luas. Cahaya merah memenuhi ruangan; satu mutan (golem kristal) bangkit dari
#      bayang-bayang (naskah: tiga mutan; dikurangi jadi satu - keputusan tim 5 Des 2026). NARA / AKSA "Alya, tetap di belakangku." / ALYA. Alya berjaga di langkan dekat pintu (jaga_di).
#   2. Prompt menghindar (tanpa Perfect Dodge) + NARA (pola serangan).
#   3. Bertarung melawan satu mutan: satu FIGHT MODE (Umum_Bab1/fight_mode.gd). Bertahan = ketik HINDAR;
#      berhasil = Aksa mundur menghindar lalu maju lagi. Tidak ada Perfect Dodge (keputusan tim 5 Des 2026).
#      Serang = PUKUL / HANTAM. mutan tumbang di serangan ke-3 (nyawa tidak ditampilkan), nyawa Aksa 3 hati; kalah = ulangi pertarungan.
#   4. Setelah mutan tumbang, energi pedang mereda perlahan.
#      AKSA / ALYA / AKSA / NARA (tersenyum bangga) / AKSA / NARA.
extends Node2D

const GerakAman = preload("res://Umum/Gerak/gerak_aman.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const FightMode = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/fight_mode.gd")
const Golem = preload("res://Script/Combat/golem.gd")
const BUNYI_ALARM := preload("res://SFX/UI/error_02.wav")

@export var tujuan_lawan := "Kalahkan mutan"                       # BUKAN dari naskah (teks HUD)
@export var tujuan_akhir := "Cari jalan menuju Rimba Niskala"        # BUKAN dari naskah (teks HUD)
## Adegan 5 (Pintu Rimba): true = pintu di ujung aula terbuka setelah ujian selesai (false = tetap terkunci).
@export var adegan5_siap := true
@export var x_langkan := Vector2(4512.0, 4608.0)   # langkan Alya (tile 141..143, tinggi 64 px): dilompati, bukan ditembus
@export var x_tarung := 4800.0          # kaki Aksa saat Fight Mode (tengah aula)

@onready var titik_mutan := [get_node("../Aula/TitikMutan1")]   # satu mutan (TitikMutan2/3 tidak dipakai)
@onready var merah := [get_node("../Aula/Merah0"), get_node("../Aula/Merah1"), get_node("../Aula/Merah2"), get_node("../Aula/Merah3")]
@onready var titik_alya: Node2D = get_node("../Aula/TitikAlya")

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var _sin
var mulai := false
var selesai := false
var kalah := 0                      # 1 = mutan sudah tumbang
var mutan: Array = []
var fight
var _t := 0.0

func _ready() -> void:
	_akar = get_parent()
	get_node("../Aula/PemicuMasuk").body_entered.connect(_masuk)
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
	# cahaya merah memenuhi ruangan; mutan bangkit dari bayang-bayang
	_bunyi(BUNYI_ALARM, -10.0)
	if _akar.has_method("musik_tegang"):
		_akar.musik_tegang(true, 1.0)
	for l in merah:
		create_tween().tween_property(l, "energy", 0.9, 1.2)
	for i in titik_mutan.size():
		var g = Golem.new()
		g.mulai_tidur = true
		g.lantai_y = 640.0
		g.set("_arah", -1.0)
		get_node("../Aula").add_child(g)
		g.global_position = titik_mutan[i].global_position
		mutan.append(g)
		g.bangkit(1.2)
		await _tunggu(0.45)
	await _tunggu(0.8)
	await Percakapan.putar(self, [
		"NARA|Satu target mendekat. Ia bergerak merespons suara dan fluktuasi energi.",   # disesuaikan: naskah "Tiga target"
		"AKSA|Alya, tetap di belakangku.",
		"ALYA|Jangan khawatirkan aku, aku bisa menjaga diriku sendiri. Pikirkan saja bagaimana cara tidak terbunuh!",
	])
	if _alya:
		_alya.jaga_di(titik_alya.global_position)       # Alya berjaga di langkan dekat pintu
	var a3_saber := get_node_or_null("../Adegan3")
	var saber = a3_saber.get("saber") if a3_saber else null     # Sword Saber sudah dihapus dari Adegan 3 (commit combat)
	if saber:
		saber.nyalakan()
	# naskah: "[Shift] Menghindar tepat sebelum serangan musuh untuk melakukan Perfect Dodge" -> Perfect Dodge ditiadakan (keputusan tim)
	_petunjuk("Ketik [HINDAR] sebelum serangan musuh mengenai Aksa\nuntuk menghindar", false)   # disesuaikan untuk Fight Mode
	var p = _p_aktif
	await Percakapan.putar(self, ["NARA|Aksa, perhatikan pola serangannya. Hindari saat kristal di tubuhnya menyala terang, lalu serang dari titik butanya!"])   # disesuaikan: naskah "mereka"
	if is_instance_valid(p):
		p.tutup()
	# 3 - satu Fight Mode; Aksa maju ke tengah aula (menjauh dari langkan Alya)
	_pemain.terkunci = true
	if _kaki_x() < x_langkan.y:
		await _jalan_ke(x_langkan.x - 14.0)
		await _lompati_langkan()
	await _jalan_ke(x_tarung)
	fight = FightMode.buat(self)
	for i in mutan.size():
		var g = mutan[i]
		_atur_tujuan(tujuan_lawan)
		await g.jalan_ke(_kaki_x() + 70.0, 90.0)
		await fight.mulai(_pemain, g, {
			"kata_bertahan": "HINDAR", "kata_serang": ["PUKUL", "HANTAM"], "hp_monster": 3, "hp_pemain": 3,
			"durasi": 3.0, "saber": saber, "label_bertahan": "Hindari", "gerak_hindar": true})
		g.padam()
		kalah += 1
		await _tunggu(1.0)
	selesai = true
	_sin.bilah(false)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	# energi dari pedang mereda perlahan; lampu merah padam
	if _akar.has_method("musik_tegang"):
		_akar.musik_tegang(false)
	if saber:
		saber.redupkan(0.15, 2.5)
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

func _jalan_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki_x()
	var arah := signf(x - dari)
	aksa.play("walk")                                       # sprite Aksa baru: "walk" + flip_h
	aksa.flip_h = arah < 0.0
	_pemain.facing = "kanan" if arah > 0.0 else "kiri"
	_pemain.velocity = Vector2(arah * 60.0, 0)
	var tw := create_tween()
	var dx := GerakAman.dx_aman(_pemain, x - dari)          # jangan menembus dinding
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + dx, maxf(absf(dx) / 120.0, 0.2))
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	aksa.play("idle")

## Aksa melompati langkan (lengkung singkat). Dulu Aksa berjalan menembus langkan ini.
func _lompati_langkan() -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	_pemain.set_physics_process(false)
	_pemain.velocity = Vector2.ZERO
	aksa.play("lompat" if aksa.sprite_frames.has_animation("lompat") else "walk")
	aksa.flip_h = false
	_bunyi(preload("res://SFX/Player/jump_01.wav"), -8.0)
	var p0 := _pemain.global_position
	var lebar := x_langkan.y - _kaki_x() + 30.0
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position", p0 + Vector2(lebar * 0.35, -96.0), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_pemain, "global_position", p0 + Vector2(lebar, 0.0), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_pemain.set_physics_process(true)
	aksa.play("idle")
	_bunyi(preload("res://SFX/Player/land_01.wav"), -10.0)

func _kaki_x() -> float:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position.x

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
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false, false, true).timeout
