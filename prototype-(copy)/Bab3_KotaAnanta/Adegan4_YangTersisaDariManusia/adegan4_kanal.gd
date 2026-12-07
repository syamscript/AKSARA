# BAB 3 - ADEGAN 4: YANG TERSISA DARI MANUSIA  (Kanal & Distrik Industri, x 8320 - 9536)
# Naskah: storyline Bab 3 Adegan 4. PERUBAHAN: proyek tanpa pertarungan (revisi dosen), jadi
# "Pertarungan dimulai / setelah musuh dikalahkan" diganti bagian MENYELINAP di KANAL DUA TINGKAT:
#   - Titian atas (y 1056) dan lantai bawah tepi kanal (y 1248). 3 Mutan Kota berpatroli di lantai bawah.
#   - Lampu sorot di plafon menerangi sebagian titian. Aksa di bagian yang terang = terlihat mutan di bawah.
#     Kotak sekring (E) memadamkan lampu pasangannya beberapa detik (berkedip sebelum menyala lagi).
#   - Titian terputus oleh reruntuhan: Aksa harus turun ke lantai bawah, bersembunyi di balik peti saat mutan
#     menghadap ke arahnya, lalu naik lagi lewat tangga girder.
#   - Terlihat = layar memudar, kembali ke titik simpan terakhir (awal tiap bagian titian).
#   - Sampai di sisi kanal (kanan, zona aman di luar jangkauan pandang) -> Nara menyarankan panel alarm (BUKAN dari naskah).
#     Panel alarm (E) membunyikan sirene di sisi kiri: para mutan terpancing ke arah suara lalu menghilang ke kabut
#     dan air gelap (pengganti "setelah musuh dikalahkan").
# Urutan:
#   1. Jalur menurun, air gelap, tulisan evakuasi. Kamera ke bawah: pintu kendaraan terbuka, sosok di kabut.
#      ALYA / NARA. Mutan muncul (pelat logam, kabel di punggung). AKSA / NARA.
#   2. Menyelinap.
#   3. Alya menemukan lencana pekerja: ALYA / AKSA / NARA / ALYA. Lencana diletakkan kembali.
#   4. Terminal evakuasi (E): ECHO PETUGAS / ECHO WARGA / ECHO PETUGAS, terputus.
#      ALYA / AKSA / ALYA / AKSA / NARA / ALYA / NARA / AKSA.
#   5. Dengung berat dari arah menara, peta holografis -> tujuan "Buka akses Menara Distribusi".
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Pilihan = preload("res://Umum/Dialog/pilihan.gd")
const Relasi = preload("res://Umum/Relasi/relasi.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const TEX_TERMINAL_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/terminal_aktif.png")
const GLITCH := [preload("res://SFX/UI/glitch_01.wav"), preload("res://SFX/UI/glitch_02.wav")]
const BUNYI_KETAHUAN := preload("res://SFX/UI/error_02.wav")
const BUNYI_GESEK := preload("res://SFX/Environment/metal_debris_01.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/metal_clang_01.wav")
const BUNYI_TERMINAL := preload("res://SFX/Interaction/terminal_beep_01.wav")
const BUNYI_AMBIL := preload("res://SFX/Interaction/archive_pickup.wav")
const BUNYI_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_PINTU_BLAST := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_ALARM := preload("res://SFX/UI/error_01.wav")
const BUNYI_SAKELAR := preload("res://SFX/Interaction/terminal_beep_01.wav")
const TEX_KUSEN_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/pintu_kusen_aktif.png")

@export var tujuan_sebelum := "Capai Distrik Industri dan cari jalur menuju Menara Distribusi"
@export var tujuan_menyelinap := "Lewati para mutan tanpa terlihat"        # BUKAN dari naskah (pengganti pertarungan)
@export var tujuan_akhir := "Buka akses Menara Distribusi"
@export var tujuan_alarm := "Nyalakan panel alarm kanal untuk memancing mereka menjauh"   # BUKAN dari naskah
@export var titik_ulang := Vector2(8545, 1056)     # kaki Aksa saat terlihat mutan (titik simpan; maju per bagian titian)
@export var titik_simpan: Array[Vector2] = [Vector2(8890, 1056), Vector2(9245, 1056)]   # puncak tangga girder titian 2 & 3
@export var lama_padam := 5.0                      # detik lampu sorot padam setelah sekring ditekan
@export var jarak_sorot := 300.0                   # mutan sejauh ini (horizontal) melihat Aksa di bagian titian yang terang
@export var tujuan_lencana := "Turun ke tepi kanal dan periksa sisa perangkat"   # BUKAN dari naskah
@export var tujuan_terminal := "Periksa terminal evakuasi"   # BUKAN dari naskah
@export var putar_sinematik := true
@export_file("*.tscn") var scene_menara := "res://Bab3_KotaAnanta/Adegan5_SimpulYangTerputus/menara_distribusi.tscn"

