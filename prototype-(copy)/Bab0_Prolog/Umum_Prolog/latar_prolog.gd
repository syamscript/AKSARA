# LATAR PROLOG: dua suasana parallax untuk layar teks Adegan 1-2.
#   "inti"      = terowongan batu, akar bercahaya, kristal, ruang Inti (gelap teal).
#   "saranjana" = kota vertikal di atas lautan awan saat fajar (hangat).
# Dipakai prolog_inti.gd; berganti otomatis dari Inti ke Saranjana.
extends CanvasLayer

const LATAR_VIDEO := "res://vid_bg.prolog.ogv"
const SKYLINE := preload("res://Bab3_KotaAnanta/CityRuins/Backgrounds/bg_1_skyline.png")
const KOTA := preload("res://Bab3_KotaAnanta/CityRuins/Backgrounds/bg_2_midground.png")
const ATMOSFER := preload("res://Bab3_KotaAnanta/CityRuins/Backgrounds/bg_3_atmosphere.png")
const AWAN_A := preload("res://CraftPix/Clouds/Clouds 6/4.png")
const AWAN_B := preload("res://CraftPix/Clouds/Clouds 6/5.png")
const GERBANG := preload("res://Bab1_GerbangKhatulistiwa/Adegan5_PintuRimba/Gambar/gerbang_bingkai_nyala.png")
const KRISTAL := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Kristal/kristal_kolam.png")
const DEBU := preload("res://Bab3_KotaAnanta/CityRuins/Backgrounds/dust_particle.png")

const LEBAR := 576.0
const TINGGI := 324.0

var _inti: Control
var _saranjana: Control
var _mode := "inti"
var _t := 0.0

var _kristal: Array[TextureRect] = []
var _video: VideoStreamPlayer
var _matahari: TextureRect
var _awan_a: TextureRect
var _awan_b: TextureRect
var _skyline: TextureRect
var _kota: TextureRect
var _atmosfer: TextureRect
var _pos_awan_a := Vector2.ZERO
var _pos_awan_b := Vector2.ZERO
var _pos_skyline := Vector2.ZERO
var _pos_kota := Vector2.ZERO
var _pos_atmosfer := Vector2.ZERO


func _ready() -> void:
	layer = 10
	_bangun_inti()
	_bangun_saranjana()
	_saranjana.modulate.a = 0.0


func _process(delta: float) -> void:
	_t += delta
	# Gerak halus lapisan Saranjana (tidak wrap, jadi tidak ada sambungan terlihat).
	if _awan_a != null:
		_awan_a.position.x = _pos_awan_a.x + sin(_t * 0.06) * 10.0
	if _awan_b != null:
		_awan_b.position.x = _pos_awan_b.x + sin(_t * 0.045 + 1.7) * 14.0
	if _skyline != null:
		_skyline.position.x = _pos_skyline.x + sin(_t * 0.03) * 4.0
	if _kota != null:
		_kota.position.x = _pos_kota.x + sin(_t * 0.05) * 7.0
	if _atmosfer != null:
		_atmosfer.position.x = _pos_atmosfer.x + sin(_t * 0.035 + 0.6) * 6.0
	if _matahari != null:
		_matahari.modulate.a = 0.78 + 0.16 * sin(_t * 0.55)
	for i in _kristal.size():
		if is_instance_valid(_kristal[i]):
			_kristal[i].modulate.a = 0.55 + 0.28 * sin(_t * 1.3 + float(i) * 1.9)


## Ganti latar dari Inti ke Saranjana dengan crossfade.
func ke_saranjana(durasi := 1.2) -> void:
	if _mode == "saranjana":
		return
	_mode = "saranjana"
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_inti, "modulate:a", 0.0, durasi)
	tw.tween_property(_saranjana, "modulate:a", 1.0, durasi)
	await tw.finished
	if _video != null:
		_video.stop()


func _bangun_inti() -> void:
	_inti = Control.new()
	_inti.size = Vector2(LEBAR, TINGGI)
	_inti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_inti)

	var ada_video := _pasang_video()
	if not ada_video:
		_bangun_inti_cave()

	# vignette hanya untuk latar cadangan (bukan video)
	if not ada_video:
		_tex(_vignette(), Vector2.ZERO, Vector2(LEBAR, TINGGI), Color.WHITE, _inti)


## Video latar Adegan 1 (loop, tanpa audio).
func _pasang_video() -> bool:
	if not ResourceLoader.exists(LATAR_VIDEO):
		return false
	var stream = load(LATAR_VIDEO)
	if stream == null or not (stream is VideoStream):
		return false
	_video = VideoStreamPlayer.new()
	_video.stream = stream
	_video.expand = true
	_video.loop = true
	_video.volume_db = -80.0
	_video.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inti.add_child(_video)
	_video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_video.play()
	return true


