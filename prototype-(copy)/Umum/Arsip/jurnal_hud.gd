# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Panel Jurnal Arsip (tombol J): membaca ulang fragmen arsip dan papan catatan yang sudah ditemukan.
extends CanvasLayer

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const SFX_BUKA := preload("res://SFX/UI/pause_open.wav")
const SFX_TUTUP := preload("res://SFX/UI/pause_close.wav")

var _panel: PanelContainer
var _hitungan: Label
var _daftar: VBoxContainer
var _kategori: Label
var _judul: Label
var _isi: Label
var _suara: AudioStreamPlayer
var _entri: Array = []
var _tombol: Array[Button] = []
var _indeks := 0

func _ready() -> void:
	layer = 65
	process_mode = Node.PROCESS_MODE_ALWAYS
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	_bangun_ui()
	visible = false

func _bangun_ui() -> void:
	var latar := ColorRect.new()
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	latar.color = Color(0.0, 0.01, 0.02, 0.65)
	add_child(latar)

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_left = -250.0
	_panel.offset_right = 250.0
	_panel.offset_top = -132.0
	_panel.offset_bottom = 132.0
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.03, 0.05, 0.08, 0.94)
	gaya.border_color = Color(0.45, 0.9, 0.95, 0.85)
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(3)
	gaya.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", gaya)
	add_child(_panel)

	var akar := VBoxContainer.new()
	akar.add_theme_constant_override("separation", 6)
	_panel.add_child(akar)

	var atas := HBoxContainer.new()
	var tajuk := Label.new()
	tajuk.text = "JURNAL ARSIP"
	tajuk.add_theme_font_size_override("font_size", 10)
	tajuk.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	_hitungan = Label.new()
	_hitungan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hitungan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hitungan.add_theme_font_size_override("font_size", 8)
	_hitungan.add_theme_color_override("font_color", Color(0.75, 0.95, 0.82))
	var petunjuk := Label.new()
	petunjuk.text = "[W/S] Pilih · [J/Esc] Tutup"
	petunjuk.add_theme_font_size_override("font_size", 7)
	petunjuk.add_theme_color_override("font_color", Color(0.7, 0.78, 0.82))
	atas.add_child(tajuk)
	atas.add_child(_hitungan)
	atas.add_child(petunjuk)
	akar.add_child(atas)

	var garis := ColorRect.new()
	garis.custom_minimum_size = Vector2(0, 1)
	garis.color = Color(0.45, 0.9, 0.95, 0.35)
	akar.add_child(garis)

	var belah := HBoxContainer.new()
	belah.size_flags_vertical = Control.SIZE_EXPAND_FILL
	belah.add_theme_constant_override("separation", 10)
	akar.add_child(belah)

	var gulir_kiri := ScrollContainer.new()
	gulir_kiri.custom_minimum_size = Vector2(175, 0)
	gulir_kiri.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_daftar = VBoxContainer.new()
	_daftar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_daftar.add_theme_constant_override("separation", 3)
	gulir_kiri.add_child(_daftar)
	belah.add_child(gulir_kiri)

	var pembatas := ColorRect.new()
	pembatas.custom_minimum_size = Vector2(1, 0)
	pembatas.color = Color(0.45, 0.9, 0.95, 0.25)
	belah.add_child(pembatas)

	var gulir_kanan := ScrollContainer.new()
	gulir_kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gulir_kanan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var kanan := VBoxContainer.new()
	kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kanan.add_theme_constant_override("separation", 5)
	_kategori = Label.new()
	_kategori.add_theme_font_size_override("font_size", 6)
	_kategori.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	_judul = Label.new()
	_judul.add_theme_font_size_override("font_size", 10)
	_judul.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	_judul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_isi = Label.new()
	_isi.add_theme_font_size_override("font_size", 8)
	_isi.add_theme_color_override("font_color", Color(0.9, 0.94, 0.96))
	_isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kanan.add_child(_kategori)
	kanan.add_child(_judul)
	kanan.add_child(_isi)
	gulir_kanan.add_child(kanan)
	belah.add_child(gulir_kanan)

func _input(e: InputEvent) -> void:
	if visible:
		if (e.is_action_pressed("jurnal") or e.is_action_pressed("pause")) and not e.is_echo():
			_tutup()
			get_viewport().set_input_as_handled()
		elif e is InputEventKey and e.pressed and not e.echo and _entri.size() > 0:
			var k: int = (e as InputEventKey).physical_keycode
			if k == KEY_W or k == KEY_UP:
				_pilih(posmod(_indeks - 1, _entri.size()))
				get_viewport().set_input_as_handled()
			elif k == KEY_S or k == KEY_DOWN:
				_pilih(posmod(_indeks + 1, _entri.size()))
				get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("jurnal") and not e.is_echo():
		if get_tree().paused or Aksi.terkunci(self):
			return
		_buka()
		get_viewport().set_input_as_handled()

func _buka() -> void:
	_muat_isi()
	visible = true
	get_tree().paused = true
	_suara.stream = SFX_BUKA
	_suara.play()

func _tutup() -> void:
	visible = false
	get_tree().paused = false
	_suara.stream = SFX_TUTUP
	_suara.play()

func _muat_isi() -> void:
	for c in _daftar.get_children():
		c.queue_free()
	_tombol.clear()
	_entri = Arsip.semua_entri()
	_hitungan.text = "Fragmen %d/%d" % [Arsip.ditemukan.size(), Arsip.total_bab3]
	if _entri.is_empty():
		_kategori.text = "KOSONG"
		_judul.text = "BELUM ADA CATATAN"
		_isi.text = "Temukan kristal arsip hijau atau papan catatan, lalu tekan R untuk menyimpannya di sini."
		return
	for i in _entri.size():
		var item: Dictionary = _entri[i]
		var b := Button.new()
		b.text = String(item.get("judul", ""))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_size_override("font_size", 7)
		var g := StyleBoxFlat.new()
		g.bg_color = Color(0.06, 0.1, 0.14, 0.75)
		g.set_content_margin_all(4)
		b.add_theme_stylebox_override("normal", g)
		b.pressed.connect(_pilih.bind(i))
		_daftar.add_child(b)
		_tombol.append(b)
	_pilih(clampi(_indeks, 0, _entri.size() - 1))

func _pilih(i: int) -> void:
	_indeks = i
	var item: Dictionary = _entri[i]
	_kategori.text = String(item.get("kategori", ""))
	_judul.text = String(item.get("judul", ""))
	_isi.text = String(item.get("isi", ""))
	for j in _tombol.size():
		_tombol[j].add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if j == i else Color(0.8, 0.88, 0.9))
