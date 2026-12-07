# BAB 3 - ADEGAN 6: NAMA DI DALAM SISTEM  +  ADEGAN 7: PINTU MENUJU INGATAN  (scene terpisah pusat_arsip.tscn)
# Naskah: storyline Bab 3 Adegan 6 & 7. Masuk dari pintu keluar Menara Distribusi (Adegan 5).
# Adegan 6:
#   1. Ruang bundar, pilar hitam beraksara emas, lingkaran tangan. ALYA / NARA / AKSA / NARA / AKSA.
#   2. Aksa mendekati lingkaran (E) -> Nara memotong. NARA / AKSA / NARA / ALYA / NARA / AKSA. Hening, proyeksi berkedip.
#      NARA / AKSA. PILIHAN A/B/C (variabel relasi, Umum/Relasi/relasi.gd). Kejadian utama tetap sama.
#   3. Telapak tangan di lingkaran: aksara menyebar, ruangan gelap sesaat. SISTEM KOTA x6 -> "Selamat datang kembali, SUBJEK AWAL."
#   4. AKSA / ALYA / AKSA / NARA / AKSA / NARA. Wajah Nara seperti mengenali tempat; ia menunduk & mematikan proyeksi arsip.
#      ALYA / NARA. Peta "ARSIP IDENTITAS — PROTOKOL AWAL". SISTEM KOTA (peringatan pertahanan). AKSA / NARA.
# Adegan 7:
#   5. Lift tua, relief tujuh kapsul (enam retak, satu utuh; nomor kapsul tidak terlihat). ALYA / AKSA / NARA / AKSA / NARA.
#   6. Lift bergerak; SISTEM KOTA x3; lampu merah; suara mekanis jauh. ALYA / NARA / AKSA; Nara bergetar; NARA / AKSA.
#   7. Lift berhenti, pintu terbuka sedikit: lorong putih, kapsul penyimpanan, simbol gelang. SISTEM KOTA terputus.
#      Aksa melangkah keluar, Alya menyusul, Nara diam sejenak. Layar hitam -> "BAB 3 SELESAI" + musik penutup.
# Batas lore: Nara tidak diungkap sebagai ibu; Subjek 01-06 tidak dijelaskan; nomor kapsul tidak diperlihatkan.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Pilihan = preload("res://Umum/Dialog/pilihan.gd")
const Relasi = preload("res://Umum/Relasi/relasi.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const MUSIK_RUANG := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab3_kota_ananta_kuil.ogg")
const MUSIK_PENUTUP := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab4_ruang_arsip.ogg")
const BUNYI_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_GONG := preload("res://SFX/Resonansi/gong_ageng.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_BEEP := preload("res://SFX/Interaction/terminal_beep_01.wav")
const BUNYI_ALARM := preload("res://SFX/UI/error_01.wav")
const GLITCH := [preload("res://SFX/UI/glitch_01.wav"), preload("res://SFX/UI/glitch_02.wav")]
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_MEKANIS := preload("res://SFX/Environment/metal_debris_02.wav")

@export var tujuan_awal := "Masuki Pusat Arsip Kota Ananta"
@export var tujuan_lift := "Masuki lift arsip"            # BUKAN dari naskah (penghubung ke Adegan 7)
@export var putar_sinematik := true
@export_file("*.tscn") var scene_awal_bab3 := "res://Scene/city_ruins_level.tscn"
@export_file("*.tscn") var scene_menu := "res://Scene/opening.tscn"

@onready var pita = $Pilar/Pita
@onready var lingkaran = $Pilar/Lingkaran
@onready var cahaya_pilar: PointLight2D = $Pilar/Cahaya
@onready var peta: Node2D = $PetaArsip
@onready var gelap: ColorRect = $Gelap
@onready var lift = $Lift
@onready var lift_daun: Sprite2D = $Lift/Daun
@onready var ruang_lift: Node2D = $RuangLift
@onready var lampu_lift: PointLight2D = $RuangLift/Lampu
@onready var garis_gerak: Node2D = $RuangLift/GarisGerak
@onready var pintu_lift_a: ColorRect = $RuangLift/PintuA
@onready var pintu_lift_b: ColorRect = $RuangLift/PintuB
@onready var lorong: Node2D = $Lorong

var _tahap := 0
var _suara: AudioStreamPlayer
var _musik: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _pemain: CharacterBody2D
var _nara
var _alya
var _kamera: Camera2D
var _sin
var _lift_jalan := false
var pilihan_kode := ""
var _dilewati := false
var _tw_musik: Tween

func _ready() -> void:
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	_musik = AudioStreamPlayer.new()
	_musik.stream = MUSIK_RUANG
	_musik.volume_db = -16.0
	_musik.finished.connect(_musik.play)
	add_child(_musik)
	_musik.play()
	_amb = AudioStreamPlayer.new()
	_amb.stream = BUNYI_DENGUNG
	_amb.volume_db = -24.0
	_amb.finished.connect(_amb.play)
	add_child(_amb)
	_amb.play()
	peta.visible = false
	for n in ["BilahLabel", "Label"]:
		(peta.get_node(n) as CanvasItem).modulate.a = 0.0
	gelap.color.a = 0.0
	lingkaran.atur_aktif(false)
	lingkaran.dipakai.connect(_sentuh_lingkaran)
	lift.atur_aktif(false)
	lift.dipakai.connect(_masuk_lift)
	$PemicuDialog.body_entered.connect(_dekat_pilar)
	_pemain = find_child("Player", true, false) as CharacterBody2D
	_nara = get_tree().get_first_node_in_group("nara")
	_alya = get_tree().get_first_node_in_group("alya")
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.limit_left = 0
		cam.limit_top = 0
		cam.limit_right = 1024
		cam.limit_bottom = 448
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_awal)
	if putar_sinematik:
		var s = Sinematik.new()
		add_child(s)
		s.langsung_hitam()
		await (Engine.get_main_loop() as SceneTree).process_frame
		await s.pudar(true, 1.0)
		s.queue_free()