@onready var mutan := [$Mutan1, $Mutan2, $Mutan3]
@onready var pintu_kendaraan: Sprite2D = $Kendaraan/Pintu
@onready var kabut: Node2D = $Kabut
@onready var sisa_perangkat = $SisaPerangkat
@onready var lencana: Sprite2D = $SisaPerangkat/Lencana
@onready var kilau: PointLight2D = $SisaPerangkat/Kilau
@onready var terminal = $Terminal
@onready var echo_petugas: Sprite2D = $Terminal/EchoPetugas
@onready var echo_warga: Sprite2D = $Terminal/EchoWarga
@onready var peta: Node2D = $PetaHolo
@onready var air_kilau: Line2D = $Air/Kilau
@onready var panel_alarm = $PanelAlarm
@onready var sirene: Node2D = $Sirene
@onready var lampu_sorot: Array = $LampuSorot.get_children()
@onready var sakelar: Array = $Sakelar.get_children()

var _tahap := 0     # 0 awal, 1 menyelinap, 2 sedang diulang, 3 lolos (panel alarm), 6 alarm, 7 lencana, 4 terminal, 5 selesai
var _alarm_ditawarkan := false
var _sembunyi := 0
var _suara: AudioStreamPlayer
var _dengung: AudioStreamPlayer
var _pemain: CharacterBody2D
var _nara
var _kamera: Camera2D
var _sin
var _t := 0.0
var _pernah_ketahuan := false
var _padam: Array[float] = []        # sisa detik padam per lampu sorot (0 = menyala)
var _dilewati := false

func _ready() -> void:
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	_dengung = AudioStreamPlayer.new()
	_dengung.stream = BUNYI_DENGUNG
	_dengung.volume_db = -40.0
	add_child(_dengung)
	for m in mutan:
		m.modulate.a = 0.0
	echo_petugas.visible = false
	echo_warga.visible = false
	peta.visible = false
	lencana.visible = true
	kilau.energy = 0.0
	sisa_perangkat.atur_aktif(false)
	sisa_perangkat.dipakai.connect(_periksa_lencana)
	terminal.atur_aktif(false)
	terminal.dipakai.connect(_putar_terminal)
	panel_alarm.atur_aktif(false)
	panel_alarm.dipakai.connect(_bunyikan_alarm)
	for i in sakelar.size():
		sakelar[i].atur_aktif(false)
		sakelar[i].dipakai.connect(_padamkan.bind(i))
	for l in lampu_sorot:
		_padam.append(0.0)
	$PintuMenara.dipakai.connect(_masuk_menara)
	$PemicuAwal.body_entered.connect(_masuk)
	$PemicuAman.body_entered.connect(_sampai_aman)
	for p in $Persembunyian.get_children():
		var a := p.get_node("Area") as Area2D
		a.body_entered.connect(func(b: Node) -> void: if _pemain_ok(b): _sembunyi += 1)
		a.body_exited.connect(func(b: Node) -> void: if _pemain_ok(b): _sembunyi = maxi(0, _sembunyi - 1))

func _pemain_ok(b: Node) -> bool:
	return b is CharacterBody2D and b.name == "Player"

func _process(delta: float) -> void:
	_t += delta
	# kabut bergerak pelan
	for i in kabut.get_child_count():
		var k := kabut.get_child(i) as Node2D
		k.position.x += sin(_t * 0.3 + i) * 6.0 * delta
		k.modulate.a = float(k.get_meta("alpha", 0.06)) * (0.75 + 0.25 * sin(_t * 0.5 + i * 1.7))
	# kilau di permukaan air
	air_kilau.position.x = fposmod(_t * 18.0, 64.0) - 32.0
	air_kilau.default_color.a = 0.25 + 0.15 * sin(_t * 2.0)
	_perbarui_lampu(delta)
	if (_tahap == 1 or _tahap == 3) and _pemain:
		var kaki := _kaki()
		# titik simpan maju saat Aksa sampai di awal titian berikutnya
		for t in titik_simpan:
			if t.x > titik_ulang.x and kaki.x >= t.x and absf(kaki.y - t.y) < 12.0 and _pemain.is_on_floor():
				titik_ulang = t
		for m in mutan:
			if m.melihat(kaki, _sembunyi > 0):
				_ketahuan(m)
				return
		var m_sorot = _terlihat_sorot(kaki)
		if m_sorot:
			_ketahuan(m_sorot)

