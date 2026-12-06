# BAB 3 - ADEGAN 1: GERBANG KOTA YANG HILANG  (sinematik -> gameplay)
# Naskah: storyline Bab 3, Adegan 1. Urutan:
#   1. Layar terbuka dari gelap; suara Rimba menjauh, angin lorong batu masuk. Kartu judul bab.
#   2. Kamera lebar ke kota; Aksa & Alya keluar dari terowongan akar.
#   3. Dialog Alya / Nara / Aksa.
#   4. Papan holografis di menara jauh menyala (simbol kota) lalu padam.
#   5. Sorot gelang Aksa: berkedip bersamaan dengan lampu kota yang menyala jauh di depan.
#   6. Kontrol ke pemain. Tujuan: "Masuki Distrik Hunian Kota Ananta".
# Tahan E untuk melewati sinematik. Set `putar_sinematik = false` untuk langsung bermain (tes level).
extends Node2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const IKON_NARA := preload("res://Umum/Nara/Gambar/ikon_nara.png")
const LAGU := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab3_kota_ananta.ogg")
const AMB_RIMBA := preload("res://SFX/Ambience/amb_overgrown_loop.wav")
const BUNYI_GELANG := preload("res://SFX/Resonansi/resonance_note_3.wav")
const BUNYI_LAMPU := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_HOLO := [preload("res://SFX/Environment/neon_flicker_01.wav"), preload("res://SFX/Environment/neon_flicker_02.wav")]
const TEX_HOLO := [
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_4.png"),
]
const TEX_LAMPU := preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/lampu_titik.png")
# titik lampu pada jembatan (koordinat lapisan jauh 1152x324, dari gen_adegan1.py)
const TITIK_LAMPU := [
	Vector2(142, 153), Vector2(188, 153), Vector2(234, 153), Vector2(280, 153), Vector2(326, 153),
	Vector2(464, 153), Vector2(510, 153), Vector2(556, 153), Vector2(136, 241), Vector2(174, 241),
	Vector2(212, 241), Vector2(250, 241), Vector2(288, 241), Vector2(326, 241), Vector2(450, 265),
	Vector2(496, 265), Vector2(542, 265), Vector2(654, 209), Vector2(708, 209), Vector2(762, 209),
	Vector2(909, 231), Vector2(947, 231), Vector2(985, 231), Vector2(654, 121), Vector2(692, 121),
	Vector2(730, 121), Vector2(768, 121), Vector2(882, 121), Vector2(920, 121), Vector2(958, 121),
	Vector2(996, 121),
]
const WARNA_AKSA := Color(0.62, 0.82, 1.0)
const WARNA_ALYA := Color(0.98, 0.62, 0.55)
const WARNA_NARA := Color(0.55, 0.92, 0.86)

@export var putar_sinematik := true
@export var tujuan_awal := "Masuki Distrik Hunian Kota Ananta"
@export var tujuan_berikut := "Telusuri Distrik Hunian"     # bukan dari naskah: penghubung sampai gerbang Adegan 2

@onready var papan_holo: Sprite2D = $LapisanHolo/PapanHolo
@onready var cahaya_holo: Sprite2D = $LapisanHolo/CahayaHolo
@onready var lampu_induk: Node2D = $LapisanJauh/Lampu

var _sin: CanvasLayer
var _kamera: Camera2D
var _pemain: CharacterBody2D
var _alya: Node2D
var _nara: Node2D
var _dilewati := false
var _sedang := false
var _lampu: Array[Sprite2D] = []
var _lagu: AudioStreamPlayer
var _amb_rimba: AudioStreamPlayer
var _suara: AudioStreamPlayer

func _ready() -> void:
	add_to_group("musik_bab3")
	_buat_lampu()
	_matikan_papan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	_lagu = AudioStreamPlayer.new()
	_lagu.stream = LAGU
	_lagu.volume_db = -40.0
	_lagu.finished.connect(_lagu.play)
	add_child(_lagu)
	$PemicuDistrik.body_entered.connect(_masuk_distrik)
	_mulai.call_deferred()

# ------------------------------------------------------------------ LAMPU KOTA (berkedip tidak beraturan)
func _buat_lampu() -> void:
	for p in TITIK_LAMPU:
		var s := Sprite2D.new()
		s.texture = TEX_LAMPU
		s.position = p
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		s.material = mat
		s.modulate = (Color(1.0, 0.72, 0.35) if randf() < 0.35 else Color(0.45, 0.95, 0.9)) * Color(1, 1, 1, 0.0)
		s.set_meta("nyala", randf() < 0.35)
		s.set_meta("t", randf_range(0.2, 4.0))
		lampu_induk.add_child(s)
		_lampu.append(s)