func _process(delta: float) -> void:
	if _lift_jalan:
		for g in garis_gerak.get_children():
			g.position.y = fposmod(g.position.y - delta * 140.0, 200.0)

# ------------------------------------------------------------------ ADEGAN 6.1 RUANG BUNDAR
func _dekat_pilar(b: Node) -> void:
	if not Aksi.pemain(b) or _tahap != 0:
		return
	_tahap = 1
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	await Percakapan.putar(self, [
		"ALYA|Ini pusat pengendali arsip?",
		"NARA|Lebih dari itu. Ruangan ini terhubung ke jaringan utama Kota Ananta.",
		"AKSA|Apakah kita bisa melihat catatan tentang Peleburan?",
		"NARA|Bisa. Tetapi aksesnya membutuhkan otorisasi.",
		"AKSA|Kalau begitu, kita sudah tahu caranya.",
	])
	lingkaran.atur_aktif(true)

# ------------------------------------------------------------------ ADEGAN 6.2 NARA MEMOTONG + PILIHAN
func _sentuh_lingkaran() -> void:
	if _tahap != 1:
		return
	_tahap = 2
	_kunci_pemain(true)
	# [Aksa mendekat. Nara tiba-tiba memotong.]
	if _nara:
		_nara.pindah_ke(lingkaran.global_position + Vector2(-30, -40))
	await Percakapan.putar(self, [
		"NARA|Tunggu, Aksa. Jangan sentuh pusatnya dulu.",
		"AKSA|Kenapa?",
		"NARA|Aku mendeteksi protokol yang tidak tercantum dalam arsip kota. Aku perlu memeriksanya.",
		"ALYA|Nara, sejak tadi kau selalu menghentikan kami ketika menemukan sesuatu yang berhubungan dengan identitas Aksa.",
		"NARA|Aku hanya berusaha memastikan aktivasi ini tidak membahayakan kalian.",
		"AKSA|Kau bilang akan membantuku mencari jawaban. Tapi setiap kali jawabannya mulai terlihat, kau menyuruhku berhenti.",
	])
	# [Hening. Cahaya pada proyeksi Nara berkedip tidak stabil.]
	if _nara:
		_nara.berkedip(1.6)
	await _tunggu(1.8)
	await Percakapan.putar(self, [
		"NARA|Ada informasi yang belum bisa kuakses. Aku tidak ingin memberimu kesimpulan yang salah.",
		"AKSA|Aku lebih memilih jawaban yang belum lengkap daripada terus diperlakukan seperti anak kecil.",
	])
	# [Pemain memilih respons Aksa.]
	var i: int = await Pilihan.tampil(self, [
		"Mempercayai Nara",
		"Menuntut kejujuran",
		"Meminta Alya menilai",
	])
	pilihan_kode = ["A", "B", "C"][i]
	Relasi.catat_pilihan("bab3_terminal_pusat", pilihan_kode)
	match pilihan_kode:
		"A":
			await Percakapan.putar(self, [
				"AKSA|Baik. Aku akan menunggu sampai kau siap menjelaskan.",
				"NARA|Terima kasih, Aksa. Aku akan berusaha menemukan bagian ingatan yang hilang.",
			])
		"B":
			await Percakapan.putar(self, [
				"AKSA|Jangan minta aku percaya kalau kau terus menyembunyikan sesuatu.",
				"NARA|...Aku mengerti. Kau berhak mempertanyakannya.",
			])
		"C":
			await Percakapan.putar(self, [
				"AKSA|Alya, menurutmu bagaimana?",
				"ALYA|Aku tidak tahu apa yang Nara sembunyikan. Tapi aku tahu dia beberapa kali melindungi kita. Kita bisa berhati-hati tanpa langsung menganggapnya musuh.",
			])
	await _identifikasi()

