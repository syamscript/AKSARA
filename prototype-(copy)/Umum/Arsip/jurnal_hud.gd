# Panel Jurnal Arsip (tombol J): membaca ulang fragmen arsip dan papan catatan yang sudah ditemukan.
# Bingkai: gambar jurnal buatan tim (Umum/Arsip/Gambar/bingkai_jurnal.png): bar atas = judul, kiri = daftar, kanan = isi.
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
var _gulir_isi: ScrollContainer

func _ready() -> void:
	layer = 65
	process_mode = Node.PROCESS_MODE_ALWAYS
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	_bangun_ui()
	visible = false

const BINGKAI := preload("res://Umum/Arsip/Gambar/bingkai_jurnal.png")   # bingkai jurnal buatan tim (98x81)
const SKALA := 3                        # diperbesar bilangan bulat supaya piksel tetap tajam
# daerah di dalam bingkai (koordinat gambar asli, sebelum diperbesar)
const R_ATAS := Rect2(3, 17, 92, 13)
const R_KIRI := Rect2(5, 35, 40, 40)
const R_KANAN := Rect2(52, 35, 40, 40)

func _bangun_ui() -> void:
	var latar := ColorRect.new()
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	latar.color = Color(0.0, 0.01, 0.02, 0.65)
	add_child(latar)

	var ukuran := Vector2(BINGKAI.get_width(), BINGKAI.get_height()) * SKALA
	var bingkai := Control.new()
	bingkai.anchor_left = 0.5
	bingkai.anchor_right = 0.5
	bingkai.anchor_top = 0.5
	bingkai.anchor_bottom = 0.5
	bingkai.offset_left = -ukuran.x / 2.0
	bingkai.offset_right = ukuran.x / 2.0
	bingkai.offset_top = -ukuran.y / 2.0 + 8.0
	bingkai.offset_bottom = ukuran.y / 2.0 + 8.0
	add_child(bingkai)
	var gambar := TextureRect.new()
	gambar.texture = BINGKAI
	gambar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.size = ukuran
	bingkai.add_child(gambar)
	_panel = PanelContainer.new()          # dipertahankan untuk kompatibilitas (tidak terlihat)
	_panel.visible = false
	bingkai.add_child(_panel)

	# bar atas: judul + hitungan
	var atas := HBoxContainer.new()
	_taruh(atas, R_ATAS)
	bingkai.add_child(atas)
	var tajuk := Label.new()
	tajuk.text = "JURNAL ARSIP"
	tajuk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tajuk.add_theme_font_size_override("font_size", 10)
	tajuk.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	_hitungan = Label.new()
	_hitungan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hitungan.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hitungan.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hitungan.add_theme_font_size_override("font_size", 7)
	_hitungan.add_theme_color_override("font_color", Color(0.75, 0.95, 0.82))
	atas.add_child(tajuk)
	atas.add_child(_hitungan)

	# halaman kiri: daftar entri
	var gulir_kiri := ScrollContainer.new()
	_taruh(gulir_kiri, R_KIRI)
	gulir_kiri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_daftar = VBoxContainer.new()
	_daftar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_daftar.add_theme_constant_override("separation", 2)
	gulir_kiri.add_child(_daftar)
	bingkai.add_child(gulir_kiri)

	# halaman kanan: isi entri
	var gulir_kanan := ScrollContainer.new()
	_taruh(gulir_kanan, R_KANAN)
	gulir_kanan.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var kanan := VBoxContainer.new()
	kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kanan.add_theme_constant_override("separation", 3)
	_kategori = Label.new()
	_kategori.add_theme_font_size_override("font_size", 6)
	_kategori.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	_judul = Label.new()
	_judul.add_theme_font_size_override("font_size", 8)
	_judul.add_theme_color_override("font_color", Color(0.95, 0.85, 0.6))
	_judul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_isi = Label.new()
	_isi.add_theme_font_size_override("font_size", 7)
	_isi.add_theme_color_override("font_color", Color(0.9, 0.94, 0.96))
	_isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kanan.add_child(_kategori)
	kanan.add_child(_judul)
	kanan.add_child(_isi)
	gulir_kanan.add_child(kanan)
	bingkai.add_child(gulir_kanan)
	_gulir_isi = gulir_kanan

	# petunjuk tombol di bawah bingkai
	var petunjuk := Label.new()
	petunjuk.text = "[W/S] Pilih · [J/Esc] Tutup"
	petunjuk.position = Vector2(0, ukuran.y + 2)
	petunjuk.size = Vector2(ukuran.x, 10)
	petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	petunjuk.add_theme_font_size_override("font_size", 7)
	petunjuk.add_theme_color_override("font_color", Color(0.7, 0.78, 0.82))
	bingkai.add_child(petunjuk)

func _taruh(c: Control, r: Rect2) -> void:
	c.position = r.position * SKALA
	c.size = r.size * SKALA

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
	_hitungan.text = "Fragmen %d/%d" % [Arsip.ditemukan.size(), Arsip.total_semua()]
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
		b.add_theme_font_size_override("font_size", 6)
		b.custom_minimum_size = Vector2(R_KIRI.size.x * SKALA - 4, 0)
		var g := StyleBoxFlat.new()
		g.bg_color = Color(0.06, 0.1, 0.14, 0.75)
		g.set_content_margin_all(3)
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
	if _gulir_isi:
		_gulir_isi.scroll_vertical = 0
	for j in _tombol.size():
		_tombol[j].add_theme_color_override("font_color", Color(1.0, 0.85, 0.45) if j == i else Color(0.8, 0.88, 0.9))
