# Menu Jeda (Esc), gaya menu utama (keputusan tim 7 Des 2026, preview C): gradasi gelap di sisi kiri, judul JEDA,
# nama bab, daftar Lanjutkan / Jurnal / Pengaturan / Kontrol / Kembali ke Menu (dengan konfirmasi).
# Dipasang sebagai autoload "MenuJeda" (Scene/pause.tscn); salinan pause.tscn di scene Bab 3 otomatis menyingkir.
# Teks menu BUKAN dari naskah.
extends CanvasLayer

const SFX_OPEN := preload("res://SFX/UI/pause_open.wav")
const SFX_CLOSE := preload("res://SFX/UI/pause_close.wav")
const SFX_HOVER := preload("res://SFX/UI/hover_01.wav")
const SFX_CONFIRM := preload("res://SFX/UI/confirm_01.wav")
const FONT_JUDUL := preload("res://Umum/Font/pixelify_judul.tres")
const FONT_MENU := preload("res://Umum/Font/Silkscreen-Regular.ttf")
const SCENE_MENU := "res://Scene/opening.tscn"
const LayarPengaturan = preload("res://Umum/Pengaturan/layar_pengaturan.gd")

const WARNA_JUDUL := Color(0.87, 0.96, 1.0)
const WARNA_REDUP := Color(0.31, 0.6, 0.66)
const WARNA_FOKUS := Color(0.31, 0.94, 0.96)

const KONTROL := [
	["A / D", "Bergerak"],
	["Spasi / W", "Lompat (lagi di udara: ganda)"],
	["A/D dua kali, tahan Shift", "Lari"],
	["Ketuk Shift", "Menghindar"],
	["E", "Interaksi"],
	["R", "Petunjuk"],
	["Q", "Pemindai Nara"],
	["J", "Jurnal arsip"],
	["K / Klik kiri", "Gelombang Resonansi (Bab 2)"],
	["Esc", "Jeda"],
]

var sfx: AudioStreamPlayer
var _akar: Control
var _bab: Label
var _daftar: VBoxContainer
var _kontrol: PanelContainer
var _grid_kontrol: GridContainer
var _label_fight_mode: Label
var _konfirmasi: VBoxContainer
var _tombol: Array[Button] = []
var _tombol_konfirmasi: Array[Button] = []
var _bisu_hover := false

func _ready() -> void:
	# hanya satu menu jeda: autoload menang, salinan di scene menyingkir
	for n in get_tree().get_nodes_in_group("menu_jeda"):
		if n != self and is_instance_valid(n):
			queue_free()
			return
	add_to_group("menu_jeda")
	layer = 75
	process_mode = Node.PROCESS_MODE_ALWAYS
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -6.0
	add_child(sfx)
	_bangun_ui()
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	var jeda := event.is_action_pressed("pause")
	var batal := event.is_action_pressed("ui_cancel")
	if not jeda and not batal:
		return
	if visible:
		get_viewport().set_input_as_handled()
		if _kontrol.visible:
			_tampilkan_daftar(3)
		elif _konfirmasi.visible:
			_tampilkan_daftar(4)
		else:
			tutup()
	elif jeda and _boleh_dibuka():
		get_viewport().set_input_as_handled()
		buka()

func _boleh_dibuka() -> bool:
	var tree := get_tree()
	if tree.paused:                     # jurnal / UI lain sedang menjeda
		return false
	var sc := tree.current_scene
	if sc == null:
		return false
	var jalur := sc.scene_file_path
	return not (jalur.ends_with("opening.tscn") or jalur.ends_with("menu.tscn"))

func buka() -> void:
	_bab.text = _nama_bab()
	_isi_daftar_kontrol()
	_tampilkan_daftar(0)
	show()
	get_tree().paused = true
	_bunyi(SFX_OPEN)

func tutup() -> void:
	hide()
	get_tree().paused = false
	_bunyi(SFX_CLOSE)

