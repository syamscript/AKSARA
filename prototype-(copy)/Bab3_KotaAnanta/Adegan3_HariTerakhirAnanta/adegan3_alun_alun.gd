# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 3 - ADEGAN 3: HARI TERAKHIR ANANTA  (gameplay lalu sinematik, Alun-alun Arsip, x 6990 - 7940)
# Naskah: storyline Bab 3 Adegan 3. Urutan:
#   1. Masuk alun-alun (tujuan "Temukan Arsip Distrik" selesai). Dekat monumen: Alya (pola lantai) / Nara (aktifkan simpul).
#   2. Pemain mengaktifkan tiga terminal kecil dengan Resonansi (E): kiri, atas reruntuhan, kanan.
#   3. Kristal menyala -> proyeksi kota: ramai & hangat (Echo Petugas / Echo Ilmuwan).
#   4. Proyeksi berganti: meredup, alarm, bangunan berubah bentuk, akar menembus logam, warga diselimuti cahaya
#      tidak stabil (Echo Petugas / Echo Ilmuwan / Echo Lain) -> kilatan putih -> "PELEBURAN" berulang -> padam.
#   5. Alya / Aksa / Nara tentang Peleburan.
#   6. Pantulan anak kecil di kristal; Aksa menoleh, tidak ada siapa pun. Nara: "Gangguan visual..." lalu
#      mematikan pemindaian. Tujuan: "Capai Distrik Industri dan cari jalur menuju Menara Distribusi".
# Batas lore (naskah): AKSARA tidak disebut di adegan ini; identitas anak di kristal TIDAK dijelaskan.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const TEX_TERMINAL_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/terminal_aktif.png")
const TEX_KRISTAL := preload("res://Bab3_KotaAnanta/Adegan3_HariTerakhirAnanta/Gambar/kristal.png")
const NADA := [
	preload("res://SFX/Resonansi/resonance_note_1.wav"),
	preload("res://SFX/Resonansi/resonance_note_3.wav"),
	preload("res://SFX/Resonansi/resonance_note_5.wav"),
]
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_GONG := preload("res://SFX/Resonansi/gong_ageng.wav")
const BUNYI_ALARM := preload("res://SFX/UI/error_01.wav")
const GLITCH := [preload("res://SFX/UI/glitch_01.wav"), preload("res://SFX/UI/glitch_02.wav")]
const BUNYI_PECAH := preload("res://SFX/Environment/glass_break_01.wav")
const BUNYI_PINDAI := preload("res://SFX/Interaction/scanner_sweep.wav")
const BUNYI_TUTUP := preload("res://SFX/Interaction/nara_comm_close.wav")
const FRAME_ANAK := [
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_4.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_5.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_6.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/echo_anak_7.png"),
]

@export var tujuan_sebelum := "Temukan Arsip Distrik"
@export var tujuan_puzzle := "Aktifkan tiga simpul di Alun-alun Arsip"     # BUKAN dari naskah (penghubung)
@export var tujuan_akhir := "Capai Distrik Industri dan cari jalur menuju Menara Distribusi"
@export var putar_sinematik := true

@onready var terminal := [$Terminal1, $Terminal2, $Terminal3]
@onready var monumen: Node2D = $Monumen
@onready var kristal: Sprite2D = $Monumen/Kristal
@onready var cincin = $Monumen/Cincin
@onready var refleksi: Sprite2D = $Monumen/Refleksi
@onready var cahaya_kristal: PointLight2D = $Monumen/Cahaya
@onready var proyeksi: Node2D = $Proyeksi
@onready var latar: ColorRect = $Proyeksi/Latar
@onready var cahaya_proyeksi: PointLight2D = $Proyeksi/Cahaya
@onready var gedung := [$Proyeksi/Gedung1, $Proyeksi/Gedung2, $Proyeksi/Gedung3]
@onready var menara := [$Proyeksi/Menara1, $Proyeksi/Menara2]
@onready var warga := [$Proyeksi/Warga1, $Proyeksi/Warga2, $Proyeksi/Warga3]
@onready var anak := [$Proyeksi/Anak1, $Proyeksi/Anak2]
@onready var kendaraan: Sprite2D = $Proyeksi/Kendaraan
@onready var akar := [$Proyeksi/Akar1, $Proyeksi/Akar2, $Proyeksi/Akar3]
@onready var tulisan: Node2D = $Proyeksi/Tulisan