# ------------------------------------------------------------------ ADEGAN 6.3 IDENTIFIKASI
func _identifikasi() -> void:
	# [Aksa menempelkan telapak tangan pada lingkaran pusat. Aksara emas menyebar di pilar. Ruangan gelap sesaat.]
	if _nara:
		_nara.pindah_ke(null)
		_nara.kilat_gelang(3.0)
	_suara.stream = BUNYI_GONG
	_suara.play()
	create_tween().tween_property(pita, "terang", 1.0, 0.8)
	create_tween().tween_property(cahaya_pilar, "energy", 1.2, 0.8)
	await create_tween().tween_property(gelap, "color:a", 0.75, 0.5).finished
	await _tunggu(0.6)
	var sistem := {"SISTEM KOTA": $Pilar}
	for baris in [
		"SISTEM KOTA|Memulai identifikasi pengguna.",
		"SISTEM KOTA|Pola Resonansi terdeteksi.",
		"SISTEM KOTA|Mencocokkan arsip biologis...",
		"SISTEM KOTA|Peringatan. Identitas tidak sesuai dengan kategori pengunjung.",
		"SISTEM KOTA|Protokol Subjek Awal ditemukan.",
	]:
		_suara.stream = BUNYI_BEEP
		_suara.play()
		await Percakapan.putar(self, [baris], sistem)
	create_tween().tween_property(gelap, "color:a", 0.0, 0.8)
	_suara.stream = BUNYI_SELESAI
	_suara.play()
	await Percakapan.putar(self, ["SISTEM KOTA|Selamat datang kembali, SUBJEK AWAL."], sistem)
	# [Aksa menarik tangannya. Cahaya emas di lengannya meredup, tetapi pilar tetap menyala.]
	if _pemain.get_node_or_null("Aksa"):
		var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
		var tw := create_tween()
		tw.tween_property(aksa, "position:x", aksa.position.x - 4.0, 0.15)
		tw.tween_property(aksa, "position:x", aksa.position.x, 0.3)
	await _tunggu(0.6)
	await Percakapan.putar(self, [
		"AKSA|Subjek Awal...? Apa maksudnya?",
		"ALYA|Aksa, kau pernah mendengar istilah itu?",
		"AKSA|Tidak. Aku hanya tahu mereka memanggilku Subjek 07.",
		"NARA|Sistem kota mungkin menggunakan penamaan yang berbeda dari fasilitas karantina.",
		"AKSA|Itu bukan jawaban.",
		"NARA|Aku tahu.",
	])
	# [Wajah holografis Nara berubah seperti mengenali tempat itu. Ia menunduk dan mematikan proyeksi arsip.]
	if _nara:
		_nara.pindah_ke(Vector2(512, 230))
		await _tunggu(0.9)
		_nara.menyala_penuh(0.8)
		await _tunggu(0.5)
		_nara.pindah_ke(Vector2(470, 330))
	create_tween().tween_property(pita, "terang", 0.35, 0.4)
	await _tunggu(0.7)
	await Percakapan.putar(self, [
		"ALYA|Nara, kau mengenali istilah itu?",
		"NARA|Aku... pernah membaca fragmennya. Hanya itu yang bisa kupastikan.",
	])
	if _nara:
		_nara.pindah_ke(null)
	# [Terminal menampilkan peta arsip terdalam. Sektor terkunci terbuka: "ARSIP IDENTITAS — PROTOKOL AWAL".]
	create_tween().tween_property(pita, "terang", 1.0, 0.4)
	peta.modulate.a = 0.0
	peta.visible = true
	_suara.stream = GLITCH[0]
	_suara.play()
	await create_tween().tween_property(peta, "modulate:a", 1.0, 0.6).finished
	# sektor terkunci berkedip, gembok hilang, lalu label sektor tampil
	var kunci := peta.get_node("Sektor") as ColorRect
	var tepi_sektor := peta.get_node("TepiSektor") as Line2D
	var emas := Color(1.0, 0.85, 0.45)
	for k in 4:
		tepi_sektor.default_color = emas if k % 2 == 0 else Color(0.5, 1.0, 1.0, 0.9)
		await _tunggu(0.18)
	tepi_sektor.default_color = emas
	create_tween().tween_property(kunci, "color", Color(emas.r, emas.g, emas.b, 0.3), 0.4)
	create_tween().tween_property(peta.get_node("Gembok"), "modulate:a", 0.0, 0.4)
	for n in ["BilahLabel", "Label"]:
		create_tween().tween_property(peta.get_node(n), "modulate:a", 1.0, 0.5)
	await _tunggu(0.5)
	await Percakapan.putar(self, ["SISTEM KOTA|Akses lanjutan tersedia. Peringatan: pembukaan arsip akan mengaktifkan pemeriksaan pertahanan."], sistem)
	await Percakapan.putar(self, [
		"AKSA|Kita sudah sejauh ini. Aku tidak akan berhenti sekarang.",
		"NARA|Kalau begitu, kita harus bersiap.",
	])
	_kunci_pemain(false)
	_suara.stream = BUNYI_PINTU
	_suara.play()
	preload("res://Umum/Pintu/pintu_geser.gd").buka(lift_daun, 1.2)
	lift.atur_aktif(true)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_lift)
	_tahap = 3