## Lampu sorot: hitung mundur padam, berkedip 1 detik sebelum menyala lagi.
func _perbarui_lampu(delta: float) -> void:
	for i in lampu_sorot.size():
		var nyala := true
		if _padam[i] > 0.0:
			_padam[i] = maxf(_padam[i] - delta, 0.0)
			nyala = _padam[i] <= 0.0 or (_padam[i] < 1.0 and fmod(_padam[i], 0.25) < 0.1)
		_tampil_lampu(lampu_sorot[i], nyala)

func _tampil_lampu(l: Node2D, nyala: bool) -> void:
	(l.get_node("Kerucut") as CanvasItem).visible = nyala
	(l.get_node("Sorot") as CanvasItem).visible = nyala
	(l.get_node("Cahaya") as PointLight2D).energy = 0.9 if nyala else 0.0
	(l.get_node("Gambar") as CanvasItem).modulate = Color.WHITE if nyala else Color(0.35, 0.35, 0.4)

func _lampu_nyala(i: int) -> bool:
	return _padam[i] <= 0.0

## Aksa berdiri di bagian titian yang disorot lampu yang menyala -> mutan terdekat di bawah melihatnya.
func _terlihat_sorot(kaki: Vector2):
	for i in lampu_sorot.size():
		if not _lampu_nyala(i):
			continue
		var l: Node2D = lampu_sorot[i]
		var zl := float(l.get_meta("zona_kiri")); var zr := float(l.get_meta("zona_kanan"))
		if kaki.x < zl or kaki.x > zr or absf(kaki.y - 1056.0) > 14.0:
			continue
		for m in mutan:
			if m.aktif and absf(m.global_position.x - kaki.x) < jarak_sorot:
				return m
	return null

func _padamkan(i: int) -> void:
	if _tahap != 1 and _tahap != 3:
		return
	_padam[i] = lama_padam
	_suara.stream = BUNYI_SAKELAR
	_suara.play()

func _kaki() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

# ------------------------------------------------------------------ 1. MASUK: KABUT, KENDARAAN, MUTAN MUNCUL
func _masuk(b: Node) -> void:
	if not _pemain_ok(b) or _tahap != 0:
		return
	_tahap = -1   # pengenalan; deteksi baru aktif setelah dialog
	_pemain = b as CharacterBody2D
	_nara = get_tree().get_first_node_in_group("nara")
	_atur_bgm(-26.0, 2.0)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == tujuan_sebelum:
		hud.selesai()
	var batal := func() -> bool: return _dilewati
	if putar_sinematik:
		_dilewati = false
		_kunci_pemain(true)
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.bilah(true)
		_sin.minta_lewati.connect(_lewati)
		if hud:
			hud.sembunyikan(true)
		_buat_kamera(Vector2(8990, 1110), 0.85)
		_kamera.global_position = _pemain.get_node("Camera2D").get_screen_center_position()
		_sin.boleh_lewati = true
		await _gerak_kamera(Vector2(8990, 1110), 0.85, 2.2)
	if not _dilewati:
		# [Sebuah pintu kendaraan terbuka dan beberapa sosok bergerak di dalam kabut.]
		_suara.stream = BUNYI_PINTU
		_suara.play()
		create_tween().tween_property(pintu_kendaraan, "rotation", -0.6, 0.5).set_trans(Tween.TRANS_BACK)
		for m in mutan:
			m.modulate = Color(0.5, 0.55, 0.6, 0.0)
			create_tween().tween_property(m, "modulate:a", 0.45, 1.4)
		_sosok_bergerak()
		await _tunggu(1.0)
	if not _dilewati:
		await Percakapan.putar(self, [
			"ALYA|Ada gerakan di depan.",
			"NARA|Tiga entitas biologis terdeteksi. Struktur tubuh mereka mengandung fragmen perangkat kota.",
		], {}, batal)
	if not _dilewati:
		# [Mutan Kota muncul. Pelat logam seperti pelindung pekerja; kabel menjulur dari punggung.]
		_suara.stream = BUNYI_GESEK
		_suara.play()
		for m in mutan:
			create_tween().tween_property(m, "modulate", Color.WHITE, 0.8)
		await _tunggu(0.9)
	if not _dilewati:
		await Percakapan.putar(self, [
			"AKSA|Mereka berbeda dari mutan di hutan.",
			"NARA|Lingkungan dan paparan energi memengaruhi bentuk mutasi. Jangan menganggap pola serangan mereka sama.",
		], {}, batal)
	if _dilewati:
		pintu_kendaraan.rotation = -0.6
		for m in mutan:
			create_tween().tween_property(m, "modulate", Color.WHITE, 0.05)
	# [Pertarungan dimulai.] -> DIGANTI menyelinap (revisi dosen: tanpa pertarungan)
	if putar_sinematik:
		await _kembali_kamera()
	for m in mutan:
		m.atur_ulang()
		m.aktif = true
	for s_ in sakelar:
		s_.atur_aktif(true)
	_tahap = 1
	if hud:
		hud.atur(tujuan_menyelinap)
	await Percakapan.putar(self, [
		"NARA|Lewat titian atas. Lampu sorot akan memperlihatkanmu dari bawah, jadi padamkan dulu lewat kotak sekring.",   # BUKAN dari naskah
		"NARA|Kalau titiannya runtuh, turun dan bersembunyi di balik peti. Bergeraklah saat mereka membelakangimu.",   # BUKAN dari naskah
	])

