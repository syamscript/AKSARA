# PROLOG - ADEGAN 1: INTI AKSARA  (sinematik, Ruang Inti, tahun 3170)
# Naskah: Prolog Adegan 1. Dialog persis naskah; arahan dalam kurung dijadikan gerak/visual/bunyi.
#   Terowongan berakar bercahaya -> pintu raksasa berukir aksara terbuka sendiri -> Ruang Inti (pilar cahaya, tujuh kapsul)
#   -> plat "AKSA... Subjek 07", detak jantung bayi -> relay Dr. Sagara -> Bimo memutus jalur -> SISTEM: protokol penjaga
#   -> THE ARCHITECT bangkit -> tim gugur satu per satu (dipotong ke siluet/kilat) -> Aron lari lewat lorong timur
#   -> Architect berhenti di garis perimeter, telapak bayi berpendar emas -> SISTEM: ditangguhkan.
# Semua tokoh = siluet sementara (Umum_Prolog/siluet_tokoh.gd); The Architect = Umum_Prolog/architect.gd.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const MUSIK_ARCHITECT := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/boss_architect.ogg")
const BUNYI_LANGKAH := [preload("res://SFX/Player/footstep_concrete_01.wav"), preload("res://SFX/Player/footstep_concrete_03.wav")]
const BUNYI_AKSARA := preload("res://SFX/Resonansi/resonance_note_3.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_NADA := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_PINDAI := preload("res://SFX/Interaction/scanner_sweep.wav")
const BUNYI_TANGIS := preload("res://SFX/Resonansi/resonance_note_5.wav")
const BUNYI_RELAY := preload("res://SFX/UI/glitch_02.wav")
const BUNYI_POTONG := preload("res://SFX/Environment/electric_zap_01.wav")
const BUNYI_RUNTUH := preload("res://SFX/Environment/rubble_fall_01.wav")
const BUNYI_TEMBAK := preload("res://SFX/Combat/enemy_shot_01.wav")
const BUNYI_SAPU := preload("res://SFX/Combat/energy_hit_metal_01.wav")
const BUNYI_DESIS := preload("res://SFX/Interaction/door_open_01.wav")
const BUNYI_BILAH := preload("res://SFX/Combat/energy_swing_02.wav")

@onready var akar: Node2D = get_parent()
@onready var inti: Node2D = get_node("../Inti")
@onready var kam: Camera2D = get_node("../Kamera")

var tim := {}

func _sin():
	return akar.sin

func _tunggu(d: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(d).timeout

func _bunyi(s: AudioStream, db := -6.0, nada := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = nada
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _kamera_ke(pos: Vector2, lama := 1.5) -> void:
	var tw := create_tween()
	tw.tween_property(kam, "position", pos, lama).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _guncang(kuat := 5.0) -> void:
	var tw := create_tween()
	for i in 6:
		tw.tween_property(kam, "offset", Vector2(randf_range(-kuat, kuat), randf_range(-kuat, kuat)), 0.04)
	tw.tween_property(kam, "offset", Vector2.ZERO, 0.05)

func _kilat(warna := Color(1, 1, 1, 0.9), lama := 0.5) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 35
	var r := ColorRect.new()
	r.color = warna
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, lama)
	tw.tween_callback(lapis.queue_free)

## "Layar memotong ke siluet": layar hitam singkat, tokoh lenyap.
func _potong(tokoh: Node2D) -> void:
	_kilat(Color(0, 0, 0, 1.0), 0.6)
	if is_instance_valid(tokoh):
		tokoh.visible = false

func _teks_layar(teks: String, lama := 2.6) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 45
	var l := Label.new()
	l.text = teks
	l.size = Vector2(576, 324)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(0.85, 0.95, 0.9))
	l.modulate.a = 0.0
	lapis.add_child(l)
	add_child(lapis)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.8)
	tw.tween_interval(lama)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lapis.queue_free)
	await tw.finished

func _bicara(baris: Array) -> void:
	await Percakapan.putar(self, baris, tim)