## Latar cadangan (dipakai bila video tidak tersedia).
func _bangun_inti_cave() -> void:
	# dasar: gradasi teal gelap bersih (tanpa tekstur, supaya tidak ada kotak/seam)
	var dasar := _gradien_vertikal(
		[Color("071620"), Color("10303c"), Color("174654"), Color("0b2028")],
		[0.0, 0.45, 0.75, 1.0])
	_tex(dasar, Vector2.ZERO, Vector2(LEBAR, TINGGI), Color.WHITE, _inti)

	# cahaya pusat lembut
	var glow := _gradien_radial(
		[Color(0.35, 1.0, 0.95, 0.26), Color(0.35, 1.0, 0.95, 0.0)],
		[0.0, 1.0])
	var pusat := _tex(glow, Vector2(158, 42), Vector2(260, 260), Color.WHITE, _inti)
	_aditif(pusat)

	# pilar cahaya di tengah (ruang Inti) - gradasi horizontal supaya tepinya lembut
	var pilar := _gradien_horizontal(
		[Color(0.35, 1.0, 0.95, 0.0), Color(0.35, 1.0, 0.95, 0.22), Color(0.35, 1.0, 0.95, 0.0)],
		[0.0, 0.5, 1.0], 120.0, TINGGI)
	var cahaya := _tex(pilar, Vector2(228, 0), Vector2(120, TINGGI), Color.WHITE, _inti)
	_aditif(cahaya)

	# lengkung terowongan batu (digambar, tanpa tekstur kotak)
	var arch := Line2D.new()
	var pts := PackedVector2Array([Vector2(30, TINGGI), Vector2(30, 142)])
	for i in 17:
		var a := PI + PI * float(i) / 16.0
		pts.append(Vector2(288.0 + cos(a) * 258.0, 142.0 + sin(a) * 112.0))
	pts.append(Vector2(546, TINGGI))
	arch.points = pts
	arch.width = 10.0
	arch.default_color = Color(0.035, 0.07, 0.085, 0.95)
	_inti.add_child(arch)
	var arch_rim := Line2D.new()
	arch_rim.points = pts
	arch_rim.width = 1.5
	arch_rim.default_color = Color(0.28, 0.62, 0.58, 0.45)
	_inti.add_child(arch_rim)

	# daun pintu bergerigi dengan aksara menyala (pintu Inti)
	_tex(GERBANG, Vector2(188, 34), Vector2(200, 200), Color(0.55, 0.72, 0.72, 0.95), _inti)

	# titik aksara menyala di ambang pintu
	for i in 7:
		var titik := ColorRect.new()
		titik.position = Vector2(218.0 + float(i) * 22.0, 64.0)
		titik.size = Vector2(3, 3)
		titik.color = Color(0.4, 1.0, 0.9, 0.85)
		titik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_inti.add_child(titik)

	# akar bercahaya di langit-langit/sisi terowongan (digambar, bukan sprite kotak)
	_akar_bercahaya()

	# kristal di bawah
	var pos_kristal := [Vector2(24, 270), Vector2(132, 282), Vector2(486, 274)]
	for i in pos_kristal.size():
		var atlas := AtlasTexture.new()
		atlas.atlas = KRISTAL
		atlas.region = Rect2(64.0 * float(i + 2), 0, 64, 64)
		var k := _tex(atlas, pos_kristal[i], Vector2(100, 100), Color(0.72, 1.0, 1.0, 0.95), _inti)
		_kristal.append(k)

	# debu melayang
	_debu(_inti, Color(0.5, 1.0, 1.0, 0.45), 36)


## Akar bercahaya: garis Line2D, bukan sprite, supaya tidak muncul kotak tekstur.
func _akar_bercahaya() -> void:
	var jalur := [
		PackedVector2Array([Vector2(10, -12), Vector2(30, 40), Vector2(20, 100), Vector2(38, 160)]),
		PackedVector2Array([Vector2(120, -12), Vector2(104, 50), Vector2(120, 110), Vector2(108, 170)]),
		PackedVector2Array([Vector2(330, -10), Vector2(346, 50), Vector2(334, 110)]),
		PackedVector2Array([Vector2(470, -10), Vector2(490, 50), Vector2(476, 120), Vector2(494, 180)]),
		PackedVector2Array([Vector2(540, -12), Vector2(524, 60), Vector2(538, 130)]),
		PackedVector2Array([Vector2(60, 64), Vector2(92, 92), Vector2(84, 132)]),
		PackedVector2Array([Vector2(500, 62), Vector2(468, 94), Vector2(480, 136)]),
	]
	for pts in jalur:
		var dasar := Line2D.new()
		dasar.points = pts
		dasar.width = 3.0
		dasar.default_color = Color(0.16, 0.38, 0.36, 0.95)
		_inti.add_child(dasar)
		var glow := Line2D.new()
		glow.points = pts
		glow.width = 1.4
		glow.default_color = Color(0.38, 1.0, 0.9, 0.42)
		_aditif(glow)
		_inti.add_child(glow)