## Mutan bergeser keluar dari kendaraan menuju titik patroli (dalam kabut)
func _sosok_bergerak() -> void:
	var asal: Vector2 = $Kendaraan.position
	for i in mutan.size():
		var m = mutan[i]
		var tujuan: Vector2 = m.position
		if absf(tujuan.y - asal.y) > 4.0:
			continue          # mutan di lantai lain sudah berada di kabut
		m.position = asal + Vector2(20 + i * 6, 0)
		m.arah = -1.0 if tujuan.x < m.position.x else 1.0
		m._hadap()
		m.sprite.play("jalan")
		var tw := create_tween()
		tw.tween_interval(0.5 * i)
		tw.tween_property(m, "position", tujuan, 2.4)
		tw.tween_callback(func() -> void: m.sprite.play("diam"))
		while tw.is_running() and not _dilewati:
			await (Engine.get_main_loop() as SceneTree).process_frame
		if _dilewati and tw.is_valid():
			tw.kill()

# ------------------------------------------------------------------ 2. MENYELINAP
func _ketahuan(m) -> void:
	_tahap = 2
	m.kaget()
	_suara.stream = BUNYI_KETAHUAN
	_suara.play()
	_kunci_pemain(true)
	for x in mutan:
		x.aktif = false
	var lapis := _layar_warna(Color(0.6, 0.05, 0.05, 0.0))
	await create_tween().tween_property(lapis.get_child(0), "color:a", 0.45, 0.15).finished
	await create_tween().tween_property(lapis.get_child(0), "color", Color(0, 0, 0, 1), 0.5).finished
	_tempatkan_pemain(titik_ulang)
	var alya = get_tree().get_first_node_in_group("alya")
	if alya and alya.has_method("_susul"):
		alya._susul()
	for x in mutan:
		x.atur_ulang()
	for i in _padam.size():
		_padam[i] = 0.0
	_sembunyi = 0
	await _tunggu(0.4)
	await create_tween().tween_property(lapis.get_child(0), "color:a", 0.0, 0.5).finished
	lapis.queue_free()
	_kunci_pemain(false)
	for x in mutan:
		x.aktif = true
	_tahap = 3 if _alarm_ditawarkan else 1
	if not _pernah_ketahuan:
		_pernah_ketahuan = true
		await Percakapan.putar(self, ["NARA|Mereka melihatmu. Padamkan lampunya dulu, atau tunggu di balik peti sampai mereka berbalik."])   # BUKAN dari naskah

