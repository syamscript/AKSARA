# BAB 2 - ADEGAN 7: INGATAN YANG TERTINGGAL  (sinematik penutup, Ruang Inti Rimba). Tahan E untuk melewati.
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 7. Skema: Dokumen/skema_a7.png. Gaya memori: Ruang Memori di dunia.
#   1. Ruang inti sunyi; bunga raksasa dari akar (Mossy Cavern) dengan benih cahaya di pusatnya (pengganti fragmen kristal,
#      keputusan tim); benih menyala -> peta 3D kota purba. NARA / ALYA / NARA / AKSA / NARA.
#   2. Aksa menyentuh kristal -> memori terakhir: ilmuwan sendirian di depan peta, wajah tertutup gangguan cahaya,
#      siluet anak kecil (rusak). SUARA MEMORI x2. Gambar berhenti pada anak; senandung singkat.
#   3. Nara membeku, berkedip, tangan terangkat (*). AKSA / NARA / AKSA / NARA / ALYA.
#   4. Aksa menatap peta; cahaya emas di lengannya berdenyut mengikuti titik pusat peta; mengepalkan tangan (*).
#      AKSA / ALYA / NARA / AKSA / NARA.
#   5. Gelang berbunyi statis; "SINKRONISASI TERDETEKSI — AKSES AWAL..." terputus; Nara mematikan tampilan. AKSA / NARA.
#      Alya melihat Nara, menyimpan pertanyaannya.
#   6. Kamera menjauh; akar bercahaya stabil; jalur kereta bawah tanah kuno menyala satu per satu.
#   7. Aksa & Alya berjalan berdampingan; musik Rimba -> motif kota purba; layar memudar -> kartu "BAB 2 SELESAI".
# Lore: tidak menyebut asal Aksa, Subjek Awal, Peleburan, identitas AKSARA, atau hubungan Nara-Aksa (hanya jeda & kedipan).
extends "res://Bab2_RimbaNiskala/Umum_Bab2/bantu_adegan.gd"

const MUSIK_KOTA := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab3_kota_ananta.ogg")
const BUNYI_KRISTAL := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_STATIS := preload("res://SFX/UI/glitch_02.wav")
const BUNYI_LAMPU := preload("res://SFX/Environment/neon_flicker_01.wav")
const BUNYI_PETA := preload("res://SFX/Interaction/scanner_ping.wav")
const NADA := [preload("res://SFX/Resonansi/resonance_note_1.wav"), preload("res://SFX/Resonansi/resonance_note_3.wav"),
	preload("res://SFX/Resonansi/resonance_note_5.wav")]
const TEKS_SISTEM := "SINKRONISASI TERDETEKSI — AKSES AWAL..."

@export_file("*.tscn") var scene_bab3 := "res://Scene/city_ruins_level.tscn"
@export_file("*.tscn") var scene_balairung := ""        # titik sambung Balairung Lima Nadi (kosong = langsung ke Bab 3)
@export_file("*.tscn") var scene_awal_bab2 := "res://Bab2_RimbaNiskala/bab2_rimba.tscn"
@export_file("*.tscn") var scene_menu := "res://Scene/opening.tscn"

var mulai := false
var selesai := false
var _dilewati := false
var _menutup := false

@onready var inti: Node2D = get_node("../Inti")
@onready var kristal: Node2D = get_node("../Inti/Kristal")
@onready var peta: Node2D = get_node("../Inti/Peta")
@onready var memori: Node2D = get_node("../RuangMemori")
@onready var teks_sistem: Label = get_node("../Inti/Kristal/TeksSistem")

func _ready() -> void:
	inti.get_node("PemicuInti").body_entered.connect(_masuk)
	peta.visible = false
	memori.visible = false
	teks_sistem.visible = false
	for l in inti.get_node("JalurKereta").get_children():
		(l as CanvasItem).modulate = Color(0.2, 0.2, 0.2)
	_siapkan_tokoh.call_deferred()

func _process(delta: float) -> void:
	super._process(delta)
	# benih cahaya di pusat bunga (pengganti fragmen kristal, keputusan tim): berdenyut pelan, makin terang saat menyala
	var benih := kristal.get_node("Gambar") as Sprite2D
	var nyala := clampf((kristal.get_node("Cahaya") as PointLight2D).energy - 0.4, 0.0, 1.0)
	benih.scale = Vector2.ONE * (1.0 + (0.05 + 0.05 * nyala) * sin(_t_bantu * 2.4))
	benih.modulate = Color.WHITE.lerp(Color(1.5, 1.6, 1.6), nyala)
	if peta.visible:
		var titik := peta.get_node("Pusat") as CanvasItem
		titik.modulate.a = 0.6 + 0.4 * sin(_t_bantu * 5.0)

