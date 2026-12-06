# Gelembung teks di dunia game, dua gaya:
#   "mengambang" : latar transparan tanpa ekor - untuk suara tanpa wujud (NARA, catatan arsip)
#   "bubble"     : bingkai bubblechat.png + ekor yayaya.png milik tim - untuk tokoh yang terlihat (Alya, Echo warga)
# Teks muncul huruf demi huruf dengan bunyi "blip" (SFX/UI/dialog_blip_*.wav).
# Bila pembicara di luar layar, gelembung ditahan di tepi layar agar tetap terbaca, dan PANAH kecil di sisi gelembung
# menunjuk ke arah pembicara (supaya jelas siapa yang bicara walau tokohnya tidak terlihat).
# PERCAKAPAN (Aksa terkunci): gelembung TIDAK hilang sendiri - pemain menekan [Spasi] / [Enter] / klik untuk lanjut
# (tekan saat teks masih diketik = tampilkan penuh). Tahan [E] = lewati seluruh percakapan. Saat Aksa bebas bergerak (puzzle/jelajah) gelembung tetap
# hilang otomatis setelah `durasi`, supaya [E] tetap dipakai untuk interaksi. Engine.meta "dialog_otomatis" = selalu otomatis (uji).
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const LEBAR_TEKS := 130.0
const KECEPATAN_KETIK := 38.0          # huruf per detik
const BLIP := [preload("res://SFX/UI/dialog_blip_01.wav"), preload("res://SFX/UI/dialog_blip_02.wav")]
const TEX_BUBBLE := preload("res://bubblechat.png")
const TEX_EKOR := preload("res://yayaya.png")

static var aktif: Array = []
static var lewati_diminta := false      # tahan [E] = lewati seluruh percakapan (dibaca percakapan.gd)

static func minta_lewati() -> void:
	lewati_diminta = true
	tutup_semua()

var panel: PanelContainer
var ekor: Sprite2D
var titik := Vector2.ZERO               # titik yang ditunjuk (kepala pembicara), diperbarui oleh pemanggil
var _umur := 0.0
var _mengetik := true
var _selesai_tutup := false
var _label_teks: Label
var _tw: Tween
var _jumlah := 0
var _durasi := 3.0
var _menunggu := false
var _tahan := 0.0
var _petunjuk: Label
var _panah: Polygon2D

static func tampil(induk: Node, posisi: Vector2, nama: String, teks: String, durasi := 3.0,
		warna_nama := Color(0.95, 0.78, 0.42), gaya := "mengambang", ikon: Texture2D = null) -> Node2D:
	var g = load("res://Umum/Dialog/gelembung.gd").new()
	g.z_index = 60
	g.z_as_relative = false
	induk.add_child(g)
	g.titik = posisi
	g.global_position = posisi
	g._bangun(nama, teks, durasi, warna_nama, gaya, ikon)
	return g

static func tutup_semua() -> void:
	for g in aktif.duplicate():
		if is_instance_valid(g):
			g.tutup_cepat()

func _exit_tree() -> void:
	aktif.erase(self)

