# Layar PENGATURAN (gaya menu utama), dipakai di menu utama dan menu jeda.
# Pakai: var l = LayarPengaturan.buka(self); await l.ditutup
# ↑/↓ pilih, ←/→ ubah, [R] setel ulang, [Esc] kembali (otomatis tersimpan). Mouse: klik baris, klik/geser bilah.
# Teks BUKAN dari naskah.
extends CanvasLayer

signal ditutup

const FONT_JUDUL := preload("res://Umum/Font/pixelify_judul.tres")
const FONT_MENU := preload("res://Umum/Font/Silkscreen-Regular.ttf")
const SFX_HOVER := preload("res://SFX/UI/hover_01.wav")
const SFX_UBAH := preload("res://SFX/UI/select_01.wav")
const SFX_TUTUP := preload("res://SFX/UI/back_01.wav")

const WARNA_JUDUL := Color(0.87, 0.96, 1.0)
const WARNA_REDUP := Color(0.31, 0.6, 0.66)
const WARNA_FOKUS := Color(0.31, 0.94, 0.96)
const WARNA_KELOMPOK := Color(0.55, 0.92, 0.86)
const LEBAR_BILAH := 120.0

# [kunci, label, jenis]   jenis: "geser" (0..1) / "pilih"
const BARIS := [
	["", "AUDIO", "kelompok"],
	["vol_utama", "VOLUME UTAMA", "geser"],
	["vol_musik", "MUSIK", "geser"],
	["vol_efek", "EFEK SUARA", "geser"],
	["", "LAYAR", "kelompok"],
	["kecerahan", "KECERAHAN", "geser"],
	["layar_penuh", "LAYAR PENUH", "pilih"],
	["getaran", "GETARAN LAYAR", "pilih"],
	["", "PERMAINAN", "kelompok"],
	["teks", "KECEPATAN TEKS", "pilih"],
]

var _p: Node                       # autoload Pengaturan
var _baris: Array = []             # {kunci, jenis, nama: Label, bilah: Control, isi: ColorRect, tombol: ColorRect, nilai: Label}
var _pilih := 0
var _sfx: AudioStreamPlayer

static func buka(induk: Node) -> CanvasLayer:
	var l = load("res://Umum/Pengaturan/layar_pengaturan.gd").new()
	induk.add_child(l)
	return l

func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_p = get_node_or_null("/root/Pengaturan")
	_sfx = AudioStreamPlayer.new()
	_sfx.volume_db = -8.0
	add_child(_sfx)
	_bangun()
	_segarkan()
	_fokus(0, true)
	get_viewport().gui_release_focus()

# ------------------------------------------------------------------ nilai
func _nilai(kunci: String):
	return _p.get(kunci) if _p else null

func _ubah(i: int, arah: int) -> void:
	if _p == null:
		return
	var b: Dictionary = _baris[i]
	var k: String = b.kunci
	match k:
		"kecerahan":
			_p.kecerahan = clampf(snappedf(_p.kecerahan + 0.1 * arah, 0.1), 0.5, 1.5)
		"layar_penuh", "getaran":
			_p.set(k, not bool(_p.get(k)))
		"teks":
			var u: Array = _p.URUTAN_TEKS
			_p.teks = u[wrapi(u.find(_p.teks) + arah, 0, u.size())]
		_:
			_p.set(k, clampf(snappedf(float(_p.get(k)) + 0.1 * arah, 0.1), 0.0, 1.0))
	_p.terapkan()
	_segarkan()
	_bunyi(SFX_UBAH)

func _atur_dari_mouse(i: int, x_lokal: float) -> void:
	var b: Dictionary = _baris[i]
	var t := clampf(x_lokal / LEBAR_BILAH, 0.0, 1.0)
	if b.kunci == "kecerahan":
		_p.kecerahan = snappedf(0.5 + t, 0.1)
	else:
		_p.set(b.kunci, snappedf(t, 0.1))
	_p.terapkan()
	_segarkan()

func _segarkan() -> void:
	for b in _baris:
		var v = _nilai(b.kunci)
		if b.jenis == "geser":
			var t: float = (float(v) - 0.5) if b.kunci == "kecerahan" else float(v)
			b.isi.size.x = LEBAR_BILAH * t
			b.tombol.position.x = LEBAR_BILAH * t - 2.0
			b.nilai.text = "%d%%" % roundi(float(v) * 100.0)
		elif b.kunci == "teks":
			b.nilai.text = "< %s >" % str(v)
		else:
			b.nilai.text = "< %s >" % ("YA" if bool(v) else "TIDAK")

