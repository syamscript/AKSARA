# PROLOG - ADEGAN 2: PULANG  (sinematik, Dermaga Saranjana, sebelas hari sesudah ekspedisi - tahun 3170)
# Naskah: Prolog Adegan 2 (judul naskah menulis tahun "3168"/"31670"; dipakai 3170 - keputusan tim, lihat SPEK_PROLOG.md).
#   Teks "SARANJANA — SEBELAS HARI KEMUDIAN" -> kota vertikal di atas lautan awan, fajar -> lift dermaga naik, Aron keluar
#   dengan bayi -> narasi log Sagara -> dialog SAGARA / ARON (persis naskah) -> nama "Aksa"
#   -> montase tanpa dialog (5 panel) -> teks "SARANJANA — TAHUN 3187".
# Tokoh = siluet sementara. Panel montase = BENTUK SEDERHANA + sprite Aksa (diperkecil untuk usia muda). SLOT TIM: ilustrasi montase.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const LAGU := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab0_prolog_saranjana.ogg")
const BUNYI_LIFT := preload("res://SFX/Environment/blast_door.wav")
const AKSA_KANAN := preload("res://right.png")
const KAPSUL := preload("res://Bab3_KotaAnanta/GedungHunian/kapsul_aktif.png")
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")

@onready var akar: Node2D = get_parent()
@onready var dermaga: Node2D = get_node("../Dermaga")
@onready var kam: Camera2D = get_node("../Kamera")