func _bangun_saranjana() -> void:
	_saranjana = Control.new()
	_saranjana.size = Vector2(LEBAR, TINGGI)
	_saranjana.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_saranjana)

	# langit fajar
	var langit := _gradien_vertikal(
		[Color("0b1430"), Color("2a3b63"), Color("a86454"), Color("eeb083"), Color("3a4a5e")],
		[0.0, 0.42, 0.63, 0.8, 1.0])
	_tex(langit, Vector2.ZERO, Vector2(LEBAR, TINGGI), Color.WHITE, _saranjana)

	# matahari fajar
	var sinar := _gradien_radial(
		[Color(1.0, 0.86, 0.62, 0.0), Color(1.0, 0.8, 0.5, 0.4), Color(1.0, 0.72, 0.42, 0.0)],
		[0.0, 0.45, 1.0])
	_matahari = _tex(sinar, Vector2(196, 54), Vector2(320, 320), Color.WHITE, _saranjana)
	_aditif(_matahari)

	# awan belakang (lebih lebar dari layar supaya tepinya tidak terpotong)
	_awan_a = _tex(AWAN_A, Vector2(-60, 50), Vector2(LEBAR + 120, TINGGI + 40), Color(1.0, 0.86, 0.8, 0.42), _saranjana)
	_pos_awan_a = _awan_a.position

	# skyline jauh
	_skyline = _tex(SKYLINE, Vector2(0, 126), Vector2(LEBAR, 187), Color(0.4, 0.48, 0.68, 0.95), _saranjana)
	_pos_skyline = _skyline.position

	# kota vertikal: dijangkarkan ke dasar layar agar tidak terlihat melayang
	_kota = _tex(KOTA, Vector2(-120, 104), Vector2(1152, 220), Color(0.8, 0.9, 1.1, 0.98), _saranjana)
	_pos_kota = _kota.position

	# awan depan menutup kaki menara (melebar melewati tepi layar)
	_awan_b = _tex(AWAN_B, Vector2(-80, 92), Vector2(LEBAR + 160, TINGGI + 80), Color(1.0, 0.82, 0.74, 0.86), _saranjana)
	_pos_awan_b = _awan_b.position

	# lapisan atmosfer bawah (tipis saja, jangan menutup lautan awan)
	_atmosfer = _tex(ATMOSFER, Vector2(-40, 230), Vector2(LEBAR + 80, 120), Color(0.16, 0.2, 0.3, 0.4), _saranjana)
	_pos_atmosfer = _atmosfer.position

	# dermaga/atap depan: mengikat kaki bangunan ke bawah layar (gaya map Bab 1)
	_bangun_dermaga()

	# serbuk cahaya hangat
	_debu(_saranjana, Color(1.0, 0.82, 0.55, 0.3), 24)

	_tex(_vignette(), Vector2.ZERO, Vector2(LEBAR, TINGGI), Color.WHITE, _saranjana)


# ---------------------------------------------------------------- pembantu