# ------------------------------------------------------------------ masukan
func _input(event: InputEvent) -> void:
	# Dipakai _input (bukan _unhandled_input) agar tombol menu di belakang tidak ikut bergerak fokusnya.
	if event is InputEventMouse:
		return
	get_viewport().set_input_as_handled()
	if not event.is_pressed():
		return
	if event.is_echo() and not (event.is_action("ui_left") or event.is_action("ui_right")):
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		tutup()
	elif event.is_action_pressed("ui_up"):
		_fokus(wrapi(_pilih - 1, 0, _baris.size()))
	elif event.is_action_pressed("ui_down"):
		_fokus(wrapi(_pilih + 1, 0, _baris.size()))
	elif event.is_action_pressed("ui_left", true):
		_ubah(_pilih, -1)
	elif event.is_action_pressed("ui_right", true):
		_ubah(_pilih, 1)
	elif event.is_action_pressed("ui_accept") and _baris[_pilih].jenis == "pilih":
		_ubah(_pilih, 1)
	elif event is InputEventKey and (event as InputEventKey).keycode == KEY_R:
		if _p:
			_p.setel_ulang()
			_segarkan()
			_bunyi(SFX_UBAH)

func tutup() -> void:
	if _p:
		_p.simpan()
	_bunyi(SFX_TUTUP)
	ditutup.emit()
	queue_free()

func _fokus(i: int, diam := false) -> void:
	_pilih = i
	for j in _baris.size():
		var b: Dictionary = _baris[j]
		var aktif := j == i
		var w := WARNA_FOKUS if aktif else WARNA_REDUP
		b.nama.text = ("◆ " if aktif else "  ") + b.label
		b.nama.add_theme_color_override("font_color", w)
		b.nilai.add_theme_color_override("font_color", w)
		if b.isi:
			b.isi.color = w
	if not diam:
		_bunyi(SFX_HOVER, -14.0)

func _bunyi(s: AudioStream, db := -8.0) -> void:
	_sfx.stream = s
	_sfx.volume_db = db
	_sfx.play()

# ------------------------------------------------------------------ tampilan
func _bangun() -> void:
	var redup := ColorRect.new()
	redup.color = Color(0.01, 0.03, 0.05, 0.7)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(redup)
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tengah)
	var panel := PanelContainer.new()
	var g := StyleBoxFlat.new()
	g.bg_color = Color(0.02, 0.05, 0.08, 0.94)
	g.border_color = Color(WARNA_REDUP, 0.7)
	g.set_border_width_all(1)
	g.set_corner_radius_all(3)
	g.content_margin_left = 18
	g.content_margin_right = 18
	g.content_margin_top = 12
	g.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", g)
	tengah.add_child(panel)
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 6)
	panel.add_child(kolom)
	var judul := _label("PENGATURAN", 20, WARNA_JUDUL, FONT_JUDUL)
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(judul)
	for d in BARIS:
		if d[2] == "kelompok":
			kolom.add_child(_label(d[1], 7, WARNA_KELOMPOK, FONT_MENU))
			continue
		var i := _baris.size()
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.mouse_filter = Control.MOUSE_FILTER_STOP
		h.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_fokus(i)
				if d[2] == "pilih":
					_ubah(i, 1))
		h.mouse_entered.connect(func() -> void:
			if _pilih != i:
				_fokus(i))
		var nama := _label("  " + d[1], 10, WARNA_REDUP, FONT_MENU)
		nama.custom_minimum_size = Vector2(150, 0)
		h.add_child(nama)
		var b := {"kunci": d[0], "label": d[1], "jenis": d[2], "nama": nama, "isi": null, "tombol": null}
		if d[2] == "geser":
			var bilah := Control.new()
			bilah.custom_minimum_size = Vector2(LEBAR_BILAH, 12)
			bilah.mouse_filter = Control.MOUSE_FILTER_STOP
			var latar := ColorRect.new()
			latar.color = Color(0.1, 0.18, 0.22)
			latar.size = Vector2(LEBAR_BILAH, 6)
			latar.position = Vector2(0, 4)
			latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bilah.add_child(latar)
			var isi := ColorRect.new()
			isi.size = Vector2(0, 6)
			isi.position = Vector2(0, 4)
			isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bilah.add_child(isi)
			var tombol := ColorRect.new()
			tombol.color = WARNA_JUDUL
			tombol.size = Vector2(4, 12)
			tombol.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bilah.add_child(tombol)
			bilah.gui_input.connect(func(e: InputEvent) -> void:
				var tekan: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
				var seret: bool = e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0
				if tekan or seret:
					_fokus(i, true)
					_atur_dari_mouse(i, e.position.x))
			h.add_child(bilah)
			b.isi = isi
			b.tombol = tombol
		else:
			var kosong := Control.new()
			kosong.custom_minimum_size = Vector2(0, 12)
			kosong.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(kosong)
		var nilai := _label("", 10, WARNA_REDUP, FONT_MENU)
		nilai.custom_minimum_size = Vector2(80, 0)
		h.add_child(nilai)
		b.nilai = nilai
		kolom.add_child(h)
		_baris.append(b)
	var jarak := Control.new()
	jarak.custom_minimum_size = Vector2(0, 4)
	kolom.add_child(jarak)
	var kaki := _label("←/→ Ubah    ↑/↓ Pilih    [Esc] Kembali    [R] Setel ulang", 7, WARNA_REDUP, FONT_MENU)
	kaki.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(kaki)

func _label(t: String, ukuran: int, warna: Color, f: Font) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