func mainkan() -> void:
	for n in ["Ratri", "Dirga", "Sekar", "Aron", "Wulan", "Bimo"]:
		tim[n.to_upper()] = inti.get_node(n)
		inti.get_node(n).hadap(1.0)
	tim["SAGARA (relay)"] = inti.get_node("Relay")
	tim["SISTEM"] = inti.get_node("TitikSistem")
	_gambar_akar()
	_gambar_aksara()
	# [Layar hitam. Tetes air, napas berat, langkah di batu basah. Teks: "TAHUN 3170 DASAR NUSANTARA"]
	for i in 3:
		_bunyi(BUNYI_TANGIS, -26.0, 1.8)          # tetes air
		await _tunggu(0.7)
	for i in 4:
		_bunyi(BUNYI_LANGKAH[i % 2], -12.0, 0.9)
		await _tunggu(0.35)
	await _teks_layar("TAHUN 3170 · DASAR NUSANTARA")
	# [Senter menyapu terowongan penuh akar bercahaya. Enam orang berbaris.]
	_sin().pudar(true, 1.4)
	_senter(inti.get_node("Ratri"))
	_senter(inti.get_node("Dirga"))
	var xs := {"Ratri": 700, "Dirga": 650, "Sekar": 600, "Aron": 560, "Wulan": 520, "Bimo": 480}
	for n in xs:
		inti.get_node(n).jalan_ke(xs[n], 70.0)
	await _kamera_ke(Vector2(640, 540), 5.5)
	await _bicara([
		"RATRI|Hitung ulang. Siapa yang masih berdiri?",
		"DIRGA|Enam, Kapten. Termasuk saya.",
		"RATRI|Enam sudah cukup. Tiga puluh orang turun dari Saranjana. Kita tidak naik tanpa jawaban.",
		"SEKAR|……… Kalau kita masih bisa naik.",
		"ARON|Sekar.",
		"SEKAR|Maaf. Mulutku suka jalan duluan kalau aku takut.",
	])
	# [Wulan mengangkat pemindai. Aksara di daun pintu menyala satu per satu. Pintu terbuka.]
	inti.get_node("Wulan").jalan_ke(760, 70.0)
	await _tunggu(1.0)
	_bunyi(BUNYI_PINDAI, -10.0)
	for g in inti.get_node("PintuRaksasa/Aksara").get_children():
		(g as Line2D).default_color = Color(0.5, 1.0, 0.9)
		_bunyi(BUNYI_AKSARA, -16.0, randf_range(0.9, 1.3))
		await _tunggu(0.18)
	var daun := inti.get_node("PintuRaksasa") as Node2D
	_bunyi(BUNYI_PINTU, -6.0)
	create_tween().tween_property(daun, "position:y", 420.0, 2.0).set_trans(Tween.TRANS_SINE)
	await _tunggu(1.2)
	await _bicara([
		"WULAN|Aku belum melakukan apapun.",
		"BIMO|Biasanya itu pertanda buruk.",
		"WULAN|Atau mungkin ada yang sudah menunggu dibawah sana?.",
	])
	# [Ruang Inti: pilar cahaya, tujuh kapsul. Musik: sunyi, lalu satu nada panjang.]
	var tujuan := {"Ratri": 1240, "Dirga": 1180, "Sekar": 1270, "Aron": 1220, "Wulan": 1290, "Bimo": 1150}
	for n in tujuan:
		inti.get_node(n).jalan_ke(tujuan[n], 80.0)
	await _kamera_ke(Vector2(1300, 520), 4.5)
	_bunyi(BUNYI_NADA, -8.0, 0.7)
	await _tunggu(1.2)
	await _bicara([
		"SEKAR|Dewata... tujuh kapsul.",
		"BIMO|Enam udah mati. Retaknya tua. Ini seperti ratusan tahun, mungkin ribuan.",
		"ARON|Yang ketujuh masih menyala.",
	])
	# [Wulan menyapu debu dari plat kapsul ketujuh. Aksara menyala di bawah jarinya.]
	var plat := inti.get_node("Kapsul7/Plat") as Label
	create_tween().tween_property(plat, "modulate", Color(1.6, 1.4, 1.0), 0.6)
	await _bicara([
		"WULAN|\"A, K, S, A...\" sisanya hancur. Di bawahnya: \"Subjek 07.\"",
		"RATRI|Ada peringatan?",
		"WULAN|Satu baris. \"Penjaga... tidur.\" Susunan kalimat mereka bertingkat. Bisa dibaca \"penjaga sedang tidur\", bisa juga-",
		"RATRI|Yang paling mungkin.",
		"WULAN|...Penjaganya sedang tidur.",
		"RATRI|Bagus. Jangan kita bangunkan.",
	])
	# [Sekar menyapukan pemindai medis ke kapsul. Layar kecilnya berkedip.]
	_bunyi(BUNYI_PINDAI, -10.0, 1.3)
	await _tunggu(1.0)
	await _bicara([
		"SEKAR|Ada detak jantung.",
		"BIMO|Di dalam sana? Setelah ribuan tahun?",
		"SEKAR|Detaknya cepat, kecil. Itu bayi, Kapten. Ada bayi di dalamnya.",        # (suara bergetar)
	])
	# [Hening. Rengekan kecil. Kristal di panel kaki kapsul berpendar seirama tangis.]
	await _tunggu(0.8)
	var kristal := inti.get_node("Kapsul7/Kristal") as Sprite2D
	for i in 3:
		_bunyi(BUNYI_TANGIS, -14.0, 1.6)
		var tw := create_tween()
		tw.tween_property(kristal, "modulate", Color(1.2, 2.0, 1.9), 0.2)
		tw.tween_property(kristal, "modulate", Color(0.5, 1.0, 0.95), 0.4)
		await _tunggu(0.7)
	await _bicara(["ARON|Dia hidup..."])                                                # (berbisik)
	await _bicara(["RATRI|Bimo, buka relay. Hubungi Saranjana."])
	_bunyi(BUNYI_RELAY, -10.0, 0.8)                                                      # statis
	await _tunggu(0.6)
	await _bicara([
		"SAGARA (relay)|Kapten Ratri. Laporan.",
		"RATRI|Kami di Inti, Dokter. Ini bukan generator. Ini tempat penyimpanan. Tujuh kapsul, enam rusak, satu hidup. Di dalamnya... seorang bayi.",
	])
	_bunyi(BUNYI_RELAY, -14.0, 0.6)                                                      # hening panjang, statis
	await _tunggu(1.6)
	await _bicara([
		"SAGARA (relay)|...Ulangi.",
		"RATRI|Seorang bayi. Manusia. Hidup.",
		"SAGARA (relay)|Ada tulisan pada kapsulnya?",
		"WULAN|\"Subjek 07\", Dokter.",
		"SAGARA (relay)|Baik. Kapten, dengarkan perintahku. Lepaskan kapsul itu dari Inti dan bawa naik. Seluruhnya.",
		"RATRI|Dokter, tim kami tinggal enam orang, dan jalan naik masih",
		"SAGARA (relay)|Seluruh Saranjana bergantung pada apa pun yang kalian temukan di bawah sana. Ini perintah, bukan permintaan.",
		"RATRI|...Dipahami.",
	])
	await _tunggu(0.6)
	await _bicara([
		"ARON|Kapten, kita tidak tahu apa yang terjadi kalau kapsul itu dilepas.",
		"RATRI|Kita juga tidak tahu apa yang terjadi kalau kita meninggalkannya. Bimo, lepas jalurnya.",
		"BIMO|Siap. Tiga... dua... satu.",                                                  # (menyalakan alat potong)
	])
	# [Bimo memutus jalur energi. Percikan. Pilar & aksara di dinding menjadi merah. Tanah bergetar.]
	_bunyi(BUNYI_POTONG, -4.0)
	_kilat(Color(1.0, 0.9, 0.5, 0.6), 0.3)
	await _tunggu(0.3)
	_jadi_merah()
	_guncang(6.0)
	await _tunggu(0.8)
	await _bicara(["SISTEM|PELANGGARAN INTI TERDETEKSI. SUBJEK 07 TERPISAH DARI INTI. PROTOKOL PENJAGA: AKTIF."])
	await _bicara(["WULAN|Aku salah baca. Bukan \"penjaga sedang tidur\". Tapi \"pertahankan agar penjaga tetap tidur\". Astaga... aku salah baca."])
	# [Dinding di belakang pilar retak. THE ARCHITECT bangkit.]
	akar.putar_musik(MUSIK_ARCHITECT, -10.0, 1.0)
	_bunyi(BUNYI_RUNTUH, -2.0)
	_guncang(8.0)
	var arch := inti.get_node("Architect")
	arch.visible = true
	_kamera_ke(Vector2(1320, 480), 1.5)
	await arch.bangkit(2.6)
	await _bicara([
		"RATRI|Pintu masuk menutup sendiri! Bimo, lorong timur, buka jalurnya!",
		"BIMO|Aku butuh waktu!",
		"DIRGA|Semua ke belakangku! Kalian dengar? Pergi!",
	])
	# [Dirga menembak, mundur, menembak. Lengan raksasa menyambar. Potong ke siluet. Tembakan berhenti.]
	var dirga = inti.get_node("Dirga")
	for i in 3:
		dirga.tembak(arch.global_position + Vector2(-20, -160))
		await _tunggu(0.35)
	_bunyi(BUNYI_SAPU, -2.0)
	await arch.sapu()
	_potong(dirga)
	await _tunggu(0.8)
	await _bicara([
		"SEKAR|Dia tidak bisa napas! Pasokan Inti terputus, kapsulnya mati!",
		"RATRI|Keluarkan dia!",
	])
	# [Sekar menghantam segel kapsul. Tutupnya terbuka dengan desis. Ia mengangkat bayi.]
	var sekar = inti.get_node("Sekar")
	await sekar.jalan_ke(1300, 120.0)
	_bunyi(BUNYI_DESIS, -4.0)
	create_tween().tween_property(inti.get_node("Kapsul7/Tutup"), "position:y", -80.0, 0.6)
	var bayi = inti.get_node("Kapsul7/Bayi")
	bayi.visible = true
	await _tunggu(0.6)
	bayi.reparent(sekar)
	bayi.position = Vector2(8, -32)
	await _bicara(["SEKAR|Aku punya dia! Aron!"])
	# [Sekar menyerahkan bayi ke Aron. Bayi menangis, kristal berpendar mengikuti tangisnya.]
	var aron = inti.get_node("Aron")
	await aron.jalan_ke(1280, 120.0)
	bayi.reparent(aron)
	bayi.position = Vector2(8, -32)
	bayi.menangis = true
	_bunyi(BUNYI_TANGIS, -10.0, 1.6)
	await _bicara(["SEKAR|Lari."])
	# [Sekar berbalik menghadang. Cahaya merah. Layar memutih sesaat.]
	sekar.hadap(1.0)
	await sekar.jalan_ke(1340, 120.0)
	_kilat(Color(1, 0.3, 0.2, 0.9), 0.3)
	_kilat(Color(1, 1, 1, 1), 0.8)
	sekar.visible = false
	await _tunggu(0.8)
	await _bicara(["BIMO|Hampir terbuka! Beri aku sepuluh detik!"])
	# [Bimo menghantam panel, pintu lorong timur terbuka separuh. Bayangan raksasa menimpanya.]
	var bimo = inti.get_node("Bimo")
	bimo.jalan_ke(1690, 200.0)
	await _kamera_ke(Vector2(1520, 520), 1.2)
	_bunyi(BUNYI_PINTU, -6.0)
	create_tween().tween_property(inti.get_node("PintuTimur"), "position:y", 585.0, 1.0)
	await _tunggu(0.8)
	_bunyi(BUNYI_SAPU, -2.0)
	_potong(bimo)
	await _tunggu(0.6)
	# [Wulan merampas kristal dan mesin dari panel kapsul, berlari ke Aron.]
	var wulan = inti.get_node("Wulan")
	await wulan.jalan_ke(1300, 160.0)
	kristal.visible = false
	await wulan.jalan_ke(1250, 160.0)
	await _bicara([
		"WULAN|Aron! Bawa ini juga!",
		"ARON|Apa ini?",
		"WULAN|Entahlah. Tapi dia bersinar setiap kali bayi itu menangis. Simpul-simpul di punggungnya... itu pusat dayanya. Kalau ada yang selamat, catat itu—",
	])
	# [Lengan raksasa menyapu. Wulan terhempas. Layar memotong.]
	_bunyi(BUNYI_SAPU, -2.0)
	await arch.sapu()
	_potong(wulan)
	await _tunggu(0.6)
	await _bicara(["RATRI|ARON!"])
	# [Ratri berdiri di antara Aron dan The Architect, menghunus bilah energi.]
	var ratri = inti.get_node("Ratri")
	await ratri.jalan_ke(1330, 160.0)
	ratri.hadap(1.0)
	_bunyi(BUNYI_BILAH, -6.0)
	await _bicara([
		"RATRI|Lorong timur. Naik. Jangan menoleh.",
		"ARON|Kapten, aku tidak bisa—",
		"RATRI|Itu perintah terakhirku. Hanya kau yang membawa sesuatu yang hidup. Bawa dia pulang.",
		"ARON|...Siap, Kapten.",
	])
	# [Aron berlari ke lorong timur. Di belakang: dentang logam, kilatan energi, satu teriakan, lalu sunyi.]
	aron.hadap(1.0)
	aron.jalan_ke(2100, 180.0)
	_kamera_ke(Vector2(1900, 520), 2.6)
	await _tunggu(0.8)
	_bunyi(BUNYI_SAPU, -4.0)
	_kilat(Color(1, 0.4, 0.3, 0.6), 0.4)
	await _tunggu(0.5)
	_bunyi(BUNYI_BILAH, -6.0)
	await _tunggu(0.7)
	ratri.visible = false
	akar.hentikan_musik(1.5)
	await _tunggu(1.8)
	# [Lorong timur. Langkah berat mengejar. Aron menembus garis cahaya perimeter; The Architect berhenti tepat di garis itu.]
	arch.global_position.x = 1850.0
	arch.arah = 1.0
	arch.tubuh.flip_h = false
	await aron.jalan_ke(2460, 170.0)
	_kamera_ke(Vector2(2320, 500), 1.6)
	for i in 3:
		_bunyi(preload("res://SFX/Player/land_heavy_02.wav"), -4.0, 0.7)
		_guncang(3.0)
		await _tunggu(0.4)
	await arch.melangkah_ke(2330.0, 1.2)
	aron.hadap(-1.0)
	await _tunggu(0.6)
	# [Bayi berhenti menangis. Tangan mungilnya terulur, telapaknya berpendar emas.]
	bayi.menangis = false
	bayi.pendar_emas()
	await _tunggu(1.4)
	await _bicara(["SISTEM|SUBJEK 07 KELUAR DARI PERIMETER. PROTOKOL PENJAGA: DITANGGUHKAN. PENGAWASAN: DILANJUTKAN."])
	# [Simpul di punggung The Architect meredup. Aron menoleh sekali, lalu berlari ke dalam gelap.]
	await arch.redup(1.6)
	aron.hadap(1.0)
	aron.jalan_ke(2700, 120.0)
	await _sin().pudar(false, 2.0)
	await _tunggu(0.6)