func _bangun(nama: String, teks: String, durasi: float, warna_nama: Color, gaya: String, ikon: Texture2D) -> void:
	panel = PanelContainer.new()
	if gaya == "bubble":
		var sb := StyleBoxTexture.new()
		sb.texture = TEX_BUBBLE
		sb.region_rect = Rect2(7, 13, 145, 38)
		sb.texture_margin_left = 4; sb.texture_margin_right = 4
		sb.texture_margin_top = 4; sb.texture_margin_bottom = 4
		sb.content_margin_left = 6; sb.content_margin_right = 6
		sb.content_margin_top = 3; sb.content_margin_bottom = 4
		panel.add_theme_stylebox_override("panel", sb)
		ekor = Sprite2D.new()
		var at := AtlasTexture.new()
		at.atlas = TEX_EKOR
		at.region = Rect2(89, 33, 15, 9)
		ekor.texture = at
		add_child(ekor)
	else:
		var sf := StyleBoxFlat.new()
		sf.bg_color = Color(0.02, 0.05, 0.07, 0.62)
		sf.set_corner_radius_all(4)
		sf.border_color = Color(warna_nama.r, warna_nama.g, warna_nama.b, 0.55)
		sf.border_width_left = 2                     # garis warna di kiri = penanda pembicara
		sf.content_margin_left = 5; sf.content_margin_right = 5
		sf.content_margin_top = 2; sf.content_margin_bottom = 3
		panel.add_theme_stylebox_override("panel", sf)

	var kotak := VBoxContainer.new()
	kotak.add_theme_constant_override("separation", 0)
	var baris_nama := HBoxContainer.new()
	baris_nama.add_theme_constant_override("separation", 3)
	if ikon:
		var r := TextureRect.new()
		r.texture = ikon
		r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		r.custom_minimum_size = Vector2(ikon.get_width(), ikon.get_height())
		baris_nama.add_child(r)
	var label_nama := Label.new()
	label_nama.text = nama
	label_nama.add_theme_font_size_override("font_size", 6)
	label_nama.add_theme_color_override("font_color", warna_nama)
	baris_nama.add_child(label_nama)
	_petunjuk = Label.new()
	_petunjuk.text = "[Spasi] lanjut · tahan [E] = lewati"
	_petunjuk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_petunjuk.add_theme_font_size_override("font_size", 6)
	_petunjuk.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	_petunjuk.visible = false
	baris_nama.add_child(_petunjuk)
	var label_teks := Label.new()
	label_teks.text = teks
	label_teks.add_theme_font_size_override("font_size", 6)
	label_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_teks.custom_minimum_size = Vector2(LEBAR_TEKS, 0)
	label_teks.visible_characters = 0
	kotak.add_child(baris_nama)
	kotak.add_child(label_teks)
	panel.add_child(kotak)
	add_child(panel)
	_panah = Polygon2D.new()
	_panah.polygon = PackedVector2Array([Vector2(4, 0), Vector2(-3, -4), Vector2(-3, 4)])
	_panah.color = Color(warna_nama.r, warna_nama.g, warna_nama.b, 0.95)
	_panah.visible = false
	add_child(_panah)

	var suara := AudioStreamPlayer.new()
	suara.volume_db = -14.0
	add_child(suara)

	# efek ketik + blip (bunyi tiap 2 huruf, nada sedikit acak; Nara lebih tinggi dan "digital")
	aktif.append(self)
	_label_teks = label_teks
	_durasi = durasi
	var nada := 1.35 if gaya == "mengambang" else 1.0
	_jumlah = teks.length()
	var terakhir := [0]
	modulate.a = 0.0
	_tw = create_tween()
	_tw.tween_property(self, "modulate:a", 1.0, 0.12)
	var ketik := func(v: float) -> void:
		var n := int(v)
		if n == terakhir[0]:
			return
		terakhir[0] = n
		label_teks.visible_characters = n
		if n % 2 == 0 and n < _jumlah and teks[n - 1] != " ":
			suara.stream = BLIP[randi() % 2]
			suara.pitch_scale = nada * randf_range(0.92, 1.08)
			suara.play()
	_tw.tween_method(ketik, 0.0, float(_jumlah), maxf(_jumlah / KECEPATAN_KETIK, 0.01))
	_tw.tween_callback(_selesai_ketik)

func _selesai_ketik() -> void:
	_mengetik = false
	_mulai_tunggu()

## Percakapan (Aksa terkunci) menunggu tombol; selain itu hilang otomatis.
## Pengecualian (tetap otomatis): Engine.meta "dialog_otomatis" (uji), atau node aktif di grup "dialog_otomatis"
## (Fight Mode Bab 1, puzzle yang mengunci Aksa) - node itu dianggap aktif bila properti `aktif` true atau tidak ada.
static func _harus_tunggu() -> bool:
	if Engine.has_meta("dialog_otomatis") or not Aksi.terkunci():
		return false
	var tree := Engine.get_main_loop() as SceneTree
	for n in tree.get_nodes_in_group("dialog_otomatis"):
		if n.get("aktif") == null or n.get("aktif"):
			return false
	return true

func _mulai_tunggu() -> void:
	if _tw and _tw.is_valid():
		_tw.kill()
	if _harus_tunggu():
		_menunggu = true
		if is_instance_valid(_petunjuk):
			_petunjuk.visible = true
		return
	_menunggu = false
	if is_instance_valid(_petunjuk):
		_petunjuk.visible = false
	_tw = create_tween()
	_tw.tween_interval(_durasi)
	_tw.tween_property(self, "modulate:a", 0.0, 0.25)
	_tw.tween_callback(queue_free)