# ------------------------------------------------------------------ ADEGAN 7 LIFT ARSIP
func _masuk_lift() -> void:
	if _tahap != 3:
		return
	_tahap = 4
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
		hud.sembunyikan(true)
	_kunci_pemain(true)
	_dilewati = false
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.minta_lewati.connect(_lewati)
	await _sin.pudar(false, 0.6)
	_sin.bilah(true)
	# pindah ke ruang lift (set terpisah di scene)
	_tempatkan_pemain(Vector2(1330, 704))
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa:
		aksa.flip_h = false
	if _alya:
		_alya.global_position = Vector2(1290, 690)
	if _nara:
		_nara.global_position = Vector2(1370, 600)
	_buat_kamera(Vector2(1440, 612), 1.5)
	# selama di dalam lift, kamera tidak boleh melihat lorong di balik dinding lift
	_kamera.limit_left = 1190
	_kamera.limit_right = 1530
	await _sin.pudar(true, 0.8)
	_sin.boleh_lewati = true
	var batal := func() -> bool: return _dilewati
	# [Kamera berhenti pada simbol kapsul terakhir, tetapi belum memperlihatkan nomor kapsul.]
	await _gerak_kamera($RuangLift/Relief/Kapsul7.global_position + Vector2(0, 6), 2.4, 2.2)
	await _tunggu(0.8)
	await _gerak_kamera(Vector2(1440, 612), 1.5, 1.4)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	await Percakapan.putar(self, [
		"ALYA|Tujuh kapsul. Sama seperti yang kau ceritakan dari arsip sebelumnya.",
		"AKSA|Enam kosong dan satu berisi aku.",
		"NARA|Catatan itu belum tentu menggambarkan seluruh peristiwa.",
		"AKSA|Kau selalu punya alasan untuk tidak menjawab.",
		"NARA|Karena aku tidak ingin ingatan yang rusak berubah menjadi kebenaran di kepalamu.",
	], {}, batal)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	# [Lift mulai bergerak. Suara sistem terdengar dari pengeras yang sudah lama mati.]
	_lift_jalan = true
	_suara.stream = BUNYI_MEKANIS
	_suara.play()
	_getar_terus()
	var sistem := {"SISTEM KOTA": $RuangLift/Pengeras}
	await Percakapan.putar(self, [
		"SISTEM KOTA|Protokol Subjek Awal aktif kembali.",
		"SISTEM KOTA|Memeriksa status simpul pertahanan...",
		"SISTEM KOTA|Respons tidak dikenal terdeteksi di sektor terdalam.",
	], sistem, batal)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	# [Lampu lift berubah merah. Suara mekanis sangat jauh, seperti sesuatu yang besar bergerak.]
	create_tween().tween_property(lampu_lift, "color", Color(1.0, 0.2, 0.15), 0.4)
	create_tween().tween_property($RuangLift/Dinding, "color", Color(0.35, 0.1, 0.1), 0.4)
	if _tw_musik and _tw_musik.is_valid():
		_tw_musik.kill()
	_tw_musik = create_tween()
	_tw_musik.tween_property(_musik, "volume_db", -45.0, 0.6)
	_tw_musik.tween_callback(_musik.stop)
	for k in 2:
		if _dilewati:
			await _selesai_lewati_lift()
			return
		_suara.stream = BUNYI_ALARM
		_suara.volume_db = -14.0
		_suara.play()
		await _tunggu(0.7)
	_suara.volume_db = -6.0
	_suara.stream = BUNYI_MEKANIS
	_suara.pitch_scale = 0.55
	_suara.play()
	await _tunggu(1.0)
	_suara.pitch_scale = 1.0
	if _dilewati:
		await _selesai_lewati_lift()
		return
	await Percakapan.putar(self, [
		"ALYA|Apa itu?",
		"NARA|Sistem pertahanan kota mulai aktif. Kita harus mencapai arsip sebelum seluruh akses tertutup.",
		"AKSA|Nara, apa yang sebenarnya menungguku di bawah sana?",
	], {}, batal)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	# [Nara tidak langsung menjawab. Proyeksinya bergetar. Ekspresi hampir menyerupai kesedihan.]
	if _nara:
		_nara.berkedip(1.4)
		var asal: Vector2 = _nara.global_position
		for k in 10:
			if _dilewati:
				break
			_nara.global_position = asal + Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0))
			await _tunggu(0.06)
		_nara.global_position = asal
	await _tunggu(0.8)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	await Percakapan.putar(self, [
		"NARA|Seseorang yang seharusnya tidak pernah dilupakan.",
		"AKSA|Siapa?",
	], {}, batal)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	# [Lift berhenti. Pintu terbuka sedikit: lorong putih, kapsul penyimpanan, simbol yang sama dengan gelang Aksa.]
	_lift_jalan = false
	_suara.stream = BUNYI_PINTU
	_suara.play()
	await _tunggu(0.5)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(pintu_lift_a, "size:y", pintu_lift_a.size.y - 40.0, 1.4)
	tw.tween_property(pintu_lift_b, "position:y", pintu_lift_b.position.y + 40.0, 1.4)
	tw.tween_property(lampu_lift, "color", Color(0.9, 0.95, 1.0), 1.4)
	tw.tween_property($RuangLift/CahayaCelah, "energy", 1.4, 1.4)   # cahaya putih dari celah pintu
	tw.tween_property($RuangLift/DindingLuar, "modulate:a", 0.0, 1.4)  # dinding luar lift memudar, lorong terlihat
	while tw.is_running() and not _dilewati:
		await (Engine.get_main_loop() as SceneTree).process_frame
	if _dilewati:
		if tw.is_valid():
			tw.kill()
		await _selesai_lewati_lift()
		return
	if _nara:
		_nara.kilat_gelang(2.0)
	await _tunggu(0.6)
	# pintu terbuka sedikit: kamera melihat ke balik pintu
	_kamera.limit_right = 2240
	await _gerak_kamera(Vector2(1620, 620), 1.5, 1.6)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	await Percakapan.putar(self, ["SISTEM KOTA|...Subjek Awal... arsip belum selesai..."], {"SISTEM KOTA": $Lorong/Pengeras}, batal)
	if _dilewati:
		await _selesai_lewati_lift()
		return
	# buka penuh agar bisa dilewati, lalu Aksa melangkah keluar, Alya menyusul
	create_tween().tween_property(pintu_lift_b, "position:y", pintu_lift_b.position.y + 60.0, 0.6)
	create_tween().tween_property(pintu_lift_a, "size:y", 2.0, 0.6)
	await _tunggu(0.4)
	if aksa:
		aksa.play("walk")
		aksa.flip_h = false
	# 120 px/detik = kecepatan jalan Aksa (langkah tidak terseret)
	var tw_jalan := create_tween()
	tw_jalan.tween_property(_pemain, "global_position:x", _pemain.global_position.x + 300.0, 2.5)
	while tw_jalan.is_running() and not _dilewati:
		await (Engine.get_main_loop() as SceneTree).process_frame
	if _dilewati:
		if tw_jalan.is_valid():
			tw_jalan.kill()
		await _selesai_lewati_lift()
		return
	if aksa:
		aksa.play("idle")
	# Alya menyusul sendiri (alya_pendamping mengikuti Aksa)
	# [Nara tetap diam beberapa detik sebelum proyeksinya kembali stabil.]
	if _nara:
		_nara.pindah_ke(Vector2(1440, 620))
		_nara.berkedip(2.0)
	await _tunggu(2.4)
	if _nara:
		_nara.pindah_ke(null)
	await _tunggu(0.6)
	if is_instance_valid(_sin):
		_sin.boleh_lewati = false
	await _bab_selesai()