func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	var a6 = get_node_or_null("../Adegan6")
	if a6 and not a6.selesai:
		return
	mulai = true
	_sinematik_mulai()
	_sin.boleh_lewati = true
	_sin.minta_lewati.connect(_lewati)
	_kamera_mulai(Rect2(_o().x + 1950, _o().y - 100, 1450, 1004))
	await _jalankan()
	await _akhiri()

func _jalankan() -> void:
	# 1 - ruang inti sunyi; kristal menyala dan membuka peta tiga dimensi
	if _alya:
		_alya.jaga_di(null)
		_alya.pergi_ke(_o().x + 2380.0, 3.0)
	_jalan_aksa(_o().x + 2420.0, 1.8)
	await _gerak_kamera(_o() + Vector2(2520, 520), 1.3, 2.0)
	if _dilewati: return
	_bunyi(BUNYI_KRISTAL, -4.0)
	create_tween().tween_property(kristal.get_node("Cahaya"), "energy", 1.4, 0.8)
	await _tunggu(0.8)
	_bunyi(BUNYI_PETA, -8.0)
	peta.visible = true
	peta.scale = Vector2(1, 0.05)
	create_tween().tween_property(peta, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_BACK)
	await _gerak_kamera(_o() + Vector2(2620, 460), 1.1, 1.2)
	if _dilewati: return
	if await _ucap_l([
		"NARA|Data koordinat ditemukan. Peta ini menunjukkan sebuah kota purba di bawah wilayah yang dahulu dikenal sebagai Jakarta.",
		"ALYA|Kota bawah tanah lain? Berapa banyak tempat seperti ini yang ada?",
		"NARA|Peta menyebut nama Ananta. Namun, nama wilayah pada lapisan modernnya terbaca sebagai Jakarta City.",
		"AKSA|Apa hubungan kota itu dengan Rimba Niskala?",
		"NARA|Jaringan akar ini bermuara ke sana. Jika kita ingin memahami asal gangguan energi, kota itu adalah tempat berikutnya.",
	]): return
	# 2 - Aksa menyentuh fragmen kristal: memori terakhir
	await _jalan_aksa(_o().x + 2476.0, 0.6)
	if _aksa:
		_condong(_aksa, 0.08, 0.3, 0.6)
	_bunyi(BUNYI_KRISTAL, -2.0)
	await _layar_putih(1.0, 0.7)
	if _dilewati: return
	_akar.suasana_ke(0.0, 0.4)
	_akar.lagu_ke(-46.0, 0.6)
	memori.visible = true
	_kamera.limit_left = int(memori.global_position.x - 60.0)
	_kamera.limit_right = int(memori.global_position.x + 1400.0)
	_kamera.global_position = memori.get_node("TitikLab").global_position
	_kamera.zoom = Vector2(1.3, 1.3)
	await _tunggu(0.3)
	await _layar_putih(0.0, 1.0)
	var suara: Node2D = memori.get_node("Suara")
	suara.set_meta("warna", Color(0.75, 0.9, 1.0))
	suara.set_meta("gaya", "mengambang")
	suara.set_meta("kepala", Vector2.ZERO)
	if await _ucap_l([
		"SUARA MEMORI|Jika suatu hari ia terbangun, jangan biarkan sistem memilih jalan hidupnya.",
		"SUARA MEMORI|Biarkan ia mengenal dunia. Biarkan ia memilih jalannya sendiri.",
	], {"SUARA MEMORI": suara}): return
	# gambar berhenti pada sosok anak; senandung singkat, lembut dan berulang
	await _gerak_kamera(memori.get_node("Anak").global_position + Vector2(0, -30), 2.2, 1.4)
	if _dilewati: return
	await _senandung()
	if _dilewati: return
	await _layar_putih(1.0, 0.6)
	memori.visible = false
	_kamera.limit_left = int(_o().x) + 1950
	_kamera.limit_right = int(_o().x) + 3400
	_kamera.global_position = _o() + Vector2(2500, 520)
	_kamera.zoom = Vector2(1.4, 1.4)
	_akar.suasana_ke(0.4, 1.0)
	# Nara membeku; proyeksinya berkedip, tangannya terangkat seolah hendak menyentuh sesuatu (*)
	if _nara:
		_nara.pindah_ke(kristal.global_position + Vector2(-34, 10))
		_nara.berkedip(2.0)
	await _layar_putih(0.0, 0.8)
	await _tunggu(1.2)
	if _dilewati: return
	if await _ucap_l([
		"AKSA|Nara?",
		"NARA|Senandung itu... aku mengenalnya.",
		"AKSA|Dari memorimu?",
		"NARA|Aku tidak tahu. Setiap kali mencoba mengingatnya, ada bagian yang menghilang.",
		"ALYA|Kita akan mencari tahu. Tapi kali ini, kita tidak perlu memaksa semua jawaban keluar sekaligus.",
	]): return
	# 3 - Aksa menatap peta; cahaya emas di lengannya berdenyut mengikuti satu titik di pusat peta
	_hadap_aksa(true)
	await _gerak_kamera(_o() + Vector2(2600, 470), 1.2, 1.0)
	var emas := PointLight2D.new()
	emas.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	emas.color = Color(1.0, 0.8, 0.35)
	emas.texture_scale = 0.5
	emas.energy = 0.0
	add_child(emas)
	emas.global_position = _kaki() + Vector2(8, -28)
	for i in 3:
		var tw := create_tween()
		tw.tween_property(emas, "energy", 1.6, 0.35)
		tw.tween_property(emas, "energy", 0.3, 0.45)
		await _tunggu(0.8)
	_jongkok_aksa(0.96, 0.2)                                        # (*) mengepalkan tangan, lalu menurunkannya
	await _tunggu(0.5)
	_jongkok_aksa(1.0, 0.3)
	if _dilewati: return
	if await _ucap_l([
		"AKSA|Dulu aku hanya ingin keluar dari tempat yang menentukan hidupku. Sekarang aku ingin tahu siapa yang membuat semua ini, dan kenapa jaringan itu mengenaliku.",
		"ALYA|Kalau begitu, kita cari jawabannya. Bersama.",
		"NARA|Rute menuju Jakarta City telah ditandai. Perjalanan akan melewati jalur transit yang sebagian besar sudah tidak aktif.",
		"AKSA|Kau masih bisa memandu kami?",
		"NARA|Selama perangkat ini menyala, aku akan berusaha.",
	]): return
	create_tween().tween_property(emas, "energy", 0.0, 0.6)
	# 4 - gelang berbunyi statis; pesan sistem kuno terputus; Nara mematikan tampilan
	_bunyi(BUNYI_STATIS, -4.0)
	if _nara:
		_nara.kilat_gelang(3.0)
	teks_sistem.text = TEKS_SISTEM
	teks_sistem.visible_ratio = 0.0
	teks_sistem.visible = true
	var tw2 := create_tween()
	tw2.tween_property(teks_sistem, "visible_ratio", 1.0, 1.4)
	await tw2.finished
	await _tunggu(0.4)
	_bunyi(BUNYI_STATIS, -8.0)
	teks_sistem.visible = false
	if _nara:
		_nara.pindah_ke(null)
	await _tunggu(0.4)
	if _dilewati: return
	if await _ucap_l([
		"AKSA|Apa itu tadi?",
		"NARA|Sisa paket data. Belum cukup utuh untuk diterjemahkan.",
	]): return
	# [Alya melihat Nara, menyadari ada sesuatu yang tidak dijelaskan, tetapi memilih menyimpan pertanyaannya]
	if _alya and _nara:
		_alya.hadap_paksa = signf(_nara.global_position.x - _alya.global_position.x)
	await _tunggu(1.6)
	if _alya:
		_alya.hadap_paksa = 1.0
	if _dilewati: return
	# 5 - kamera menjauh; akar bercahaya stabil; jalur kereta bawah tanah kuno menyala satu per satu
	for l in inti.get_node("AkarInti").get_children():
		var p := l.get_node_or_null("Pendar") as CanvasItem
		if p:
			create_tween().tween_property(p, "modulate", Color(1.6, 1.6, 1.6, 1.0), 1.5)
	_gerak_kamera(_o() + Vector2(2860, 420), 0.62, 3.0)
	await _tunggu(1.2)
	for l in inti.get_node("JalurKereta").get_children():
		if _dilewati: return
		_bunyi(BUNYI_LAMPU, -18.0)
		create_tween().tween_property(l, "modulate", Color(1.4, 1.2, 0.8), 0.25)
		await _tunggu(0.32)
	# 6 - Aksa & Alya berjalan berdampingan; Nara proyeksi kecil di gelang; musik berganti motif kota purba
	_sin.boleh_lewati = false
	_akar.ganti_lagu(MUSIK_KOTA, -16.0, 4.0)
	if _nara:
		create_tween().tween_property(_nara, "scale", Vector2(0.6, 0.6), 1.2)
	if _alya:
		_alya.hadap_paksa = 0.0
		_alya.lepas_arahan()
	_jalan_aksa(_kaki().x + 360.0, 4.0)
	await _tunggu(2.4)

