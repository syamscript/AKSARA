# Prompt tombol & spanduk di layar, SATU GAYA untuk seluruh Bab 1:
#   - prompt: kotak gelap di tepi bawah layar; tombol ditulis "[Nama]" -> jadi chip biru-kehijauan, sisanya teks krem.
#     Baris baru dengan "\n". Teks tanpa tombol yang panjang otomatis dibungkus.
#   - spanduk: tulisan besar di tengah (mis. "SWORD SABER DIPEROLEH").
# Pakai: var p = PetunjukLayar.tampil(self, "[Klik Kiri] / [K] Nyalakan Sword Saber")  ->  p.tutup()
#        await PetunjukLayar.spanduk(self, "SWORD SABER DIPEROLEH", 2.2)
extends CanvasLayer

const LAPIS := 45                         # di atas bilah sinematik (40), di bawah menu
const WARNA_TEKS := Color(0.96, 0.91, 0.68)
const WARNA_TOMBOL := Color(0.45, 0.92, 0.88)
const LEBAR_MAKS := 430.0

var _akar: Control

static func tampil(induk: Node, teks: String, kedip := true) -> CanvasLayer:
	var p = load("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd").new()
	p.layer = LAPIS
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.add_to_group("petunjuk_layar")
	induk.get_tree().current_scene.add_child(p)
	p._bangun_prompt(teks, kedip)
	return p

static func spanduk(induk: Node, teks: String, lama := 2.2) -> void:
	var p = load("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd").new()
	p.layer = LAPIS
	induk.get_tree().current_scene.add_child(p)
	p._bangun_spanduk(teks)
	await (Engine.get_main_loop() as SceneTree).create_timer(lama).timeout
	if is_instance_valid(p):
		p.tutup()

func _bangun_prompt(teks: String, kedip: bool) -> void:
	_akar = Control.new()
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_akar)
	var kotak := PanelContainer.new()
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.02, 0.03, 0.05, 0.78)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 7
	gaya.content_margin_right = 7
	gaya.content_margin_top = 3
	gaya.content_margin_bottom = 3
	kotak.add_theme_stylebox_override("panel", gaya)
	kotak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# tepi bawah, rata tengah, tumbuh ke atas
	kotak.anchor_left = 0.5
	kotak.anchor_right = 0.5
	kotak.anchor_top = 1.0
	kotak.anchor_bottom = 1.0
	kotak.offset_bottom = -8.0
	kotak.grow_horizontal = Control.GROW_DIRECTION_BOTH
	kotak.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_akar.add_child(kotak)
	var baris_semua := VBoxContainer.new()
	baris_semua.add_theme_constant_override("separation", 2)
	kotak.add_child(baris_semua)
	for baris in teks.split("\n"):
		baris_semua.add_child(_baris(baris))
	if kedip:
		var tw := kotak.create_tween().set_loops()
		tw.tween_property(kotak, "modulate:a", 0.7, 0.6)
		tw.tween_property(kotak, "modulate:a", 1.0, 0.6)

## Satu baris: potongan "[Tombol]" jadi chip, sisanya label.
func _baris(teks: String) -> Control:
	var re := RegEx.new()
	re.compile("\\[([^\\]]+)\\]")
	var cocok := re.search_all(teks)
	if cocok.is_empty():
		var l := _label(teks)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var lebar := l.get_theme_font("font").get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		if lebar > LEBAR_MAKS:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = LEBAR_MAKS
		return l
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 4)
	var awal := 0
	for m in cocok:
		var sebelum := teks.substr(awal, m.get_start() - awal).strip_edges()
		if sebelum != "":
			h.add_child(_label(sebelum))
		h.add_child(_chip(m.get_string(1)))
		awal = m.get_end()
	var sisa := teks.substr(awal).strip_edges()
	if sisa != "":
		h.add_child(_label(sisa))
	return h

func _label(teks: String) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", WARNA_TEKS)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _chip(nama: String) -> PanelContainer:
	var c := PanelContainer.new()
	var g := StyleBoxFlat.new()
	g.bg_color = Color(0.06, 0.2, 0.21, 0.95)
	g.border_color = WARNA_TOMBOL
	g.set_border_width_all(1)
	g.set_corner_radius_all(2)
	g.content_margin_left = 3
	g.content_margin_right = 3
	g.content_margin_top = 0
	g.content_margin_bottom = 0
	c.add_theme_stylebox_override("panel", g)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.text = nama
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", WARNA_TOMBOL)
	c.add_child(l)
	return c

func _bangun_spanduk(teks: String) -> void:
	var latar := ColorRect.new()
	latar.color = Color(0, 0, 0, 0.55)
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(latar)
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", WARNA_TEKS)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(576, 20)
	l.position = Vector2(0, 120)
	add_child(l)
	var lebar := l.get_theme_font("font").get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 16.0
	latar.size = Vector2(lebar, 22)
	latar.position = Vector2(288 - lebar / 2.0, 118)

## Sembunyikan sementara (dipakai tutorial saat dialog/sinematik berjalan).
func sembunyi(ya: bool) -> void:
	visible = not ya

func tutup() -> void:
	queue_free()