func _process(delta: float) -> void:
	for s in _lampu:
		if s.get_meta("paksa", false):
			continue
		var t: float = s.get_meta("t") - delta
		if t <= 0.0:
			var nyala: bool = not s.get_meta("nyala")
			s.set_meta("nyala", nyala)
			t = randf_range(1.5, 6.0) if nyala else randf_range(0.4, 5.0)
			if randf() < 0.2:
				t = randf_range(0.05, 0.15)         # kedip cepat
		s.set_meta("t", t)
		var target := 0.85 if s.get_meta("nyala") else 0.0
		s.modulate.a = move_toward(s.modulate.a, target, delta * 6.0)

## Gelombang lampu menyala dari dekat ke jauh (respons jaringan kota terhadap Resonansi Aksa)
func _gelombang_lampu() -> void:
	var urut := _lampu.duplicate()
	urut.sort_custom(func(a, b): return a.position.x < b.position.x)
	_suara.stream = BUNYI_LAMPU
	_suara.play()
	for s in urut:
		s.set_meta("paksa", true)
		var tw: Tween = s.create_tween()
		tw.tween_property(s, "modulate:a", 1.0, 0.15)
		tw.tween_interval(2.5)
		tw.tween_callback(_lepas_lampu.bind(s))
		await (Engine.get_main_loop() as SceneTree).create_timer(0.035).timeout

func _lepas_lampu(s: Sprite2D) -> void:
	s.set_meta("paksa", false)
	s.set_meta("nyala", true)
	s.set_meta("t", randf_range(2.0, 6.0))

# ------------------------------------------------------------------ PAPAN HOLOGRAFIS
func _matikan_papan() -> void:
	papan_holo.texture = TEX_HOLO[2]
	papan_holo.modulate = Color(0.22, 0.28, 0.32)
	cahaya_holo.modulate.a = 0.0

## Menyala sebentar menampilkan simbol kota, lalu padam (storyline). Bisa di-await.
func nyalakan_papan(lama := 2.6) -> void:
	_suara.stream = BUNYI_HOLO[randi() % 2]
	_suara.play()
	for i in 6:                       # kedip menyala
		papan_holo.texture = TEX_HOLO[2 + i % 2]
		papan_holo.modulate = Color(1, 1, 1, 0.9) if i % 2 == 0 else Color(0.4, 0.5, 0.55)
		cahaya_holo.modulate.a = 0.5 if i % 2 == 0 else 0.1
		await (Engine.get_main_loop() as SceneTree).create_timer(randf_range(0.05, 0.12)).timeout
	var t := 0.0
	while t < lama:                    # simbol kota (frame 1-2)
		papan_holo.texture = TEX_HOLO[int(t * 6.0) % 2]
		papan_holo.modulate = Color(1, 1, 1, 0.92 + 0.08 * sin(t * 30.0))
		cahaya_holo.modulate.a = 0.6
		await (Engine.get_main_loop() as SceneTree).process_frame
		t += get_process_delta_time()
	_suara.stream = BUNYI_HOLO[randi() % 2]
	_suara.play()
	for i in 4:                       # padam
		papan_holo.texture = TEX_HOLO[3]
		papan_holo.modulate = Color(0.7, 0.8, 0.85) if i % 2 == 0 else Color(0.22, 0.28, 0.32)
		cahaya_holo.modulate.a = 0.25 if i % 2 == 0 else 0.0
		await (Engine.get_main_loop() as SceneTree).create_timer(0.08).timeout
	_matikan_papan()

# ------------------------------------------------------------------ ALUR ADEGAN
func _mulai() -> void:
	var scene := get_tree().current_scene
	_pemain = scene.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")
	if _pemain == null:
		return
	if not putar_sinematik:
		_lagu.play()
		_lagu.volume_db = -12.0
		_atur_tujuan(tujuan_awal)
		return
	_sedang = true
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.langsung_hitam()
	_sin.bilah(true, 0.01)
	_sin.minta_lewati.connect(_lewati)
	_kunci_pemain(true)
	if _nara:
		_nara.tunda_petunjuk = 9999.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(true)
	# kamera sinematik (batas sama dengan kamera pemain)
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	_kamera = Camera2D.new()
	_kamera.limit_left = kam_p.limit_left
	_kamera.limit_right = kam_p.limit_right
	_kamera.limit_top = kam_p.limit_top
	_kamera.limit_bottom = kam_p.limit_bottom
	add_child(_kamera)
	_kamera.global_position = Vector2(860, 850)
	_kamera.zoom = Vector2(1.0, 1.0)
	_kamera.make_current()
	# Aksa mulai di dalam terowongan
	_pemain.global_position.x = 0.0
	await get_tree().physics_frame
	await _jalankan()
	_akhiri()