# ------------------------------------------------------------------ 3. LOLOS -> PANEL ALARM -> LENCANA PEKERJA
func _sampai_aman(b: Node) -> void:
	if not _pemain_ok(b) or _tahap != 1:
		return
	_tahap = 3
	if _alarm_ditawarkan:
		return
	_alarm_ditawarkan = true
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	panel_alarm.atur_aktif(true)
	(panel_alarm.get_node("Lampu") as PointLight2D).energy = 0.6
	await Percakapan.putar(self, [
		"NARA|Mereka masih menjaga jalur ini. Panel alarm kanal di dekatmu masih berfungsi. Bunyikan, dan suaranya akan menarik mereka menjauh.",   # BUKAN dari naskah
	])
	if hud and _tahap == 3:
		hud.atur(tujuan_alarm)

func _bunyikan_alarm() -> void:
	if _tahap != 3 and not (_alarm_ditawarkan and _tahap == 1):
		return
	_tahap = 6
	for s_ in sakelar:
		s_.atur_aktif(false)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	_kunci_pemain(true)
	(panel_alarm.get_node("Lampu") as PointLight2D).energy = 0.0
	_suara.stream = BUNYI_TERMINAL
	_suara.play()
	if putar_sinematik:
		_dilewati = false
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.bilah(true)
		_sin.minta_lewati.connect(_lewati)
		if hud:
			hud.sembunyikan(true)
		_buat_kamera(Vector2(8960, 1130), 0.6)
		_kamera.global_position = _pemain.get_node("Camera2D").get_screen_center_position()
		_sin.boleh_lewati = true
		await _gerak_kamera(Vector2(8960, 1130), 0.6, 1.2)
	# sirene berbunyi; para mutan menoleh lalu berjalan ke arah suara dan hilang di kabut / air gelap
	var cahaya := sirene.get_node("Cahaya") as PointLight2D
	var tw_sirene: Tween
	if not _dilewati:
		create_tween().tween_property(sirene.get_node("Gambar"), "modulate", Color(1.6, 0.45, 0.4), 0.3)
		tw_sirene = create_tween().set_loops(6)
		tw_sirene.tween_callback(func() -> void:
			_suara.stream = BUNYI_ALARM
			_suara.play())
		tw_sirene.tween_property(cahaya, "energy", 2.0, 0.25)
		tw_sirene.tween_property(cahaya, "energy", 0.15, 0.35)
	var akhir: Tween
	for i in mutan.size():
		akhir = mutan[i].pancing(sirene.global_position.x, 0.3 + 0.25 * i)
	while akhir and akhir.is_running() and not _dilewati:
		await (Engine.get_main_loop() as SceneTree).process_frame
	if _dilewati:
		if tw_sirene and tw_sirene.is_valid():
			tw_sirene.kill()
		for m in mutan:
			m.aktif = false
			m.visible = false
			m.modulate.a = 0.0
			m.remove_from_group("musuh")
		cahaya.energy = 0.0
		sirene.get_node("Gambar").modulate = Color(0.55, 0.35, 0.35)
	else:
		await _tunggu(0.4)
		create_tween().tween_property(cahaya, "energy", 0.0, 0.6)
		create_tween().tween_property(sirene.get_node("Gambar"), "modulate", Color(0.55, 0.35, 0.35), 0.6)
	if putar_sinematik:
		await _kembali_kamera()
	else:
		_kunci_pemain(false)
	_atur_bgm(-18.0, 2.0)
	kilau.energy = 0.0
	create_tween().tween_property(kilau, "energy", 0.85, 0.4)
	sisa_perangkat.atur_aktif(true)
	if hud:
		hud.atur(tujuan_lencana)
	_tahap = 7