var _tahap := 0          # 0 awal, 1 simpul aktif, 2 proyeksi, 3 selesai
var _jumlah_aktif := 0
var _jalur: Array[Line2D] = []
var _suara: AudioStreamPlayer
var _alarm: AudioStreamPlayer
var _t := 0.0
var _mode_proyeksi := 0  # 0 mati, 1 hangat, 2 peleburan
var _sorot: Line2D       # sinar pindai Nara ke kristal
var _nara
var _pemain: CharacterBody2D
var _kamera: Camera2D
var _sin

func _ready() -> void:
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	_alarm = AudioStreamPlayer.new()
	_alarm.stream = BUNYI_ALARM
	_alarm.volume_db = -12.0
	add_child(_alarm)
	_buat_jalur()
	for i in 3:
		terminal[i].atur_aktif(false)
		terminal[i].dipakai.connect(_aktifkan.bind(i))
		# suar: cahaya kecil di atas tiap terminal supaya ketiga simpul terlihat dari jauh
		var suar := PointLight2D.new()
		suar.name = "Suar"
		suar.texture = preload("res://Umum/Cahaya/cahaya_radial.tres")
		suar.texture_scale = 1.2
		suar.color = Color(0.45, 0.95, 1.0)
		suar.energy = 0.0
		suar.position = Vector2(0, -40)
		terminal[i].add_child(suar)
	proyeksi.visible = false
	refleksi.visible = false
	tulisan.visible = false
	for a in akar:
		a.scale.y = 0.0
	_siapkan_anak()
	_sorot = Line2D.new()
	_sorot.width = 2.0
	_sorot.default_color = Color(0.5, 1.0, 0.95, 0.0)
	_sorot.z_index = 7
	add_child(_sorot)
	$PemicuMasuk.body_entered.connect(_masuk)
	$PemicuMonumen.body_entered.connect(_dekat_monumen)

func _pemain_ok(b: Node) -> bool:
	return b is CharacterBody2D and b.name == "Player"

# ------------------------------------------------------------------ jalur lantai (BENTUK SEDERHANA: Line2D)
func _buat_jalur() -> void:
	var pusat := monumen.global_position
	var titik := [
		[Vector2(terminal[0].global_position.x, 1053), Vector2(pusat.x - 44, 1053)],
		# jalur 2: dari simpul di atas reruntuhan, turun di sisi kanan reruntuhan, lalu lantai
		[terminal[1].global_position + Vector2(0, 2), Vector2(7518, terminal[1].global_position.y + 2), Vector2(7518, 1049), Vector2(pusat.x - 44, 1049)],
		[Vector2(terminal[2].global_position.x, 1053), Vector2(pusat.x + 44, 1053)],
	]
	for t in titik:
		var l := Line2D.new()
		l.width = 2.0
		l.default_color = Color(0.54, 0.42, 0.2, 0.55)
		l.z_index = -1
		l.texture_mode = Line2D.LINE_TEXTURE_NONE
		for p in t:
			l.add_point(p - global_position)
		add_child(l)
		_jalur.append(l)

func _process(delta: float) -> void:
	_t += delta
	# jalur & suar yang belum aktif berdenyut pelan setelah Nara menjelaskan
	for i in 3:
		if _tahap >= 1 and not cincin.simpul_aktif[i]:
			_jalur[i].default_color.a = 0.45 + 0.25 * absf(sin(_t * 2.0 + i))
			(terminal[i].get_node("Suar") as PointLight2D).energy = 0.4 + 0.4 * absf(sin(_t * 2.0 + i))
	# proyeksi
	if _mode_proyeksi == 1:
		for j in menara.size():
			menara[j].modulate = Color(0.7, 1.0, 1.0, 0.65 + 0.35 * absf(sin(_t * 2.4)))   # berdenyut teratur
		kendaraan.position.x = fposmod(_t * 70.0, 420.0) - 210.0
	elif _mode_proyeksi == 2:
		for j in menara.size():
			menara[j].modulate = Color(1.0, 0.6, 0.6, randf_range(0.2, 0.9))               # tidak teratur
		for w in warga:                                                                      # cahaya tidak stabil
			w.modulate = Color(1.6, 1.6, 1.8, 1.0) if randf() < 0.25 else Color(0.6, 1.0, 1.0, randf_range(0.5, 1.0))
			w.position.x += randf_range(-0.6, 0.6)
	# sinar pindai Nara
	if _sorot.default_color.a > 0.0 and _nara:
		_sorot.clear_points()
		_sorot.add_point(_nara.global_position - global_position)
		_sorot.add_point(kristal.global_position + Vector2(randf_range(-10, 10), randf_range(-30, 30)) - global_position)