func _tunggu(d: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(d).timeout

func _teks_layar(teks: String, lama := 2.4) -> void:
	await get_node("../Adegan1")._teks_layar(teks, lama)

func mainkan() -> void:
	var sin = akar.sin
	var gelap := akar.get_node("Gelap") as CanvasModulate
	gelap.color = Color(1.0, 0.95, 0.92)
	await _teks_layar("SARANJANA — SEBELAS HARI KEMUDIAN")
	kam.position = Vector2(3460, 560)
	akar.putar_musik(LAGU, -14.0, 3.0)
	await sin.pudar(true, 1.6)
	await _tunggu(1.2)
	# lift dermaga naik dan terbuka; Aron keluar tertatih dengan bayi tertidur di dadanya
	var lift := dermaga.get_node("Lift") as Node2D
	var aron = dermaga.get_node("AronPulang")
	var p := AudioStreamPlayer.new()
	p.stream = BUNYI_LIFT
	p.volume_db = -8.0
	add_child(p)
	p.play()
	var tw := create_tween().set_parallel()
	tw.tween_property(lift, "position:y", 640.0, 2.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(aron, "position:y", 640.0, 2.4).set_trans(Tween.TRANS_SINE)
	await tw.finished
	aron.z_index = 1
	await aron.jalan_ke(3420.0, 45.0)
	var sagara = dermaga.get_node("Sagara")
	sagara.hadap(-1.0)
	for n in ["Penjaga1", "Penjaga2", "Medis"]:
		dermaga.get_node(n).hadap(-1.0)
	var sumber := {"SAGARA": sagara, "ARON": aron, "LOG": dermaga.get_node("TitikLog")}
	await Percakapan.putar(self, ["LOG|Catatan riset. Dari tiga puluh orang yang diberangkatkan, satu yang kembali."], sumber)
	await Percakapan.putar(self, [
		"SAGARA|Hanya kau, Aron?",
		"ARON|Hanya aku.",                                     # (serak)
		"SAGARA|Ratri? Wulan? Yang lain?",
		"ARON|Mereka tidak naik, Dokter.",
	], sumber)
	await _tunggu(1.2)                                         # Sagara memejamkan mata sejenak
	await Percakapan.putar(self, [
		"SAGARA|Dia hidup.",
		"ARON|Lima orang mati demi dia hidup.",
		"SAGARA|Aku tahu. Aku yang memerintahkannya. Itu akan kubawa seumur hidupku.",
		"ARON|Itu tidak membawa mereka kembali.",
		"SAGARA|Tidak. Tapi bayi ini mungkin membawa kita semua pulang.",   # (pelan)
	], sumber)
	# petugas medis maju hendak mengambil bayi; Aron mundur selangkah
	var medis = dermaga.get_node("Medis")
	medis.jalan_ke(3470.0, 60.0)
	await _tunggu(0.6)
	await aron.jalan_ke(3395.0, 40.0)
	aron.hadap(1.0)
	await Percakapan.putar(self, [
		"ARON|Dia bukan spesimen.",
		"SAGARA|Dia bayi yang dikenali oleh sistem yang membantai timmu. Aku tidak akan menyuruhmu menyerahkannya, Aron. Aku hanya minta kau tetap dekat.",
		"ARON|...Dia akan ditempatkan di mana?",
		"SAGARA|Sektor 07, fasilitas riset. Hangat, aman, terawasi. Catatan butuh sebutan. \"Subjek 07\" saja terlalu dingin.",
	], sumber)
	await _tunggu(0.8)                                         # Aron menunduk; bayi menggenggam jarinya
	await Percakapan.putar(self, [
		"ARON|Plat di kapsulnya. Hanya empat huruf yang masih terbaca. A, K, S, A.",
		"SAGARA|Aksa.",
		"ARON|Aksa. Dengar? Namamu Aksa. Bukan nomor.",          # (pada bayi, pelan)
		"SAGARA|Kode-nama: Aksa. Subjek 07.",                    # (mengetik di tablet)
		"ARON|Dia tetap Aksa, apa pun yang kau tulis di tabletmu.",
	], sumber)
	await _tunggu(0.8)
	await sin.pudar(false, 1.2)
	# montase tanpa dialog, diiringi motif senandung (lagu prolog)
	gelap.color = Color(0.55, 0.58, 0.66)
	var panel := _buat_montase()
	for i in panel.size():
		kam.position = panel[i]
		await sin.pudar(true, 0.8)
		await _tunggu(2.4)
		await sin.pudar(false, 0.8)
	await _teks_layar("SARANJANA — TAHUN 3187", 2.2)
	akar.hentikan_musik(1.0)

# ------------------------------------------------------------------ montase (5 panel, x 4400.. tiap 600 px)
func _buat_montase() -> Array:
	var m := get_node("../Montase") as Node2D
	var pusat: Array = []
	for i in 5:
		var x0 := 4400.0 + i * 600.0
		pusat.append(Vector2(x0 + 240.0, 520.0))
		_kotak(m, Rect2(x0, 400, 480, 240), Color(0.2, 0.22, 0.26))         # dinding sektor riset
		_kotak(m, Rect2(x0, 640, 480, 60), Color(0.08, 0.08, 0.1))          # lantai
		var kaca := _kotak(m, Rect2(x0 + 230, 430, 12, 210), Color(0.5, 0.8, 0.95, 0.35))
		kaca.z_index = 2
		_lampu(m, Vector2(x0 + 140, 480), Color(0.8, 0.9, 1.0), 0.8, 2.5)
	# 1. bayi di balik kaca sektor riset
	var x := 4400.0
	_kotak(m, Rect2(x + 110, 610, 60, 30), Color(0.6, 0.65, 0.7))
	var b := preload("res://Bab0_Prolog/Umum_Prolog/bayi.gd").new()
	b.position = Vector2(x + 140, 608)
	m.add_child(b)
	_siluet(m, Vector2(x + 330, 640), 1, Color(0.16, 0.15, 0.17))
	# 2. balita menempelkan telapak ke kaca; Aron di seberang menempelkan telapaknya
	x = 5000.0
	_aksa(m, Vector2(x + 222, 640), 0.5)
	_siluet(m, Vector2(x + 262, 640), 1, Color(0.16, 0.15, 0.17), -1.0)
	_lampu(m, Vector2(x + 236, 610), Color(1.0, 0.85, 0.6), 0.6, 0.5)
	# 3. bocah membaca buku bersama Sagara
	x = 5600.0
	_aksa(m, Vector2(x + 140, 640), 0.68)
	_siluet(m, Vector2(x + 180, 640), 3, Color(0.34, 0.33, 0.37), -1.0)
	var buku := Polygon2D.new()
	buku.polygon = PackedVector2Array([Vector2(x + 148, 612), Vector2(x + 166, 608), Vector2(x + 166, 618), Vector2(x + 148, 621)])
	buku.color = Color(0.85, 0.75, 0.55)
	buku.z_index = 6
	m.add_child(buku)
	# 4. remaja menjalani uji artefak yang tak satu pun merespons
	x = 6200.0
	_aksa(m, Vector2(x + 120, 640), 0.85)
	_kotak(m, Rect2(x + 140, 610, 50, 30), Color(0.3, 0.3, 0.34))
	for k in 3:
		var a := Polygon2D.new()
		a.polygon = PackedVector2Array([Vector2(0, 0), Vector2(5, -10), Vector2(10, 0)])
		a.position = Vector2(x + 146 + k * 14, 610)
		a.color = Color(0.45, 0.45, 0.5)
		m.add_child(a)
	_kotak(m, Rect2(x + 300, 470, 40, 24), Color(0.9, 0.2, 0.15, 0.8))     # layar: TIDAK ADA RESPONS
	# 5. Aksa terlelap di kapsul observasi; Aron berdiri di luar kaca tanpa suara
	x = 6800.0
	var k5 := Sprite2D.new()
	k5.texture = KAPSUL
	k5.position = Vector2(x + 140, 579)
	k5.scale = Vector2(1.0, 1.0)
	m.add_child(k5)
	var tidur := _aksa(m, Vector2(x + 140, 640), 0.9)
	tidur.modulate = Color(0.75, 0.85, 0.95)
	_siluet(m, Vector2(x + 300, 640), 1, Color(0.16, 0.15, 0.17), -1.0)
	return pusat

func _kotak(wadah: Node, r: Rect2, w: Color) -> ColorRect:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.color = w
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = -5
	wadah.add_child(c)
	return c

func _lampu(wadah: Node, pos: Vector2, w: Color, e: float, s: float) -> void:
	var l := PointLight2D.new()
	l.texture = TEX_CAHAYA
	l.position = pos
	l.color = w
	l.energy = e
	l.texture_scale = s
	wadah.add_child(l)

func _siluet(wadah: Node, kaki: Vector2, nomor: int, w: Color, arah := 1.0) -> void:
	var s := preload("res://Bab0_Prolog/Umum_Prolog/siluet_tokoh.gd").new()
	s.nomor = nomor
	s.warna = w
	s.arah = arah
	s.position = kaki
	s.z_index = 4
	wadah.add_child(s)

## Aksa (sprite tim) diperkecil untuk usia muda - SEMENTARA sampai ada sprite Aksa kecil.
func _aksa(wadah: Node, kaki: Vector2, sk: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = AKSA_KANAN
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, 64, 64)
	s.scale = Vector2(sk, sk)
	s.position = kaki - Vector2(0, 32.0 * sk)
	s.z_index = 5
	wadah.add_child(s)
	return s