## Atap/dermaga depan: garis silhouette gelap dengan rim light tipis,
## supaya kaki menara tidak terlihat melayang dan gayanya menyatu dengan map Bab 1.
func _bangun_dermaga() -> void:
	var atas: Array[Vector2] = [
		Vector2(0, 306), Vector2(26, 306), Vector2(26, 296), Vector2(44, 296), Vector2(44, 309),
		Vector2(94, 309), Vector2(94, 289), Vector2(108, 289), Vector2(108, 303),
		Vector2(148, 303), Vector2(148, 297), Vector2(188, 297), Vector2(188, 311),
		Vector2(238, 311), Vector2(238, 299), Vector2(258, 299), Vector2(258, 313),
		Vector2(316, 313), Vector2(316, 294), Vector2(334, 294), Vector2(334, 305),
		Vector2(398, 305), Vector2(398, 299), Vector2(428, 299), Vector2(428, 314),
		Vector2(498, 314), Vector2(498, 290), Vector2(514, 290), Vector2(514, 307),
		Vector2(576, 307),
	]
	var poly := PackedVector2Array(atas)
	poly.append(Vector2(LEBAR, TINGGI))
	poly.append(Vector2(0, TINGGI))
	var atap := Polygon2D.new()
	atap.polygon = poly
	atap.color = Color(0.028, 0.045, 0.075, 0.98)
	_saranjana.add_child(atap)

	# bangunan pojok kanan: menempel ke tepi kanan & dasar layar
	var pojok_atas: Array[Vector2] = [
		Vector2(472, 300), Vector2(488, 300), Vector2(488, 282), Vector2(504, 282),
		Vector2(504, 262), Vector2(524, 262), Vector2(524, 246), Vector2(548, 246),
		Vector2(548, 232), Vector2(576, 232),
	]
	var pojok_poly := PackedVector2Array(pojok_atas)
	pojok_poly.append(Vector2(LEBAR, TINGGI))
	pojok_poly.append(Vector2(472, TINGGI))
	var pojok := Polygon2D.new()
	pojok.polygon = pojok_poly
	pojok.color = Color(0.022, 0.038, 0.065, 0.99)
	_saranjana.add_child(pojok)

	var rim_pojok := Line2D.new()
	rim_pojok.points = PackedVector2Array(pojok_atas)
	rim_pojok.width = 1.0
	rim_pojok.default_color = Color(0.38, 0.88, 0.95, 0.4)
	_saranjana.add_child(rim_pojok)

	var rim := Line2D.new()
	rim.points = PackedVector2Array(atas)
	rim.width = 1.0
	rim.default_color = Color(0.38, 0.88, 0.95, 0.38)
	_saranjana.add_child(rim)

	for a in [Vector2(94, 289), Vector2(148, 297), Vector2(316, 294), Vector2(498, 290)]:
		var antena := Line2D.new()
		antena.points = PackedVector2Array([a, a + Vector2(0, -16)])
		antena.width = 1.0
		antena.default_color = Color(0.07, 0.1, 0.16, 0.95)
		_saranjana.add_child(antena)

	# lampu/jendela kecil di atap, supaya kontrasnya menyatu dengan map Bab 1
	var lampu := [
		[Vector2(30, 313), Color(0.55, 0.95, 1.0, 0.85)],
		[Vector2(102, 301), Color(1.0, 0.82, 0.5, 0.8)],
		[Vector2(152, 309), Color(0.55, 0.95, 1.0, 0.7)],
		[Vector2(246, 317), Color(1.0, 0.82, 0.5, 0.85)],
		[Vector2(322, 305), Color(0.55, 0.95, 1.0, 0.8)],
		[Vector2(404, 310), Color(0.55, 0.95, 1.0, 0.7)],
		[Vector2(436, 319), Color(1.0, 0.82, 0.5, 0.8)],
		[Vector2(502, 300), Color(0.55, 0.95, 1.0, 0.85)],
		[Vector2(540, 313), Color(1.0, 0.82, 0.5, 0.7)],
		[Vector2(492, 290), Color(0.55, 0.95, 1.0, 0.8)],
		[Vector2(516, 270), Color(1.0, 0.82, 0.5, 0.85)],
		[Vector2(552, 250), Color(0.55, 0.95, 1.0, 0.8)],
		[Vector2(486, 314), Color(0.55, 0.95, 1.0, 0.7)],
	]
	for l in lampu:
		var w := ColorRect.new()
		w.position = l[0]
		w.size = Vector2(2, 2)
		w.color = l[1]
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_saranjana.add_child(w)


func _tex(tekstur: Texture2D, pos: Vector2, ukuran: Vector2, warna: Color, induk: Control) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tekstur
	r.position = pos
	r.size = ukuran
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate = warna
	induk.add_child(r)
	return r


func _aditif(c: CanvasItem) -> void:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	c.material = m


func _gradien_vertikal(warna: Array, offset: Array, lebar := LEBAR, tinggi := TINGGI) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offset)
	g.colors = PackedColorArray(warna)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = int(lebar)
	t.height = int(tinggi)
	t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	return t


func _gradien_horizontal(warna: Array, offset: Array, lebar := LEBAR, tinggi := TINGGI) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offset)
	g.colors = PackedColorArray(warna)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = int(lebar)
	t.height = int(tinggi)
	t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(1, 0)
	return t


func _gradien_radial(warna: Array, offset: Array) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offset)
	g.colors = PackedColorArray(warna)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


func _vignette() -> GradientTexture2D:
	return _gradien_radial(
		[Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.72)],
		[0.0, 0.5, 1.0])


func _debu(induk: Control, warna: Color, jumlah: int) -> void:
	var p := CPUParticles2D.new()
	p.texture = DEBU
	p.amount = jumlah
	p.lifetime = 9.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(LEBAR / 2.0, TINGGI / 2.0)
	p.position = Vector2(LEBAR / 2.0, TINGGI / 2.0)
	p.direction = Vector2(0, -1)
	p.spread = 24.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 8.0
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.2
	p.color = warna
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	induk.add_child(p)