func _lewati() -> void:
	_dilewati = true
	Gelembung.tutup_semua()
	if _nara:
		_nara.hentikan_bicara()

func _selesai_lewati_lift() -> void:
	_lift_jalan = false
	if is_instance_valid(_sin):
		_sin.boleh_lewati = false
	if _tw_musik and _tw_musik.is_valid():
		_tw_musik.kill()
	_musik.stop()
	if _nara:
		_nara.pindah_ke(null)
	await _bab_selesai()

func _bab_selesai() -> void:
	# [Layar memudar menjadi hitam. "BAB 3 SELESAI". Musik penutup: gema kota, nada rendah mekanis, melodi tipis.]
	if _tw_musik and _tw_musik.is_valid():
		_tw_musik.kill()
	_amb.volume_db = -10.0
	_amb.pitch_scale = 0.8
	_musik.stream = MUSIK_PENUTUP
	_musik.volume_db = -30.0
	_musik.play()
	create_tween().tween_property(_musik, "volume_db", -10.0, 3.0)
	await _sin.pudar(false, 1.6)
	_sin.bilah(false)
	var lapis := CanvasLayer.new()
	lapis.layer = 70
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	var wadah := VBoxContainer.new()
	wadah.alignment = BoxContainer.ALIGNMENT_CENTER
	wadah.add_theme_constant_override("separation", 8)
	wadah.modulate.a = 0.0
	var judul := Label.new()
	judul.text = "BAB 3 SELESAI"
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_size_override("font_size", 20)
	judul.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	var sub := Label.new()
	sub.text = "Kota Ananta"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 9)
	sub.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	var ringkasan := Label.new()
	ringkasan.text = "Fragmen Arsip: %d / %d" % [Arsip.jumlah_bab("bab3"), Arsip.total_bab("bab3")]
	ringkasan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ringkasan.add_theme_font_size_override("font_size", 9)
	ringkasan.add_theme_color_override("font_color", Color(0.75, 0.95, 0.82))
	var jeda := Control.new()
	jeda.custom_minimum_size = Vector2(0, 6)
	var baris_tombol := HBoxContainer.new()
	baris_tombol.alignment = BoxContainer.ALIGNMENT_CENTER
	baris_tombol.add_theme_constant_override("separation", 14)
	var btn_ulangi := _buat_tombol_penutup("Ulangi Bab 3", Color(0.95, 0.85, 0.6, 0.85))
	var btn_menu := _buat_tombol_penutup("Kembali ke Menu", Color(0.55, 0.92, 0.86, 0.85))
	btn_ulangi.pressed.connect(func() -> void:
		Arsip.reset()
		Relasi.reset()
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_awal_bab3))
	btn_menu.pressed.connect(func() -> void:
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_menu))
	baris_tombol.add_child(btn_ulangi)
	baris_tombol.add_child(btn_menu)
	wadah.add_child(judul)
	wadah.add_child(sub)
	wadah.add_child(ringkasan)
	wadah.add_child(jeda)
	wadah.add_child(baris_tombol)
	tengah.add_child(wadah)
	lapis.add_child(tengah)
	add_child(lapis)
	await create_tween().tween_property(wadah, "modulate:a", 1.0, 1.5).finished
	btn_ulangi.grab_focus()
	_tahap = 5

