# BAB 1 - ADEGAN 1: TITIK JATUH  (sinematik, Dasar Lift Tambat-9)
# Naskah: storyline Bab 1 Adegan 1. Urutan:
#   1. Mesin lift menderu, lift turun menyusuri tiang tambat, berderak lalu berhenti dengan hentakan kasar; debu tebal.
#   2. Pintu besi lift perlahan terbuka; Aksa melangkah keluar lebih dulu.
#   3. Kamera mundur: reruntuhan beton, logam berkarat, akar raksasa. Teks "BAB 1: GATE OF EQUATOR".
#   4. ALYA (terbatuk, mengipasi wajah) / AKSA / ALYA (tersenyum tipis).
#   5. AKSA menatap ke atas: kamera naik menyusuri tiang tambat sampai hilang di awan, lalu turun. AKSA / ALYA.
#   6. Gelang berpendar biru-hijau, Nara muncul, menatap Aksa sedikit lebih lama, lalu memindai sekeliling.
#   7. NARA / AKSA / NARA / ALYA / NARA. Kontrol ke pemain.
# Tahan E untuk melewati. Ekspresi wajah (tersenyum, terbatuk) tidak bisa dengan sprite sekarang -> diganti goyang/jeda.
extends Node2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const IKON_NARA := preload("res://Umum/Nara/Gambar/ikon_nara.png")
const BUNYI_MESIN := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_DERAK := [preload("res://SFX/Environment/metal_clang_01.wav"), preload("res://SFX/Environment/metal_clang_02.wav")]
const BUNYI_HENTAK := preload("res://SFX/Player/land_heavy_01.wav")
const BUNYI_RUNTUH := preload("res://SFX/Environment/rubble_fall_01.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_GELANG := preload("res://SFX/Interaction/nara_comm_open.wav")
const BUNYI_PINDAI := preload("res://SFX/Interaction/scanner_sweep.wav")
const WARNA_AKSA := Color(0.62, 0.82, 1.0)
const WARNA_ALYA := Color(0.98, 0.62, 0.55)
const WARNA_NARA := Color(0.55, 0.92, 0.86)

@export var tujuan_awal := "Telusuri fasilitas karantina"     # BUKAN dari naskah (teks HUD)
@export var tinggi_turun := 760.0                             # jarak kabin turun di awal sinematik
@export var x_keluar := 330.0                                 # posisi kaki Aksa setelah keluar lift
@export var y_awan := -1750.0                                 # titik tertinggi kamera saat menatap tiang tambat

@onready var kabin: Node2D = get_node("../Kabin")
@onready var pintu: Sprite2D = get_node("../Kabin/Pintu")
@onready var debu: GPUParticles2D = get_node("../Debu")

var _akar: Node2D
var _sin
var _kamera: Camera2D
var _pemain: CharacterBody2D
var _alya: CharacterBody2D
var _nara: Node2D
var _dilewati := false
var sedang := false
var selesai := false
var _suara: AudioStreamPlayer
var _mesin: AudioStreamPlayer
var _ikut_kabin := false
var _off_pemain := Vector2.ZERO
var _off_alya := Vector2.ZERO
var _guncang := 0.0
var _berjalan := false
var _tw_kabin: Tween
var _tw_pintu: Tween
const KABIN_Y := 688.0

func _ready() -> void:
	_akar = get_parent()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	_mulai.call_deferred()

func _process(delta: float) -> void:
	if _ikut_kabin:
		_pemain.global_position = kabin.global_position + _off_pemain
		_alya.global_position = kabin.global_position + _off_alya
	if _kamera:
		if _guncang > 0.0:
			_guncang = maxf(_guncang - delta, 0.0)
			_kamera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 7.0 * minf(_guncang * 3.0, 1.0) * float(Engine.get_meta("getaran", 1.0))
		else:
			_kamera.offset = Vector2.ZERO

# ------------------------------------------------------------------ ALUR
func _mulai() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya") as CharacterBody2D
	_nara = get_tree().get_first_node_in_group("nara") as Node2D
	if _pemain == null:
		return
	if not _akar.putar_sinematik:
		_keadaan_akhir()
		_akar.lagu_ke(-14.0, 0.5)
		_atur_tujuan(tujuan_awal)
		selesai = true
		return
	sedang = true
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.langsung_hitam()
	_sin.bilah(true, 0.01)
	_sin.minta_lewati.connect(func() -> void: _dilewati = true)
	_kunci(true)
	if _nara:
		_nara.tunda_petunjuk = 9999.0
		_nara.modulate.a = 0.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(true)
	_kamera = Camera2D.new()
	var b: Rect2i = _akar.batas_kamera
	_kamera.limit_left = b.position.x
	_kamera.limit_top = b.position.y
	_kamera.limit_right = b.end.x
	_kamera.limit_bottom = b.end.y
	add_child(_kamera)
	_kamera.zoom = Vector2(1.5, 1.5)
	_kamera.make_current()
	await get_tree().physics_frame
	await _jalankan()
	await _akhiri()

func _jalankan() -> void:
	# 1 - lift turun, mesin menderu, lalu berhenti dengan hentakan kasar
	_off_pemain = _pemain.global_position - kabin.global_position
	if _alya:
		# Alya berdiri di kiri Aksa di dalam lift (tidak menimpa), kaki sejajar lantai kabin
		var s_alya := _alya.get_node("CollisionShape2D") as CollisionShape2D
		var kaki_alya := s_alya.position.y + (s_alya.shape as CapsuleShape2D).height / 2.0
		_off_alya = _off_pemain + Vector2(14.0, _kaki_off().y - kaki_alya)
	else:
		_off_alya = Vector2.ZERO
	kabin.position.y = KABIN_Y - tinggi_turun
	_ikut_kabin = true
	_mesin = AudioStreamPlayer.new()
	_mesin.stream = BUNYI_MESIN
	_mesin.pitch_scale = 0.55
	_mesin.volume_db = -4.0
	add_child(_mesin)
	_mesin.play()
	_tw_kabin = create_tween()
	_tw_kabin.tween_property(kabin, "position:y", KABIN_Y, 5.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_sin.boleh_lewati = true
	_sin.pudar(true, 1.6)
	var t := 0.0
	var derak := 0.0
	while t < 5.2 and not _dilewati:
		# kamera mengikuti sedikit di bawah kabin, lalu berhenti di bingkai akhir;
		# 120 px terakhir kabin terlihat turun masuk ke bingkai sebelum hentakan
		var ikut := kabin.global_position + Vector2(96, -140)
		_kamera.global_position = Vector2(ikut.x, minf(ikut.y + 120.0, KABIN_Y - 112.0))
		derak -= get_process_delta_time()
		if derak <= 0.0:
			derak = randf_range(0.7, 1.4)
			_bunyi(BUNYI_DERAK[randi() % 2], -14.0)
			_guncang = 0.12
		await _frame()
		t += get_process_delta_time()
	if _dilewati: return
	_ikut_kabin = false
	_mesin.stop()
	_bunyi(BUNYI_HENTAK, 0.0)
	_bunyi(BUNYI_RUNTUH, -4.0)
	_guncang = 0.6
	debu.restart()
	debu.emitting = true
	await _tunggu(1.6)
	if _dilewati: return
	# 2 - pintu besi lift perlahan terbuka; Aksa melangkah keluar lebih dulu
	if _alya:
		_alya.hadap_paksa = 1.0
		_alya.sprite.flip_h = false
	_bunyi(BUNYI_PINTU, -6.0)
	_buka_pintu(1.6)
	_akar.lagu_ke(-16.0, 5.0)
	await _tunggu(1.8)
	if _dilewati: return
	_jalan_keluar()                              # tidak di-await: Alya menyusul sementara Aksa berjalan
	await _tunggu(0.8)
	if _alya:
		_alya.set_physics_process(true)          # Alya menyusul keluar
	while _berjalan and not _dilewati:
		await _frame()
	if _dilewati: return
	# 3 - kamera mundur: hamparan reruntuhan + akar raksasa; judul bab
	await _gerak_kamera(Vector2(600, 470), 0.85, 2.6)
	if _dilewati: return
	_sin.kartu_judul("BAB 1", "GATE OF EQUATOR", 2.6)
	await _tunggu(4.4)
	if _dilewati: return
	# 4 - dialog di depan lift
	await _gerak_kamera(_tengah_rombongan(), 1.6, 1.4)
	_goyang_alya()                                        # terbatuk-batuk, mengipasi wajah
	await _ucap_alya("Uhuk… Disini udaranya benar-benar buruk.")
	await _ucap_aksa("Kau baik-baik saja?")
	await _ucap_alya("Secara fisik? Ya. Secara mental? Aku baru saja meninggalkan ayahku di atas sana melawan monster, lalu jatuh ribuan meter ke tempat yang terlihat seperti tempat sampah raksasa.")
	await _tunggu(0.5)                                    # (tersenyum tipis)
	await _ucap_alya("Tapi setidaknya pemandangannya... lebih luas dari Sektor 07.")
	if _alya:
		_alya.lepas_arahan()
	if _dilewati: return
	# 5 - Aksa menatap ke atas, ke tiang tambat yang menjulang hilang di balik awan
	_pemain.get_node("Aksa").flip_h = true                # menoleh ke arah tiang (kiri)
	await _tunggu(0.4)
	await _gerak_kamera(Vector2(184, -300), 1.0, 2.4)
	await _gerak_kamera(Vector2(184, y_awan), 0.9, 3.2)
	await _tunggu(1.4)
	if _dilewati: return
	await _gerak_kamera(_tengah_rombongan(), 1.6, 2.6)
	await _ucap_aksa("Aron pasti baik-baik saja. Dia pria paling keras kepala yang pernah kukenal.")
	_pemain.get_node("Aksa").flip_h = false
	if _alya:
		_alya.hadap_paksa = 1.0
		_alya.sprite.flip_h = false
	await _ucap_alya("Kau benar. Ayah tidak akan kalah semudah itu.")
	
	if _dilewati: return
	# 6 - gelang berpendar biru-hijau; proyeksi Nara muncul dan menatap Aksa lebih lama
	var gelang: Vector2 = _nara.posisi_gelang() if _nara else _pemain.global_position
	await _gerak_kamera(gelang + Vector2(10, -20), 2.4, 1.2)
	if _dilewati: return
	if _nara:
		_nara.kilat_gelang(3.0)
		_bunyi(BUNYI_GELANG, -6.0)
		await _tunggu(0.6)
		_nara.global_position = gelang
		_nara.pindah_ke(_kepala_pemain() + Vector2(30, -14))
		create_tween().tween_property(_nara, "modulate:a", 1.0, 0.9)
		await _tunggu(1.0)
		await _gerak_kamera(_kepala_pemain() + Vector2(16, 0), 2.2, 0.8)
		_nara.berkedip(0.35)                              # tatapan lembut, sedikit terlalu lama
		await _tunggu(2.2)
		if _dilewati: return
		_nara.pindah_ke(null)                             # mengalihkan pandangan ke sekeliling
		await _gerak_kamera(_tengah_rombongan(), 1.4, 1.2)
		_nara.set("_pindai_siap", 0.0)
		_nara.pindai()
		_bunyi(BUNYI_PINDAI, -8.0)
		await _tunggu(1.2)
	if _dilewati: return
	# 7 - dialog Nara
	await _ucap_nara("Analisis lingkungan selesai. Kualitas udara di bawah batas optimal, tapi masih aman untuk bernapas. Kita berada di Gate of Equator, bekas fasilitas karantina pra-bencana.")
	await _ucap_aksa("Karantina? Untuk siapa?")
	await _ucap_nara("Untuk mereka yang terpapar anomali energi. Dulu, mereka mencoba mengendalikan apa yang tidak mereka pahami. Tetap waspada, Aksa, Alya. Tempat ini sudah lama tidak menyambut tamu.")
	await _ucap_alya("Woah, AI pendampingmu ini sangat cerdas bahkan mungkin berfikir layaknya manusia sungguhan.")
	await _ucap_nara("Senang mendengarnya, Alya.")

## Aksa berjalan keluar lift (kecepatan jalan 120 px/detik supaya langkah tidak terseret)
func _jalan_keluar() -> void:
	_berjalan = true
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	aksa.flip_h = false
	aksa.play("walk")
	var tujuan := x_keluar - _kaki_off().x
	var lama := maxf(absf(tujuan - _pemain.global_position.x) / 120.0, 0.3)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", tujuan, lama)
	_pemain.velocity = Vector2(60, 0)               # supaya Alya & Nara tahu arah hadap
	while tw.is_running() and not _dilewati:
		await _frame()
	_pemain.velocity = Vector2.ZERO
	aksa.play("idle")
	_berjalan = false

func _buka_pintu(lama: float) -> void:
	# daun pintu naik masuk ke balok atas (region dipotong), skala sprite 2
	var tinggi := float(pintu.texture.get_height())
	var lebar := float(pintu.texture.get_width())
	var atas := pintu.position.y - tinggi * pintu.scale.y / 2.0
	pintu.region_enabled = true
	_tw_pintu = create_tween()
	_tw_pintu.tween_method(func(h: float) -> void:
		pintu.region_rect = Rect2(0, tinggi - h, lebar, h)
		pintu.position.y = atas + h * pintu.scale.y / 2.0
		pintu.visible = h > 0.5, tinggi, 0.0, lama).set_trans(Tween.TRANS_SINE)

## Keadaan setelah adegan (dipakai saat dilewati atau putar_sinematik = false)
func _keadaan_akhir() -> void:
	_ikut_kabin = false
	for tw in [_tw_kabin, _tw_pintu]:
		if tw and tw.is_valid():
			tw.kill()
	kabin.position.y = KABIN_Y
	pintu.visible = false
	if _mesin:
		_mesin.stop()
	_pemain.global_position = Vector2(x_keluar - _kaki_off().x, 640.0 - _kaki_off().y)
	_pemain.velocity = Vector2.ZERO
	(_pemain.get_node("Aksa") as AnimatedSprite2D).flip_h = false
	(_pemain.get_node("Aksa") as AnimatedSprite2D).play("idle")
	if _alya:
		_alya.global_position = Vector2(x_keluar - 50.0, 612.0)
		_alya.velocity = Vector2.ZERO
		_alya.modulate.a = 1.0
		_alya.set_physics_process(true)
	if _nara:
		_nara.modulate.a = 1.0
		_nara.pindah_ke(null)
		_nara.hentikan_bicara()

func _akhiri() -> void:
	sedang = false
	if _dilewati:
		await _sin.pudar(false, 0.25)
		_hapus_gelembung()
		_keadaan_akhir()
		_akar.lagu_ke(-16.0, 0.3)
	_sin.boleh_lewati = false
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	if not _dilewati:
		var tw := create_tween().set_parallel()
		tw.tween_property(_kamera, "global_position", kam_p.get_screen_center_position(), 1.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_kamera, "zoom", kam_p.zoom, 1.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
	kam_p.make_current()
	kam_p.reset_smoothing()
	_kamera.queue_free()
	_kamera = null
	_sin.bilah(false)
	if _dilewati:
		_sin.pudar(true, 0.6)
	_akar.lagu_ke(-12.0, 3.0)
	if _alya:
		_alya.lepas_arahan()
	_kunci(false)
	if _nara:
		_nara.tunda_petunjuk = 20.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(false)
	await _tunggu_nyata(0.6)
	_atur_tujuan(tujuan_awal)
	selesai = true
	await _tunggu_nyata(1.5)
	_sin.queue_free()

# ------------------------------------------------------------------ pembantu
func _kunci(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	if _alya:
		_alya.set_physics_process(not kunci)
		_alya.velocity = Vector2.ZERO
		if kunci:                                   # di dalam lift Alya diam, bukan jalan di tempat
			var alya_spr := _alya.get_node_or_null("Sprite") as AnimatedSprite2D
			if alya_spr and alya_spr.sprite_frames.has_animation("diam"):
				alya_spr.position.y = 0.0
				alya_spr.speed_scale = 1.0
				alya_spr.play("diam")
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.flip_h = false
		aksa.play("idle")
	if _alya and kunci:
		var s_alya := _alya.get_node_or_null("Sprite") as AnimatedSprite2D
		if s_alya and s_alya.sprite_frames.has_animation("diam"):
			s_alya.play("diam")
		

func _kaki_off() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	var kaki := s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return kaki - _pemain.global_position

func _kepala_pemain() -> Vector2:
	return _pemain.get_node("Aksa").global_position + Vector2(0, -34)

func _tengah_rombongan() -> Vector2:
	var k := _pemain.global_position + _kaki_off()
	var x := k.x
	if _alya:
		x = (k.x + _alya.global_position.x) / 2.0
	return Vector2(x, k.y - 60.0)

func _goyang_alya() -> void:
	if _alya == null:
		return
	var s := _alya.get_node("Sprite") as Node2D
	var tw := create_tween()
	for i in 6:
		tw.tween_property(s, "position", Vector2(0, 1.5 if i % 2 == 0 else 0.0), 0.12)
	tw.tween_property(s, "position", Vector2.ZERO, 0.1)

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
	var t := 0.0
	while t < detik and not _dilewati:
		await _frame()
		if not (Engine.get_main_loop() as SceneTree).paused:     # menu jeda: waktu adegan ikut berhenti
			t += get_process_delta_time()

func _tunggu_nyata(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false).timeout

func _gerak_kamera(ke: Vector2, zoom: float, lama: float) -> void:
	if _dilewati:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _tunggu(lama)

func _ucap(nama: String, sumber: Callable, warna: Color, gaya: String, ikon: Texture2D, teks: String) -> void:
	if _dilewati:
		return
	var durasi := clampf(teks.length() / 30.0, 1.8, 5.5)
	var g = Gelembung.tampil(get_parent(), sumber.call(), nama, teks, durasi, warna, gaya, ikon)
	while is_instance_valid(g):
		g.titik = sumber.call()
		await _frame()
		if _dilewati and is_instance_valid(g):
			g.queue_free()
	await _tunggu(0.15)

func _ucap_aksa(teks: String) -> void:
	await _ucap("AKSA", _kepala_pemain, WARNA_AKSA, "bubble", null, teks)

func _ucap_alya(teks: String) -> void:
	if _alya == null:
		return
	_alya.set("_bicara", true)
	await _ucap("ALYA", func() -> Vector2: return _alya.global_position + Vector2(0, -34), WARNA_ALYA, "bubble", null, teks)
	_alya.set("_bicara", false)

func _ucap_nara(teks: String) -> void:
	if _nara == null:
		return
	_nara.keadaan = 1          # Keadaan.BICARA: Nara & gelang menyala
	_nara.get_node("SuaraBuka").play()
	await _ucap("NARA", func() -> Vector2: return _nara.global_position + Vector2(0, -20), WARNA_NARA, "mengambang", IKON_NARA, teks)
	_nara.keadaan = 0
	_nara.get_node("SuaraTutup").play()

func _hapus_gelembung() -> void:
	for n in get_parent().get_children():
		if n.get_script() == Gelembung:
			n.queue_free()
