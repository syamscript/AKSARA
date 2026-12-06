extends CanvasLayer
## Layar Kredit menu utama: daftar bergulir otomatis (atas/bawah = gulir manual).
## [Esc] / [Enter] / tombol TUTUP = kembali ke menu. Isi: daftar_kredit.gd.
## Pakai: var k = LayarKredit.buka(self, font); await k.ditutup

signal ditutup

const DaftarKredit := preload("res://Kredit/daftar_kredit.gd")
const KECEPATAN := 14.0   # piksel per detik

var font: Font
var _teks: RichTextLabel
var _tombol: Button
var _otomatis := true
var _gulir := 0.0
var _selesai := false


static func buka(induk: Node, font_menu: Font = null) -> CanvasLayer:
	var k = load("res://Kredit/layar_kredit.gd").new()
	k.font = font_menu
	induk.add_child(k)
	return k


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var akar := Control.new()
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.modulate.a = 0.0
	add_child(akar)

	var latar := ColorRect.new()
	latar.color = Color(0.02, 0.04, 0.07, 1.0)
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.add_child(latar)

	var judul := Label.new()
	judul.text = "KREDIT"
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.position = Vector2(0, 10)
	judul.size = Vector2(576, 20)
	judul.add_theme_color_override("font_color", Color("4FF0F5"))
	judul.add_theme_font_size_override("font_size", 14)
	if font:
		judul.add_theme_font_override("font", font)
	akar.add_child(judul)

	_teks = RichTextLabel.new()
	_teks.bbcode_enabled = true
	_teks.scroll_active = true
	_teks.position = Vector2(48, 36)
	_teks.size = Vector2(480, 252)
	_teks.add_theme_font_size_override("normal_font_size", 8)
	_teks.add_theme_color_override("default_color", Color(0.86, 0.94, 0.96))
	_teks.text = DaftarKredit.bbcode()
	akar.add_child(_teks)

	_tombol = Button.new()
	_tombol.text = "TUTUP"
	_tombol.flat = true
	for gaya in ["normal", "hover", "pressed", "focus"]:
		_tombol.add_theme_stylebox_override(gaya, StyleBoxEmpty.new())
	_tombol.position = Vector2(248, 294)
	_tombol.size = Vector2(80, 20)
	_tombol.add_theme_font_size_override("font_size", 12)
	_tombol.add_theme_color_override("font_color", Color("4E9AA8"))
	_tombol.add_theme_color_override("font_focus_color", Color("4FF0F5"))
	_tombol.add_theme_color_override("font_hover_color", Color("4FF0F5"))
	if font:
		_tombol.add_theme_font_override("font", font)
	_tombol.pressed.connect(tutup)
	_tombol.focus_neighbor_top = NodePath(".")
	_tombol.focus_neighbor_bottom = NodePath(".")
	_tombol.focus_neighbor_left = NodePath(".")
	_tombol.focus_neighbor_right = NodePath(".")
	akar.add_child(_tombol)
	_tombol.grab_focus()

	create_tween().tween_property(akar, "modulate:a", 1.0, 0.25)


func _process(delta: float) -> void:
	if not _otomatis or _selesai:
		return
	var bar := _teks.get_v_scroll_bar()
	_gulir += KECEPATAN * delta
	bar.value = _gulir
	if bar.value >= bar.max_value - bar.page - 1.0 and _gulir > 1.0:
		_otomatis = false


func _unhandled_input(event: InputEvent) -> void:
	if _selesai:
		return
	if event.is_action_pressed("ui_cancel"):
		tutup()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
		_otomatis = false
		var bar := _teks.get_v_scroll_bar()
		bar.value += (-24.0 if event.is_action_pressed("ui_up") else 24.0)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_otomatis = false


func tutup() -> void:
	if _selesai:
		return
	_selesai = true
	var tw := create_tween()
	tw.tween_property(get_child(0), "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		ditutup.emit()
		queue_free())