# ------------------------------------------------------------------ visual pembantu (BENTUK SEDERHANA digambar script)
func _gambar_akar() -> void:
	var wadah := inti.get_node("Akar")
	var acak := RandomNumberGenerator.new()
	acak.seed = 3170
	for i in 26:
		var l := Line2D.new()
		var x0 := acak.randf_range(-150, 2650)
		var titik := PackedVector2Array()
		var y := 420.0 if i % 2 == 0 else 640.0
		for k in 7:
			titik.append(Vector2(x0 + k * acak.randf_range(8, 18), y + (k * 18.0 if y < 500 else -k * 14.0) + acak.randf_range(-4, 4)))
		l.points = titik
		l.width = acak.randf_range(1.5, 3.5)
		l.default_color = Color(0.25, 0.9, 0.75, 0.55)
		wadah.add_child(l)
		if i % 4 == 0:
			var c := PointLight2D.new()
			c.texture = preload("res://Umum/Cahaya/cahaya_radial.tres")
			c.color = Color(0.3, 1.0, 0.8)
			c.energy = 0.5
			c.texture_scale = 1.2
			c.position = titik[3]
			wadah.add_child(c)

func _gambar_aksara() -> void:
	var acak := RandomNumberGenerator.new()
	acak.seed = 7
	for wadah_info in [[inti.get_node("PintuRaksasa/Aksara"), Vector2(-48, -200), 5, 6, Color(0.3, 0.45, 0.45)],
			[inti.get_node("AksaraDinding"), Vector2(940, 330), 30, 5, Color(0.25, 0.55, 0.5)]]:
		var wadah: Node2D = wadah_info[0]
		var asal: Vector2 = wadah_info[1]
		for r in wadah_info[3]:
			for k in wadah_info[2]:
				var g := Line2D.new()
				var p := asal + Vector2(k * (20 if wadah_info[2] < 10 else 26), r * 34)
				g.points = PackedVector2Array([p, p + Vector2(acak.randf_range(3, 8), -6), p + Vector2(acak.randf_range(6, 12), 2), p + Vector2(acak.randf_range(10, 14), -4)])
				g.width = 1.5
				g.default_color = wadah_info[4]
				wadah.add_child(g)

func _jadi_merah() -> void:
	var merah := Color(1.0, 0.2, 0.15)
	create_tween().tween_property(inti.get_node("Pilar"), "modulate", Color(1.0, 0.25, 0.2, 0.85), 0.6)
	create_tween().tween_property(inti.get_node("CahayaPilar"), "color", merah, 0.6)
	for g in inti.get_node("AksaraDinding").get_children():
		(g as Line2D).default_color = merah
	for g in inti.get_node("PintuRaksasa/Aksara").get_children():
		(g as Line2D).default_color = merah

func _senter(t: Node2D) -> void:
	var s := Polygon2D.new()
	s.polygon = PackedVector2Array([Vector2(10, -40), Vector2(150, -80), Vector2(150, 10)])
	s.color = Color(1.0, 0.95, 0.7, 0.1)
	s.z_index = 2
	t.add_child(s)
