extends CanvasLayer
## Layar Kredit menu utama: daftar bergulir otomatis. Gulir manual: tahan atas/bawah,
## roda mouse, seret teks dengan mouse, PageUp/PageDown, Home/End. Setelah 3 detik
## tanpa gulir manual, gulir otomatis lanjut lagi dari posisi itu.
## [Esc] / [Enter] / tombol TUTUP = kembali ke menu. Isi: daftar_kredit.gd.
## Pakai: var k = LayarKredit.buka(self, font); await k.ditutup

signal ditutup

const DaftarKredit := preload("res://Kredit/daftar_kredit.gd")
const KECEPATAN := 14.0   # piksel per detik (otomatis)
const KECEPATAN_MANUAL := 160.0   # piksel per detik saat atas/bawah ditahan
const JEDA_LANJUT := 3.0   # detik tanpa gulir manual sebelum otomatis lagi
const LANGKAH_RODA := 24.0

var font: Font
var _teks: RichTextLabel
var _tombol: Button
var _otomatis := true
var _gulir := 0.0
var _selesai := false
var _diam := 0.0
var _seret := false
var _seret_y := 0.0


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
	_teks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(_teks)

	var petunjuk := Label.new()
	petunjuk.text = "↑↓ / MOUSE: GULIR"
	petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	petunjuk.add_theme_font_size_override("font_size", 7)
	petunjuk.add_theme_color_override("font_color", Color(0.31, 0.6, 0.66, 0.8))
	if font:
		petunjuk.add_theme_font_override("font", font)
	akar.add_child(petunjuk)
	petunjuk.position = Vector2(568.0 - petunjuk.get_minimum_size().x, 300)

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
	if _selesai:
		return
	var bar := _teks.get_v_scroll_bar()
	var arah := Input.get_axis("ui_up", "ui_down")
	if absf(arah) > 0.1:
		_manual(arah * KECEPATAN_MANUAL * delta)
		return
	if not _otomatis:
		_diam += delta
		if _diam >= JEDA_LANJUT and not _seret and bar.value < bar.max_value - bar.page - 1.0:
			_otomatis = true
			_gulir = bar.value
		return
	_gulir += KECEPATAN * delta
	bar.value = _gulir
	if bar.value >= bar.max_value - bar.page - 1.0 and _gulir > 1.0:
		_otomatis = false


func _manual(geser: float) -> void:
	var bar := _teks.get_v_scroll_bar()
	bar.value = clampf(bar.value + geser, 0.0, bar.max_value)
	_gulir = bar.value
	_otomatis = false
	_diam = 0.0


func _input(event: InputEvent) -> void:
	# Dipakai _input agar atas/bawah tidak dimakan navigasi fokus tombol TUTUP.
	if _selesai:
		return
	if event.is_action_pressed("ui_cancel"):
		tutup()
		get_viewport().set_input_as_handled()
	elif event.is_action("ui_up") or event.is_action("ui_down"):
		get_viewport().set_input_as_handled()   # gulirnya di _process (bisa ditahan)
	elif event is InputEventKey and event.pressed:
		var bar := _teks.get_v_scroll_bar()
		match event.keycode:
			KEY_PAGEUP: _manual(-bar.page * 0.9)
			KEY_PAGEDOWN: _manual(bar.page * 0.9)
			KEY_HOME: _manual(-bar.max_value)
			KEY_END: _manual(bar.max_value)
			_: return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_manual(-LANGKAH_RODA)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_manual(LANGKAH_RODA)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var di_teks := _teks.get_global_rect().has_point(event.position)
			_seret = event.pressed and di_teks
			_seret_y = event.position.y
			if _seret:
				_manual(0.0)
	elif event is InputEventMouseMotion and _seret:
		_manual(_seret_y - event.position.y)
		_seret_y = event.position.y


func tutup() -> void:
	if _selesai:
		return
	_selesai = true
	var tw := create_tween()
	tw.tween_property(get_child(0), "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		ditutup.emit()
		queue_free())