func _jalankan() -> void:
	# 1 - suara Rimba menjauh, angin lorong batu; layar terbuka dari gelap
	_amb_rimba = AudioStreamPlayer.new()
	_amb_rimba.stream = AMB_RIMBA
	_amb_rimba.volume_db = -10.0
	add_child(_amb_rimba)
	_amb_rimba.play()
	create_tween().tween_property(_amb_rimba, "volume_db", -45.0, 7.0)
	_lagu.play()
	create_tween().tween_property(_lagu, "volume_db", -16.0, 6.0)
	await _tunggu(1.0)
	if _dilewati: return
	_sin.boleh_lewati = true
	_sin.pudar(true, 2.5)
	# 2 - kamera lebar ke kota, menyapu ke kiri menuju terowongan akar
	var tw := create_tween()
	tw.tween_property(_kamera, "global_position", Vector2(300, 870), 8.5).set_trans(Tween.TRANS_SINE)
	await _tunggu(1.2)
	if _dilewati: return
	_sin.kartu_judul("BAB 3  ·  JAKARTA CITY", "KOTA ANANTA", 2.6)
	await _tunggu(3.0)
	if _dilewati: return
	_jalan_keluar()
	await _tunggu(4.6)
	if _dilewati: return
	# 3 - dialog di mulut terowongan
	await _gerak_kamera(Vector2(205, 885), 1.55, 1.2)
	if _dilewati: return
	await _ucap_alya("Jadi... ini kota yang dimaksud koordinat itu?")
	await _ucap_nara("Peta kuno mengidentifikasi wilayah ini sebagai Kota Ananta. Salah satu pusat permukiman utama Peradaban Aksara.")
	await _ucap_aksa("Kota sebesar ini ada tepat di bawah Jakarta?")
	await _ucap_nara("Berdasarkan data geografis yang tersisa, benar. Struktur permukaan kota modern dibangun jauh di atas kawasan ini.")
	await _ucap_alya("Aku pernah membaca tentang lapisan kota lama. Tapi catatan sejarah menyebut sebagian besar wilayah ini sudah tidak bisa diakses.")
	await _ucap_aksa("Mereka tahu ada kota di bawah sini?")
	await _ucap_alya("Mengetahui sesuatu ada bukan berarti memahami apa yang sebenarnya ada di dalamnya.")
	if _dilewati: return
	# 4 - Alya mengamati menara jauh; papan holografis menyala lalu padam
	await _gerak_kamera(Vector2(1556, 850), 1.0, 1.6)
	if _dilewati: return
	await _tunggu(0.4)
	await nyalakan_papan()
	await _tunggu(0.5)
	if _dilewati: return
	await _gerak_kamera(Vector2(205, 885), 1.55, 1.4)
	await _ucap_aksa("Tempat ini tidak terlihat seperti kota yang ditinggalkan karena perang.")
	await _ucap_nara("Tidak ada tanda kehancuran akibat serangan berskala besar pada distrik luar. Kerusakan paling berat berasal dari pusat kota.")
	await _ucap_alya("Jadi sesuatu terjadi di tengah kota, lalu menyebar ke seluruh wilayah.")
	await _ucap_aksa("Kita akan menemukan jawabannya di sana.")
	await _ucap_nara("Pusat arsip berada di balik distrik hunian. Namun, jalur utama tertutup. Kita harus melewati kawasan permukiman.")
	await _ucap_alya("Baik. Kita cari jalan lain. Dan kali ini, kalau ada papan bertuliskan 'dilarang masuk', kita pertimbangkan untuk mematuhinya.")
	await _ucap_aksa("Kau yang biasanya paling penasaran.")
	await _ucap_alya("Aku masih penasaran. Aku hanya sedang belajar dari pengalaman buruk.")
	if _dilewati: return
	# 5 - sorot gelang; berkedip bersamaan dengan lampu kota jauh di depan
	var gelang: Vector2 = _nara.posisi_gelang() if _nara else _pemain.global_position
	await _gerak_kamera(gelang + Vector2(6, 0), 2.6, 1.0)
	if _dilewati: return
	await _tunggu(0.4)
	if _nara:
		_nara.kilat_gelang(2.2)
	_suara.stream = BUNYI_GELANG
	_suara.play()
	await _tunggu(0.5)
	if _dilewati: return
	_kamera.global_position = Vector2(760, 860)        # potong ke kota
	_kamera.zoom = Vector2.ONE
	_gelombang_lampu()
	if _nara:
		_nara.kilat_gelang(1.2)
	await _tunggu(2.6)
	if _dilewati: return
	await _gerak_kamera(Vector2(220, 885), 1.45, 1.2)
	await _ucap_nara("Aksa, tetap dekat denganku. Jaringan kota mulai merespons Resonansimu.")
	await _ucap_aksa("Apa itu berbahaya?")
	await _ucap_nara("Aku belum dapat memastikan.")