func _nama_bab() -> String:
	var sc := get_tree().current_scene
	var j := sc.scene_file_path if sc else ""
	if j.contains("Bab0_Prolog"):
		return "Prolog · Saranjana"
	if j.contains("Bab1_"):
		return "Bab 1 · Gerbang Khatulistiwa"
	if j.contains("Bab2_"):
		return "Bab 2 · Rimba Niskala"
	if j.contains("Bab3_") or j.contains("city_ruins"):
		return "Bab 3 · Kota Ananta"
	return ""

# ------------------------------------------------------------------ aksi
func _pilih(i: int) -> void:
	_bunyi(SFX_CONFIRM)
	match i:
		0:
			tutup()
		1:
			_buka_jurnal()
		2:
			_buka_pengaturan()
		3:
			_daftar.visible = false
			_kontrol.visible = true
			_konfirmasi.visible = false
		4:
			_daftar.visible = false
			_konfirmasi.visible = true
			_tombol_konfirmasi[1].grab_focus()

func _buka_pengaturan() -> void:
	_akar.visible = false
	var l = LayarPengaturan.buka(self)
	await l.ditutup
	_akar.visible = true
	_tampilkan_daftar(2)

func _buka_jurnal() -> void:
	var jurnal: Node = null
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var sk = n.get_script()
		if sk and (sk as Script).resource_path.ends_with("jurnal_hud.gd"):
			jurnal = n
			break
	if jurnal == null:
		return
	hide()                               # jurnal menjeda game sendiri; ditutup = kembali bermain
	get_tree().paused = false
	jurnal._buka()

func _ke_menu() -> void:
	_bunyi(SFX_CONFIRM)
	hide()
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(SCENE_MENU)

func _tampilkan_daftar(fokus: int) -> void:
	_daftar.visible = true
	_kontrol.visible = false
	_konfirmasi.visible = false
	_bisu_hover = true
	_tombol[fokus].grab_focus()
	_bisu_hover = false

# ------------------------------------------------------------------ tampilan
func _bangun_ui() -> void:
	_akar = Control.new()
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.mouse_filter = Control.MOUSE_FILTER_STOP     # game di belakang tidak bisa diklik
	add_child(_akar)
	var gradasi := TextureRect.new()
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(0.01, 0.03, 0.05, 0.95))
	gr.set_color(1, Color(0.01, 0.03, 0.05, 0.0))
	gt.gradient = gr
	gt.fill_to = Vector2(1, 0)
	gt.width = 64
	gt.height = 64
	gradasi.texture = gt
	gradasi.stretch_mode = TextureRect.STRETCH_SCALE
	gradasi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gradasi.set_anchors_preset(Control.PRESET_FULL_RECT)
	gradasi.anchor_right = 0.62
	gradasi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(gradasi)

	var kolom := VBoxContainer.new()
	kolom.position = Vector2(40, 84)
	kolom.add_theme_constant_override("separation", 6)
	_akar.add_child(kolom)
	kolom.add_child(_label("JEDA", 30, WARNA_JUDUL, FONT_JUDUL))
	_bab = _label("", 8, WARNA_REDUP, FONT_MENU)
	kolom.add_child(_bab)
	var jarak := Control.new()
	jarak.custom_minimum_size = Vector2(0, 8)
	kolom.add_child(jarak)

	_daftar = VBoxContainer.new()
	_daftar.add_theme_constant_override("separation", 4)
	kolom.add_child(_daftar)
	var nama := ["LANJUTKAN", "JURNAL", "PENGATURAN", "KONTROL", "KEMBALI KE MENU"]
	for i in nama.size():
		var b := _tombol_menu(nama[i])
		b.pressed.connect(_pilih.bind(i))
		_daftar.add_child(b)
		_tombol.append(b)

	# konfirmasi kembali ke menu
	_konfirmasi = VBoxContainer.new()
	_konfirmasi.add_theme_constant_override("separation", 4)
	_konfirmasi.visible = false
	kolom.add_child(_konfirmasi)
	_konfirmasi.add_child(_label("KEMBALI KE MENU?", 12, WARNA_JUDUL, FONT_MENU))
	_konfirmasi.add_child(_label("Kemajuan bab ini belum tersimpan.", 8, WARNA_REDUP, FONT_MENU))
	var ya := _tombol_menu("YA")
	ya.pressed.connect(_ke_menu)
	var batal := _tombol_menu("BATAL")
	batal.pressed.connect(func() -> void:
		_bunyi(SFX_CONFIRM)
		_tampilkan_daftar(4))
	_konfirmasi.add_child(ya)
	_konfirmasi.add_child(batal)
	_tombol_konfirmasi = [ya, batal]

	# daftar kontrol (kanan)
	_kontrol = PanelContainer.new()
	var g := StyleBoxFlat.new()
	g.bg_color = Color(0.01, 0.03, 0.05, 0.9)
	g.border_color = Color(WARNA_REDUP, 0.7)
	g.set_border_width_all(1)
	g.set_corner_radius_all(3)
	g.content_margin_left = 12
	g.content_margin_right = 12
	g.content_margin_top = 8
	g.content_margin_bottom = 8
	_kontrol.add_theme_stylebox_override("panel", g)
	_kontrol.position = Vector2(232, 70)
	_kontrol.visible = false
	_akar.add_child(_kontrol)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 3)
	_kontrol.add_child(isi)
	isi.add_child(_label("KONTROL", 12, WARNA_JUDUL, FONT_MENU))
	_grid_kontrol = GridContainer.new()
	_grid_kontrol.columns = 2
	_grid_kontrol.add_theme_constant_override("h_separation", 12)
	_grid_kontrol.add_theme_constant_override("v_separation", 3)
	isi.add_child(_grid_kontrol)
	_label_fight_mode = _label("", 8, WARNA_REDUP, FONT_MENU)
	isi.add_child(_label_fight_mode)
	_isi_daftar_kontrol()

