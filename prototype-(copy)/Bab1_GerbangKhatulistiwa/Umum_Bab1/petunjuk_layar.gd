# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Prompt tombol & spanduk di layar (mis. "[Shift] Menghindar", "SWORD SABER DIPEROLEH").
# Pakai: var p = PetunjukLayar.tampil(self, "[Klik Kiri] ...")  ->  p.tutup()
#        await PetunjukLayar.spanduk(self, "SWORD SABER DIPEROLEH", 2.2)
extends CanvasLayer

var _label: Label
var _latar: ColorRect

static func tampil(induk: Node, teks: String, kedip := true) -> CanvasLayer:
	var p = load("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd").new()
	p.layer = 35
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	induk.get_tree().current_scene.add_child(p)
	p._bangun(teks, 9, Vector2(0, 250), kedip)
	return p

static func spanduk(induk: Node, teks: String, lama := 2.2) -> void:
	var p = load("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd").new()
	p.layer = 35
	induk.get_tree().current_scene.add_child(p)
	p._bangun(teks, 14, Vector2(0, 120), false)
	await (Engine.get_main_loop() as SceneTree).create_timer(lama).timeout
	if is_instance_valid(p):
		p.tutup()

func _bangun(teks: String, ukuran: int, pos: Vector2, kedip: bool) -> void:
	_latar = ColorRect.new()
	_latar.color = Color(0, 0, 0, 0.55)
	_latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_latar)
	_label = Label.new()
	_label.text = teks
	_label.add_theme_font_size_override("font_size", ukuran)
	_label.add_theme_color_override("font_color", Color(0.95, 0.9, 0.6))
	_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(576, 20)
	_label.position = pos
	add_child(_label)
	var lebar := _label.get_theme_font("font").get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, ukuran).x + 16.0
	_latar.size = Vector2(lebar, ukuran + 8)
	_latar.position = Vector2(288 - lebar / 2.0, pos.y - 2)
	if kedip:
		var tw := create_tween().set_loops()
		tw.tween_property(_label, "modulate:a", 0.45, 0.5)
		tw.tween_property(_label, "modulate:a", 1.0, 0.5)

func tutup() -> void:
	queue_free()
