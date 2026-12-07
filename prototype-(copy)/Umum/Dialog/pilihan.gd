# Kotak pilihan dialog. Tombol 1/2/3 langsung memilih; W/S (atau panah) + E juga bisa.
# Pakai:  var i: int = await Pilihan.tampil(self, ["A — ...", "B — ...", "C — ..."])
# Tampilan = Panel/Label bawaan Godot (bentuk sederhana), warna mengikuti gelembung dialog.
extends CanvasLayer

signal dipilih(indeks: int)

var _opsi: Array = []
var _label: Array[Label] = []
var _sorot := 0
var _selesai := false

static func tampil(induk: Node, opsi: Array) -> int:
	var p = load("res://Umum/Dialog/pilihan.gd").new()
	p._opsi = opsi
	induk.get_tree().root.add_child(p)
	var i: int = await p.dipilih
	p.queue_free()
	return i

func _ready() -> void:
	layer = 60
	var kotak := PanelContainer.new()
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.04, 0.06, 0.09, 0.92)
	gaya.border_color = Color(0.45, 0.9, 0.95, 0.9)
	gaya.set_border_width_all(1)
	gaya.set_content_margin_all(8)
	kotak.add_theme_stylebox_override("panel", gaya)
	kotak.anchor_left = 0.5
	kotak.anchor_right = 0.5
	kotak.anchor_top = 1.0
	kotak.anchor_bottom = 1.0
	kotak.offset_left = -230
	kotak.offset_right = 230
	kotak.offset_top = -40 - 22 * _opsi.size()
	kotak.offset_bottom = -16
	add_child(kotak)
	var isi := VBoxContainer.new()
	kotak.add_child(isi)
	for i in _opsi.size():
		var l := Label.new()
		l.text = "%d. %s" % [i + 1, _opsi[i]]
		l.add_theme_font_size_override("font_size", 11)
		isi.add_child(l)
		_label.append(l)
	_perbarui()

func _perbarui() -> void:
	for i in _label.size():
		_label[i].add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if i == _sorot else Color(0.82, 0.88, 0.9))

func _unhandled_input(e: InputEvent) -> void:
	if _selesai:
		return

	var ditangani := false
	var naik := e.is_action_pressed("ui_up")
	var turun := e.is_action_pressed("ui_down")

	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode
		if k >= KEY_1 and k < KEY_1 + _opsi.size():
			_pilih(k - KEY_1)
			ditangani = true
		elif k == KEY_W or k == KEY_UP:
			naik = true
		elif k == KEY_S or k == KEY_DOWN:
			turun = true

	if not ditangani and naik:
		_sorot = posmod(_sorot - 1, _opsi.size())
		_perbarui()
		ditangani = true
	elif not ditangani and turun:
		_sorot = posmod(_sorot + 1, _opsi.size())
		_perbarui()
		ditangani = true
	elif not ditangani and (e.is_action_pressed("ui_accept") or e.is_action_pressed("interaksi")):
		_pilih(_sorot)
		ditangani = true

	if ditangani:
		get_viewport().set_input_as_handled()

func _pilih(i: int) -> void:
	_selesai = true
	_sorot = i
	_perbarui()
	await (Engine.get_main_loop() as SceneTree).create_timer(0.25).timeout
	dipilih.emit(i)