# ------------------------------------------------------------------ 1. MASUK ALUN-ALUN
func _masuk(b: Node) -> void:
	if not _pemain_ok(b):
		return
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == tujuan_sebelum:
		hud.selesai()

func _dekat_monumen(b: Node) -> void:
	if not _pemain_ok(b) or _tahap != 0:
		return
	_tahap = 1
	_nara = get_tree().get_first_node_in_group("nara")
	await Percakapan.putar(self, [
		"ALYA|Ini bukan monumen biasa. Lihat pola di lantainya. Tiga jalur mengarah ke kristal pusat.",
		"NARA|Kemungkinan besar terminal ini menyimpan rekaman sejarah kota. Aktifkan ketiga simpul agar proyeksi dapat dipulihkan.",
	])
	for t in terminal:
		t.atur_aktif(true)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_puzzle)

# ------------------------------------------------------------------ 2. TIGA TERMINAL (RESONANSI)
func _aktifkan(i: int) -> void:
	if _nara:
		_nara.kilat_gelang(2.0)
	_suara.stream = NADA[i]
	_suara.play()
	var layar := terminal[i].get_node("Layar") as Sprite2D
	layar.texture = TEX_TERMINAL_AKTIF
	var tw := create_tween()
	tw.tween_property(layar, "modulate", Color(1.6, 1.5, 1.1), 0.15)
	tw.tween_property(layar, "modulate", Color.WHITE, 0.6)
	# jalur lantai menyala dari terminal menuju kristal
	cincin.simpul_aktif[i] = true
	var suar := terminal[i].get_node("Suar") as PointLight2D
	suar.color = Color(1.0, 0.85, 0.45)
	suar.energy = 0.5
	var l := _jalur[i]
	l.default_color = Color(1.0, 0.85, 0.45, 1.0)
	l.width = 3.0
	create_tween().tween_property(l, "width", 2.0, 0.8)
	_jumlah_aktif += 1
	create_tween().tween_property(cincin, "nyala", _jumlah_aktif / 3.0 * 0.6, 0.6)
	create_tween().tween_property(cahaya_kristal, "energy", 0.2 + _jumlah_aktif * 0.15, 0.6)
	if _jumlah_aktif == 3:
		await (Engine.get_main_loop() as SceneTree).create_timer(0.8).timeout
		_proyeksi()