func _buat_tombol_penutup(teks: String, warna_tepi: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.96))
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.04, 0.07, 0.1, 0.9)
	gaya.border_color = warna_tepi
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 12
	gaya.content_margin_right = 12
	gaya.content_margin_top = 5
	gaya.content_margin_bottom = 5
	var sorot := gaya.duplicate() as StyleBoxFlat
	sorot.bg_color = Color(0.09, 0.16, 0.22, 0.95)
	b.add_theme_stylebox_override("normal", gaya)
	b.add_theme_stylebox_override("hover", sorot)
	b.add_theme_stylebox_override("focus", sorot)
	return b

# ------------------------------------------------------------------ pembantu
func _getar_terus() -> void:
	while _lift_jalan and is_instance_valid(_kamera):
		_kamera.offset = Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8)) * float(Engine.get_meta("getaran", 1.0))
		await _tunggu(0.05)
	if is_instance_valid(_kamera):
		_kamera.offset = Vector2.ZERO

func _kunci_pemain(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.play("idle")
	if _nara:
		_nara.tunda_petunjuk = 9999.0 if kunci else 20.0

func _kaki() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

func _tempatkan_pemain(kaki_baru: Vector2) -> void:
	_pemain.global_position += kaki_baru - _kaki()
	_pemain.velocity = Vector2.ZERO

func _buat_kamera(pusat: Vector2, zoom: float) -> void:
	_kamera = Camera2D.new()
	add_child(_kamera)
	_kamera.global_position = pusat
	_kamera.zoom = Vector2(zoom, zoom)
	_kamera.make_current()

func _gerak_kamera(ke: Vector2, zoom: float, lama: float) -> void:
	if is_instance_valid(_sin) and _dilewati:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _tunggu(lama)
	if is_instance_valid(_sin) and _dilewati and tw.is_valid():
		tw.kill()

func _tunggu(detik: float) -> void:
	var t := 0.0
	while t < detik and not (is_instance_valid(_sin) and _dilewati):
		await (Engine.get_main_loop() as SceneTree).process_frame
		if not (Engine.get_main_loop() as SceneTree).paused:     # menu jeda: waktu adegan ikut berhenti
			t += get_process_delta_time()

func _tunggu_nyata(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false).timeout