func _periksa_lencana() -> void:
	if _tahap != 7:
		return
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == tujuan_lencana:
		hud.selesai()
	# [Alya menemukan lencana pekerja di dekat sisa perangkat.]
	_suara.stream = BUNYI_AMBIL
	_suara.play()
	lencana.visible = false
	kilau.energy = 0.0
	await Percakapan.putar(self, [
		"ALYA|Lencana ini masih terbaca. Mereka pekerja pemeliharaan kota.",
		"AKSA|Apa mereka berubah menjadi seperti itu?",
		"NARA|Aku tidak dapat memastikan apakah seluruh entitas tersebut dulunya manusia. Data biologisnya sudah terlalu rusak.",
		"ALYA|Mereka mungkin hanya sedang bekerja ketika semuanya terjadi.",
	])
	# [Alya meletakkan lencana itu kembali.]
	lencana.visible = true
	await _tunggu_nyata(0.4)
	_kunci_pemain(true)
	var idx: int = await Pilihan.tampil(self, [
		"Minta Nara fokus mencari jalur aman",
		"Desak Nara jelaskan soal mutasi",
		"Dukung tekad Alya",
	])
	_kunci_pemain(false)
	var kode: String = ["A", "B", "C"][idx]
	Relasi.catat_pilihan("bab3_lencana_pekerja", kode)
	match kode:
		"A":
			await Percakapan.putar(self, [
				"AKSA|Kita tidak bisa menolong mereka sekarang. Nara, fokus ke jalur menuju menara.",
				"NARA|Baik. Aku memprioritaskan rute aman menuju terminal berikutnya.",
			])
		"B":
			await Percakapan.putar(self, [
				"AKSA|Kalau kau tahu energi bisa mengubah manusia seperti itu, kenapa baru bilang sekarang?",
				"NARA|Karena aku belum memiliki bukti seberapa jauh mutasi itu memengaruhi ingatan mereka.",
			])
		"C":
			await Percakapan.putar(self, [
				"AKSA|Kau benar, Alya. Jangan sampai pengorbanan mereka terulang lagi.",
				"ALYA|Terima kasih, Aksa. Ayo kita periksa terminal evakuasinya.",
			])
	terminal.atur_aktif(true)
	if hud:
		hud.atur(tujuan_terminal)
	_tahap = 4

# ------------------------------------------------------------------ 4. TERMINAL EVAKUASI
func _putar_terminal() -> void:
	var hud_t = get_tree().get_first_node_in_group("tujuan_hud")
	if hud_t and hud_t.tujuan_sekarang == tujuan_terminal:
		hud_t.selesai()
	_suara.stream = BUNYI_TERMINAL
	_suara.play()
	(terminal.get_node("Layar") as Sprite2D).texture = TEX_TERMINAL_AKTIF
	for e in [echo_petugas, echo_warga]:
		e.modulate = Color(0.6, 1.0, 1.0, 0.0)
		e.visible = true
		create_tween().tween_property(e, "modulate:a", 0.9, 0.5)
	await _tunggu(0.6)
	var sumber := {"ECHO PETUGAS": echo_petugas, "ECHO WARGA": echo_warga}
	await Percakapan.putar(self, [
		"ECHO PETUGAS|Evakuasi distrik timur ditunda. Jalur menuju pusat tidak dapat digunakan. Semua warga diminta menuju tempat perlindungan.",
		"ECHO WARGA|Tapi keluarga saya masih di menara selatan!",
		"ECHO PETUGAS|Kami sedang mengusahakan akses. Mohon tetap tenang.",
	], sumber)
	# [Rekaman terputus sebelum jawaban warga terdengar.]
	for k in 5:
		_suara.stream = GLITCH[k % 2]
		_suara.play()
		echo_petugas.visible = k % 2 == 1
		echo_warga.visible = k % 2 == 1
		await _tunggu(0.06)
	echo_petugas.visible = false
	echo_warga.visible = false
	await _tunggu(0.6)
	await Percakapan.putar(self, [
		"ALYA|Mereka bahkan tidak sempat menyelesaikan evakuasi.",
		"AKSA|Kita tidak bisa mengubah apa yang terjadi pada mereka.",
		"ALYA|Aku tahu. Tapi setidaknya kita tidak boleh mengulang kesalahan yang sama.",
		"AKSA|Kalau begitu, kita cari tahu siapa yang mengaktifkan jaringan itu lagi.",
		"NARA|Ada catatan bahwa beberapa generasi setelah Peleburan, manusia di permukaan menemukan kembali simpul energi purba. Mereka menggunakannya sebagai sumber daya untuk menopang megastruktur.",
		"ALYA|Saranjana dan kota-kota terapung.",
		"NARA|Benar. Hubungan langsung antara aktivasi modern dan kondisi sekarang masih perlu dibuktikan.",
		"AKSA|Jadi dunia di atas mungkin sedang mengulangi sesuatu yang pernah menghancurkan kota ini.",
	])
	await _dengung_menara()