## Aksa (dan Alya yang mengikuti) berjalan keluar dari terowongan akar
func _jalan_keluar() -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	aksa.play("walk")
	aksa.flip_h = false
	# kecepatan = kecepatan jalan Aksa (120 px/detik) supaya langkah kaki tidak terlihat terseret
	var lama := maxf(absf(150.0 - _pemain.global_position.x) / 120.0, 0.3)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", 150.0, lama)
	_pemain.velocity = Vector2(60, 0)             # supaya Alya & Nara tahu arah hadap
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	aksa.play("idle")

func _akhiri() -> void:
	_sedang = false
	if _dilewati:
		await _sin.pudar(false, 0.25)
		_hapus_gelembung()
		if _nara:
			_nara.hentikan_bicara()
		_pemain.global_position.x = 150.0
		_matikan_papan()
		_lagu.volume_db = -16.0
		if _amb_rimba:
			_amb_rimba.stop()
	_sin.boleh_lewati = false
	# kembali ke kamera pemain
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	if not _dilewati:
		var tw := create_tween().set_parallel()
		tw.tween_property(_kamera, "global_position", kam_p.get_screen_center_position(), 1.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_kamera, "zoom", kam_p.zoom, 1.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
	kam_p.make_current()
	kam_p.reset_smoothing()
	_kamera.queue_free()
	_sin.bilah(false)
	if _dilewati:
		_sin.pudar(true, 0.6)
	create_tween().tween_property(_lagu, "volume_db", -12.0, 3.0)
	_kunci_pemain(false)
	if _nara:
		_nara.tunda_petunjuk = 20.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(false)
	await _tunggu_nyata(0.6)
	_atur_tujuan(tujuan_awal)
	await _tunggu_nyata(1.5)
	_sin.queue_free()

func _lewati() -> void:
	_dilewati = true

func _kunci_pemain(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.flip_h = false
		aksa.play("idle")

func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _masuk_distrik(body: Node) -> void:
	if body != _pemain or _sedang:
		return
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud == null or hud.tujuan_sekarang != tujuan_awal:
		return
	hud.selesai()
	await _tunggu_nyata(3.0)
	hud.atur(tujuan_berikut)

# ------------------------------------------------------------------ pembantu
func _tunggu(detik: float) -> void:
	var t := 0.0
	while t < detik and not _dilewati:
		await (Engine.get_main_loop() as SceneTree).process_frame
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

func _kepala_pemain() -> Vector2:
	return _pemain.get_node("Aksa").global_position + Vector2(0, -34)

func atur_volume_musik(db: float, lama := 1.5) -> void:
	if _lagu:
		create_tween().tween_property(_lagu, "volume_db", db, lama)

func _ucap(nama: String, sumber: Callable, warna: Color, gaya: String, ikon: Texture2D, teks: String) -> void:
	if _dilewati:
		return
	var durasi: float = Percakapan.hitung_durasi(teks)
	var g = Gelembung.tampil(get_parent(), sumber.call(), nama, teks, durasi, warna, gaya, ikon)
	while is_instance_valid(g):
		g.titik = sumber.call()
		await (Engine.get_main_loop() as SceneTree).process_frame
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
	Gelembung.tutup_semua()
	for n in get_parent().get_children():
		if n.get_script() == Gelembung:
			n.queue_free()
	if _nara:
		for n in _nara.get_parent().get_children():
			if n.get_script() == Gelembung:
				n.queue_free()