# ------------------------------------------------------------------ 3-6. PROYEKSI SEJARAH (SINEMATIK)
func _proyeksi() -> void:
	_tahap = 2
	_pemain = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	# [Puzzle selesai. Kristal menyala.]
	_suara.stream = BUNYI_SELESAI
	_suara.play()
	kristal.texture = TEX_KRISTAL
	var tw := create_tween().set_parallel()
	tw.tween_property(kristal, "modulate", Color(1.8, 1.8, 2.0), 0.25)
	tw.tween_property(cincin, "nyala", 1.0, 0.8)
	tw.tween_property(cahaya_kristal, "energy", 1.3, 0.8)
	tw.chain().tween_property(kristal, "modulate", Color.WHITE, 0.6)
	if not putar_sinematik or _pemain == null:
		_akhir_tanpa_sinematik()
		return
	_kunci_pemain(true)
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	if hud:
		hud.sembunyikan(true)
	# potong singkat: Aksa & Alya berdiri di depan monumen
	await _sin.pudar(false, 0.4)
	_tempatkan_pemain(Vector2(monumen.global_position.x - 96, 1056))
	var alya = get_tree().get_first_node_in_group("alya")
	if alya and alya.has_method("_susul"):
		alya._susul()
	_buat_kamera(Vector2(monumen.global_position.x - 20, 918), 1.15)
	await _sin.pudar(true, 0.5)
	# Nara memindai kristal
	if _nara:
		_nara.pindah_ke(monumen.global_position + Vector2(-70, -150))
	_suara.stream = BUNYI_PINDAI
	_suara.play()
	create_tween().tween_property(_sorot, "default_color:a", 0.35, 0.6)
	await _tunggu(0.8)

	# --- proyeksi hangat
	_mode_proyeksi = 1
	latar.color = Color(1.0, 0.62, 0.3, 0.16)
	cahaya_proyeksi.color = Color(1.0, 0.76, 0.48)
	cahaya_proyeksi.energy = 0.0
	proyeksi.modulate.a = 0.0
	proyeksi.visible = true
	for a in anak:
		a.play("lari")
	var tw_a := create_tween().set_parallel()
	tw_a.tween_property(proyeksi, "modulate:a", 1.0, 0.9)
	tw_a.tween_property(cahaya_proyeksi, "energy", 0.9, 1.2)
	_suara.stream = BUNYI_GONG
	_suara.volume_db = -10.0
	_suara.play()
	_anak_bermain()
	await _tunggu(1.2)
	var sumber := {"ECHO PETUGAS": warga[0], "ECHO ILMUWAN": warga[1], "ECHO LAIN": warga[2]}
	await Percakapan.putar(self, [
		"ECHO PETUGAS|Tahun ke-842 kalender Ananta. Jaringan pengatur kehidupan berhasil diperluas ke seluruh distrik. Distribusi energi, pengelolaan air, dan pemulihan ekosistem berjalan stabil.",
		"ECHO ILMUWAN|Integrasi jaringan telah meningkatkan kemampuan kota untuk memulihkan kerusakan biologis. Kita tidak lagi sekadar membangun lingkungan. Kita sedang membangun hubungan antara kehidupan dan sistem.",
	], sumber)
	_suara.volume_db = -6.0

	# --- proyeksi berganti: Peleburan
	await _glitch(4)
	_mode_proyeksi = 2
	for a in anak:
		a.visible = false
	kendaraan.visible = false
	var tw_b := create_tween().set_parallel()
	tw_b.tween_property(latar, "color", Color(0.55, 0.08, 0.1, 0.22), 0.8)
	tw_b.tween_property(cahaya_proyeksi, "color", Color(1.0, 0.25, 0.22), 0.8)
	tw_b.tween_property(cahaya_proyeksi, "energy", 0.6, 0.8)
	_alarm_nyala()
	# bangunan berubah bentuk, akar tumbuh menembus logam
	for j in gedung.size():
		var g: Sprite2D = gedung[j]
		var tg := create_tween().set_loops(4)
		tg.tween_property(g, "skew", randf_range(-0.25, 0.25), 0.5).set_trans(Tween.TRANS_SINE)
		tg.tween_property(g, "scale:x", g.scale.x * randf_range(0.8, 1.2), 0.5)
		create_tween().tween_property(akar[j], "scale:y", akar[j].get_meta("skala_akhir", 1.0), 3.0).set_delay(0.3 * j)
	await Percakapan.putar(self, [
		"ECHO PETUGAS|Peringatan. Terjadi ketidaksesuaian pada simpul pusat. Seluruh unit diminta menghentikan sinkronisasi.",
		"ECHO ILMUWAN|Hentikan aliran utama! Jaringan mulai menggabungkan pola biologis dan mekanis di luar batas kendali!",
		"ECHO LAIN|Kita tidak bisa memutusnya sekarang. Seluruh sistem kehidupan kota sudah terhubung!",
	], sumber)

	# [Rekaman pecah menjadi kilatan putih. "PELEBURAN" berulang. Lalu seluruh hologram padam.]
	await _kilat_putih()
	_mode_proyeksi = 0
	for w in warga:
		w.visible = false
	for g in gedung:
		g.visible = false
	for m in menara:
		m.visible = false
	for a in akar:
		a.visible = false
	tulisan.visible = true
	latar.color = Color(0.9, 0.95, 1.0, 0.12)
	for k in 6:
		for lb in tulisan.get_children():
			(lb as CanvasItem).visible = randf() < 0.75 or k == 5
		_suara.stream = GLITCH[k % 2]
		_suara.play()
		await _tunggu(0.35)
	_alarm_mati()
	await _glitch(3)
	var tw_c := create_tween().set_parallel()
	tw_c.tween_property(proyeksi, "modulate:a", 0.0, 0.25)
	tw_c.tween_property(cahaya_proyeksi, "energy", 0.0, 0.25)
	tw_c.tween_property(cahaya_kristal, "energy", 0.45, 0.6)
	await tw_c.finished
	proyeksi.visible = false
	await _tunggu(0.6)

	# --- percakapan setelah proyeksi
	await Percakapan.putar(self, [
		"ALYA|Peleburan...",
		"AKSA|Itu nama bencana yang menghancurkan kota ini?",
		"NARA|Istilah tersebut tercatat dalam beberapa arsip. Peleburan adalah peristiwa ketika batas antara jaringan energi, organisme biologis, dan struktur buatan menjadi tidak stabil.",
		"ALYA|Jadi mutan-mutan itu...",
		"NARA|Sebagian besar kemungkinan merupakan akibat dari ketidakstabilan tersebut. Namun, aku belum memiliki data yang cukup untuk menjelaskan seluruh prosesnya.",
		"AKSA|Mereka mencoba menyatukan semuanya demi membuat kehidupan lebih baik, lalu kehilangan kendali.",
		"ALYA|Atau mereka terlalu yakin bahwa semuanya bisa dikendalikan.",
	])

	# [Aksa menatap proyeksi yang padam. Di permukaan kristal, sesaat muncul pantulan seorang anak kecil...]
	await _gerak_kamera(kristal.global_position + Vector2(-40, 10), 1.9, 1.6)
	refleksi.modulate = Color(0.92, 0.96, 1.0, 0.0)
	refleksi.visible = true
	await create_tween().tween_property(refleksi, "modulate:a", 0.6, 0.7).finished
	await _tunggu(1.1)
	# [Saat Aksa menoleh, tidak ada siapa pun.]
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa:
		aksa.flip_h = true
	refleksi.visible = false
	await _tunggu(0.7)
	if aksa:
		aksa.flip_h = false
	await _tunggu(0.4)
	await _gerak_kamera(Vector2(monumen.global_position.x - 40, 930), 1.3, 0.9)
	await Percakapan.putar(self, [
		"AKSA|Apa tadi kau melihat seseorang?",
		"ALYA|Tidak. Kenapa?",
		"NARA|Gangguan visual dari proyeksi yang rusak. Jangan terlalu lama berada di dekat kristal.",
	])
	# [Nara mematikan pemindaian sebelum Aksa sempat bertanya lebih jauh.]
	_sorot.default_color.a = 0.0
	_sorot.clear_points()
	_suara.stream = BUNYI_TUTUP
	_suara.play()
	if _nara:
		_nara.pindah_ke(null)
	await _tunggu(0.6)
	await _selesai_sinematik()