func _isi_daftar_kontrol() -> void:
	if _grid_kontrol == null:
		return
	for c in _grid_kontrol.get_children():
		_grid_kontrol.remove_child(c)
		c.queue_free()
	for k in PengaturanInput.daftar_kontrol():
		_grid_kontrol.add_child(_label(k[0], 8, WARNA_FOKUS, FONT_MENU))
		_grid_kontrol.add_child(_label(k[1], 8, Color(0.85, 0.92, 0.95), FONT_MENU))
	if _label_fight_mode != null:
		if PengaturanInput.apakah_controller():
			_label_fight_mode.text = "Fight Mode: tekan panah kiri/kanan sesuai urutan.   %s Kembali" % PengaturanInput.teks("batal")
		else:
			_label_fight_mode.text = "Fight Mode: ketik kata yang muncul.   %s Kembali" % PengaturanInput.teks("batal")

func _tombol_menu(teks: String) -> Button:
	var b := Button.new()
	b.text = "  " + teks
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", FONT_MENU)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", WARNA_REDUP)
	b.add_theme_color_override("font_hover_color", WARNA_FOKUS)
	b.add_theme_color_override("font_focus_color", WARNA_FOKUS)
	b.add_theme_color_override("font_pressed_color", WARNA_FOKUS)
	b.add_theme_color_override("font_hover_pressed_color", WARNA_FOKUS)
	var kosong := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, kosong)
	b.focus_entered.connect(func() -> void:
		b.text = "> " + teks
		if not _bisu_hover:
			_bunyi(SFX_HOVER, -14.0))
	b.focus_exited.connect(func() -> void: b.text = "  " + teks)
	b.mouse_entered.connect(func() -> void: b.grab_focus())
	return b

func _label(t: String, ukuran: int, warna: Color, f: Font) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _bunyi(s: AudioStream, db := -6.0) -> void:
	sfx.stream = s
	sfx.volume_db = db
	sfx.play()
