# Panel kalah "AKSA TUMBANG" (teks BUKAN dari naskah): pilih Coba Lagi / Kembali ke Menu.
# Dipakai Fight Mode Bab 1 dan arena perfect reflect Bab 2. Panel selalu di CanvasLayer sendiri
# supaya tetap layar-penuh walau induknya Node2D dunia.
extends RefCounted

const FONT_JUDUL := preload("res://Umum/Font/pixelify_judul.tres")

## Tampilkan panel; hasil (await) "coba" atau "menu". `sembunyikan` (boleh null) disembunyikan selama panel.
static func tampilkan(induk: Node, sembunyikan: Control = null) -> String:
	if Engine.has_meta("dialog_otomatis"):
		await induk.get_tree().create_timer(0.5).timeout       # uji otomatis: langsung coba lagi
		return "coba"
	if is_instance_valid(sembunyikan):
		sembunyikan.visible = false
	var lapis := CanvasLayer.new()
	lapis.layer = 48
	induk.add_child(lapis)
	var redup := ColorRect.new()                         # latar layar penuh: gelap kemerahan di belakang panel
	redup.color = Color(0.05, 0.01, 0.02, 0.72)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	redup.mouse_filter = Control.MOUSE_FILTER_STOP
	lapis.add_child(redup)
	redup.modulate.a = 0.0
	redup.create_tween().tween_property(redup, "modulate:a", 1.0, 0.4)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	lapis.add_child(tengah)
	var latar := PanelContainer.new()
	var gaya := _gaya(Color(0.03, 0.05, 0.08, 0.94))
	gaya.border_color = Color(0.95, 0.4, 0.35, 0.9)
	gaya.set_border_width_all(1)
	gaya.content_margin_left = 16
	gaya.content_margin_right = 16
	gaya.content_margin_top = 10
	gaya.content_margin_bottom = 10
	latar.add_theme_stylebox_override("panel", gaya)
	var wadah := VBoxContainer.new()
	wadah.alignment = BoxContainer.ALIGNMENT_CENTER
	wadah.add_theme_constant_override("separation", 8)
	var judul := _label("AKSA TUMBANG", 14, Color(0.98, 0.55, 0.5))
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_override("font", FONT_JUDUL)
	judul.add_theme_font_size_override("font_size", 22)
	wadah.add_child(judul)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 12)
	var hasil := [""]
	var btn_coba := _tombol("Coba Lagi", Color(0.45, 1.0, 0.8, 0.9))
	var btn_menu := _tombol("Kembali ke Menu", Color(0.55, 0.92, 0.86, 0.85))
	btn_coba.pressed.connect(func() -> void: hasil[0] = "coba")
	btn_menu.pressed.connect(func() -> void: hasil[0] = "menu")
	baris.add_child(btn_coba)
	baris.add_child(btn_menu)
	wadah.add_child(baris)
	latar.add_child(wadah)
	tengah.add_child(latar)
	tengah.modulate.a = 0.0
	tengah.create_tween().tween_property(tengah, "modulate:a", 1.0, 0.4)
	# Fokus di panel, bukan tombol: Spasi/Enter (kebiasaan memajukan dialog / lompat) dulu langsung
	# memicu "Coba Lagi" sehingga panel hilang sebelum pemain sempat memilih. Panah = pindah fokus.
	latar.focus_mode = Control.FOCUS_ALL
	latar.focus_neighbor_left = latar.get_path_to(btn_coba)
	latar.focus_neighbor_top = latar.get_path_to(btn_coba)
	latar.focus_neighbor_right = latar.get_path_to(btn_menu)
	latar.focus_neighbor_bottom = latar.get_path_to(btn_menu)
	latar.grab_focus()
	while hasil[0] == "":
		await induk.get_tree().process_frame
	lapis.queue_free()
	if is_instance_valid(sembunyikan):
		sembunyikan.visible = true
	return hasil[0]

static func _tombol(teks: String, warna_tepi: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", FONT_JUDUL)
	b.add_theme_font_size_override("font_size", 12)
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
	b.add_theme_stylebox_override("pressed", sorot)
	return b

static func _label(t: String, ukuran: int, warna: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func _gaya(warna: Color) -> StyleBoxFlat:
	var g := StyleBoxFlat.new()
	g.bg_color = warna
	g.set_corner_radius_all(3)
	g.content_margin_left = 7
	g.content_margin_right = 7
	g.content_margin_top = 4
	g.content_margin_bottom = 4
	return g