func _akhir_tanpa_sinematik() -> void:
	_tahap = 3
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_akhir)

func _selesai_sinematik() -> void:
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", kam_p.get_screen_center_position(), 1.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_kamera, "zoom", kam_p.zoom, 1.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
	kam_p.make_current()
	kam_p.reset_smoothing()
	_kamera.queue_free()
	_sin.bilah(false)
	_kunci_pemain(false)
	_tahap = 3
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(false)
		await _tunggu(0.6)
		hud.atur(tujuan_akhir)
	await _tunggu(1.0)
	_sin.queue_free()

# ------------------------------------------------------------------ pembantu
func _siapkan_anak() -> void:
	var sf := SpriteFrames.new()
	sf.add_animation("lari")
	sf.set_animation_speed("lari", 12.0)
	for f in FRAME_ANAK:
		sf.add_frame("lari", f)
	for a in anak:
		a.sprite_frames = sf
		a.animation = "lari"

func _anak_bermain() -> void:
	# dua anak berlarian bolak-balik di jalan proyeksi
	for j in anak.size():
		var a: AnimatedSprite2D = anak[j]
		var tw := create_tween().set_loops()
		var x0 := a.position.x
		tw.tween_callback(func() -> void: a.flip_h = false)
		tw.tween_property(a, "position:x", x0 + 70.0, 1.3 + j * 0.3)
		tw.tween_callback(func() -> void: a.flip_h = true)
		tw.tween_property(a, "position:x", x0, 1.3 + j * 0.3)

func _glitch(n: int) -> void:
	for k in n:
		_suara.stream = GLITCH[k % 2]
		_suara.play()
		proyeksi.visible = k % 2 == 1
		proyeksi.position.x += randf_range(-3, 3)
		await _tunggu(0.06)
	proyeksi.visible = true

func _alarm_nyala() -> void:
	_alarm.set_meta("aktif", true)
	while _alarm.get_meta("aktif", false):
		_alarm.play()
		await _tunggu(0.9)

func _alarm_mati() -> void:
	_alarm.set_meta("aktif", false)

func _kilat_putih() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 50
	var r := ColorRect.new()
	r.color = Color(1, 1, 1, 0)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	_suara.stream = BUNYI_PECAH
	_suara.play()
	await create_tween().tween_property(r, "color:a", 1.0, 0.12).finished
	await _tunggu(0.25)
	await create_tween().tween_property(r, "color:a", 0.0, 0.7).finished
	lapis.queue_free()

func _kunci_pemain(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.flip_h = false
		aksa.play("idle")
	if _nara:
		_nara.tunda_petunjuk = 9999.0 if kunci else 20.0

func _tempatkan_pemain(kaki_baru: Vector2) -> void:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var kaki := _pemain.global_position
	if shape and shape.shape is CapsuleShape2D:
		kaki = shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	_pemain.global_position += kaki_baru - kaki
	var kam_p := _pemain.get_node_or_null("Camera2D") as Camera2D
	if kam_p:
		kam_p.reset_smoothing()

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
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik).timeout