func percepat() -> void:
	if _selesai_tutup:
		return
	if _mengetik:
		if _tw and _tw.is_valid():
			_tw.kill()
		modulate.a = 1.0
		if is_instance_valid(_label_teks):
			_label_teks.visible_characters = _jumlah
		_mengetik = false
		_mulai_tunggu()
	else:
		_selesai_tutup = true
		if _tw and _tw.is_valid():
			_tw.kill()
		_tw = create_tween()
		_tw.tween_property(self, "modulate:a", 0.0, 0.1)
		_tw.tween_callback(queue_free)

func tutup_cepat() -> void:
	_selesai_tutup = true
	if _tw and _tw.is_valid():
		_tw.kill()
	queue_free()

func _unhandled_input(e: InputEvent) -> void:
	if _umur < 0.22 or _selesai_tutup:
		return
	var klik: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var tombol_lanjut := false
	if Aksi.terkunci(self):
		# lanjut = [Spasi] / [Enter] / klik; [E] hanya untuk tahan = lewati
		if e is InputEventKey and e.pressed and not e.echo and (
				e.physical_keycode == KEY_SPACE or e.physical_keycode == KEY_ENTER or e.physical_keycode == KEY_KP_ENTER):
			tombol_lanjut = true
	if klik or tombol_lanjut:
		percepat()
		get_viewport().set_input_as_handled()

func _process(d: float) -> void:
	_umur += d
	if _menunggu and not _selesai_tutup:
		if not _harus_tunggu():
			_mulai_tunggu()          # kendali kembali ke pemain -> hilang otomatis
		elif is_instance_valid(_petunjuk):
			_petunjuk.modulate.a = 0.5 + 0.5 * sin(_umur * 6.0)
	# tahan [E] = lewati seluruh percakapan (sama seperti skip sinematik), selama percakapan mengunci pemain
	if _umur > 0.25 and not _selesai_tutup and _harus_tunggu():
		if InputMap.has_action("interaksi") and Input.is_action_pressed("interaksi"):
			_tahan += d
			if is_instance_valid(_petunjuk):
				_petunjuk.visible = true
				_petunjuk.text = "Melewati" + ".".repeat(int(_tahan * 6.0) % 4)
			if _tahan >= 0.8:
				_tahan = 0.0
				minta_lewati()
		elif _tahan > 0.0:
			_tahan = 0.0
			if is_instance_valid(_petunjuk):
				_petunjuk.visible = _menunggu
				_petunjuk.text = "[Spasi] lanjut · tahan [E] = lewati"
	if panel == null:
		return
	var sz := panel.get_combined_minimum_size()
	panel.size = sz
	var angkat := 10.0 if ekor else 2.0
	var pos := titik + Vector2(-sz.x / 2.0, -sz.y - angkat)
	# tahan di dalam layar (pembicara boleh di luar layar, gelembungnya tidak)
	var cam := get_viewport().get_camera_2d()
	var di_luar := false
	if cam:
		var ukuran := get_viewport_rect().size / cam.zoom
		var tengah := cam.get_screen_center_position()
		di_luar = not Rect2(tengah - ukuran / 2.0, ukuran).grow(-6.0).has_point(titik)
		var kiri_atas := tengah - ukuran / 2.0 + Vector2(4, 14)
		var kanan_bawah := tengah + ukuran / 2.0 - Vector2(4, 4) - sz
		pos = pos.clamp(kiri_atas, kanan_bawah)
	global_position = pos
	panel.position = Vector2.ZERO
	if ekor:
		var lokal := titik - global_position
		ekor.visible = lokal.y > sz.y and lokal.x > 4 and lokal.x < sz.x - 4
		ekor.position = Vector2(clampf(lokal.x, 8, sz.x - 8), sz.y + 3)
	# panah arah pembicara di luar layar
	_panah.visible = di_luar
	if di_luar:
		var arah := (titik - (global_position + sz / 2.0)).normalized()
		if absf(arah.x) * sz.y >= absf(arah.y) * sz.x:
			_panah.position = Vector2(sz.x + 5.0 if arah.x > 0.0 else -5.0, sz.y / 2.0)
		else:
			_panah.position = Vector2(sz.x / 2.0, sz.y + 5.0 if arah.y > 0.0 else -5.0)
		_panah.rotation = arah.angle()
		_panah.modulate.a = 0.6 + 0.4 * sin(_umur * 8.0)
		if ekor:
			ekor.visible = false