func _lewati() -> void:
	_dilewati = true
	Gelembung.tutup_semua()
	if _nara:
		_nara.hentikan_bicara()

func _ucap_l(baris: Array, sumber := {}) -> bool:
	await Percakapan.putar(self, baris, sumber, func() -> bool: return _dilewati)
	if _pemain:
		_pemain.terkunci = true
	return _dilewati

func _senandung() -> void:
	# tidak ada rekaman senandung di SFX proyek: motif nada Resonansi lembut berulang (slot SFX tim)
	for ulang in 2:
		for i in [0, 1, 2, 1]:
			if _dilewati:
				return
			_bunyi(NADA[i], -14.0, 0.8)
			await _tunggu(0.45)
		await _tunggu(0.3)

# ------------------------------------------------------------------ penutup
func _akhiri() -> void:
	if _menutup:
		return
	_menutup = true
	selesai = true
	if is_instance_valid(_sin):
		_sin.boleh_lewati = false
	if _dilewati:
		_akar.ganti_lagu(MUSIK_KOTA, -16.0, 2.0)
	await _sin.pudar(false, 1.8)
	_sin.bilah(false)
	await _tunggu(0.8)
	_kartu_selesai()

func _kartu_selesai() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 70
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	var wadah := VBoxContainer.new()
	wadah.alignment = BoxContainer.ALIGNMENT_CENTER
	wadah.add_theme_constant_override("separation", 8)
	wadah.modulate.a = 0.0
	var judul := _label("BAB 2 SELESAI", 20, Color(0.95, 0.85, 0.6))              # BUKAN dari naskah
	var sub := _label("Rimba Niskala", 9, Color(0.55, 0.92, 0.86))
	var ringkasan := _label("Fragmen Arsip: %d / %d" % [Arsip.jumlah_bab("bab2"), Arsip.total_bab("bab2")], 9, Color(0.75, 0.95, 0.82))
	var jeda := Control.new()
	jeda.custom_minimum_size = Vector2(0, 6)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 12)
	var btn_lanjut := _tombol("Lanjut ke Bab 3", Color(0.45, 1.0, 0.8, 0.9))
	var btn_ulangi := _tombol("Ulangi Bab 2", Color(0.95, 0.85, 0.6, 0.85))
	var btn_menu := _tombol("Kembali ke Menu", Color(0.55, 0.92, 0.86, 0.85))
	btn_lanjut.pressed.connect(func() -> void:
		var tujuan := scene_balairung if scene_balairung != "" and ResourceLoader.exists(scene_balairung) else scene_bab3
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(tujuan))
	btn_ulangi.pressed.connect(func() -> void:
		Arsip.reset()
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_awal_bab2))
	btn_menu.pressed.connect(func() -> void:
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_menu))
	for b in [btn_lanjut, btn_ulangi, btn_menu]:
		baris.add_child(b)
	for c in [judul, sub, ringkasan, jeda, baris]:
		wadah.add_child(c)
	tengah.add_child(wadah)
	lapis.add_child(tengah)
	add_child(lapis)
	await create_tween().tween_property(wadah, "modulate:a", 1.0, 1.5).finished
	btn_lanjut.grab_focus()

func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l

func _tombol(teks: String, warna_tepi: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.96))
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.04, 0.07, 0.1, 0.9)
	gaya.border_color = warna_tepi
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 10
	gaya.content_margin_right = 10
	gaya.content_margin_top = 5
	gaya.content_margin_bottom = 5
	var sorot := gaya.duplicate() as StyleBoxFlat
	sorot.bg_color = Color(0.09, 0.16, 0.22, 0.95)
	b.add_theme_stylebox_override("normal", gaya)
	b.add_theme_stylebox_override("hover", sorot)
	b.add_theme_stylebox_override("focus", sorot)
	b.add_theme_stylebox_override("pressed", sorot)
	return b