# ------------------------------------------------------------------ 5. DENGUNG MENARA + PETA HOLOGRAFIS
func _dengung_menara() -> void:
	# [Dengung berat terdengar dari arah menara.]
	_dengung.play()
	create_tween().tween_property(_dengung, "volume_db", -4.0, 1.2)
	var kam := get_viewport().get_camera_2d()
	if kam:
		for k in 14:
			kam.offset = Vector2(randf_range(-2, 2), randf_range(-2, 2)) * float(Engine.get_meta("getaran", 1.0))
			await _tunggu(0.05)
		kam.offset = Vector2.ZERO
	# [Peta holografis menunjukkan jalur menuju pusat distribusi energi.]
	peta.modulate.a = 0.0
	peta.visible = true
	_suara.stream = GLITCH[0]
	_suara.play()
	await create_tween().tween_property(peta, "modulate:a", 1.0, 0.6).finished
	var jalur := peta.get_node("Jalur") as Line2D
	jalur.default_color.a = 1.0
	create_tween().tween_property(_dengung, "volume_db", -18.0, 3.0)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_akhir)
	_tahap = 5
	$PintuMenara.atur_aktif(true)
	($PintuMenara/Kusen as Sprite2D).texture = TEX_KUSEN_AKTIF
	# titik pada peta berkedip
	var titik := peta.get_node("Titik") as CanvasItem
	while is_inside_tree():
		titik.visible = not titik.visible
		await _tunggu(0.45)

# ------------------------------------------------------------------ 6. PINTU KE MENARA DISTRIBUSI (Adegan 5)
func _masuk_menara() -> void:
	_suara.stream = BUNYI_PINTU_BLAST
	_suara.play()
	_atur_bgm(-40.0, 0.9)
	if _pemain:
		_kunci_pemain(true)
	await PintuGeser.buka($PintuMenara/Daun, 0.7).finished
	var s = Sinematik.new()
	add_child(s)
	await s.pudar(false, 0.9)
	get_tree().change_scene_to_file(scene_menara)

# ------------------------------------------------------------------ pembantu
func _atur_bgm(db: float, lama := 1.8) -> void:
	var m = get_tree().get_first_node_in_group("musik_bab3")
	if m and m.has_method("atur_volume_musik"):
		m.atur_volume_musik(db, lama)

func _lewati() -> void:
	_dilewati = true
	Gelembung.tutup_semua()
	if _nara:
		_nara.hentikan_bicara()
func _kunci_pemain(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.play("idle")
	if _nara:
		_nara.tunda_petunjuk = 9999.0 if kunci else 20.0

func _tempatkan_pemain(kaki_baru: Vector2) -> void:
	_pemain.global_position += kaki_baru - _kaki()
	_pemain.velocity = Vector2.ZERO
	var kam_p := _pemain.get_node_or_null("Camera2D") as Camera2D
	if kam_p:
		kam_p.reset_smoothing()

func _layar_warna(c: Color) -> CanvasLayer:
	var lapis := CanvasLayer.new()
	lapis.layer = 50
	var r := ColorRect.new()
	r.color = c
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	return lapis

func _buat_kamera(pusat: Vector2, zoom: float) -> void:
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	_kamera = Camera2D.new()
	_kamera.limit_left = kam_p.limit_left
	_kamera.limit_right = kam_p.limit_right
	_kamera.limit_top = kam_p.limit_top
	_kamera.limit_bottom = kam_p.limit_bottom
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

func _kembali_kamera() -> void:
	if is_instance_valid(_sin):
		_sin.boleh_lewati = false
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	if _dilewati:
		await _sin.pudar(false, 0.2)
		kam_p.make_current()
		kam_p.reset_smoothing()
		_kamera.queue_free()
		_sin.bilah(false)
		_sin.pudar(true, 0.4)
	else:
		await _gerak_kamera(kam_p.get_screen_center_position(), kam_p.zoom.x, 1.4)
		kam_p.make_current()
		kam_p.reset_smoothing()
		_kamera.queue_free()
		_sin.bilah(false)
	_dilewati = false
	_kunci_pemain(false)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(false)
	var s = _sin
	(Engine.get_main_loop() as SceneTree).create_timer(1.0).timeout.connect(func() -> void: if is_instance_valid(s): s.queue_free())

func _tunggu(detik: float) -> void:
	var t := 0.0
	while t < detik and not (is_instance_valid(_sin) and _dilewati):
		await (Engine.get_main_loop() as SceneTree).process_frame
		if not (Engine.get_main_loop() as SceneTree).paused:     # menu jeda: waktu adegan ikut berhenti
			t += get_process_delta_time()

func _tunggu_nyata(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false).timeout
