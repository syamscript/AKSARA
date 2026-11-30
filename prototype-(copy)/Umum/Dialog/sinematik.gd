# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Lapisan SINEMATIK: bilah hitam atas/bawah, layar hitam (fade), kartu judul bab, dan petunjuk "Tahan E untuk melewati".
# Dipakai oleh skrip adegan (mis. Bab3_KotaAnanta/Adegan1_GerbangKota/adegan1_gerbang.gd).
extends CanvasLayer

signal minta_lewati

const TINGGI_BILAH := 30.0
const LAMA_TAHAN_LEWATI := 1.0

var _atas: ColorRect
var _bawah: ColorRect
var _hitam: ColorRect
var _judul: VBoxContainer
var _judul_besar: Label
var _judul_kecil: Label
var _lewati: Label
var _tahan := 0.0
var boleh_lewati := false

func _ready() -> void:
	layer = 40
	var ukuran := Vector2(576, 324)
	_atas = _kotak(Color.BLACK, Vector2(ukuran.x, TINGGI_BILAH), Vector2(0, -TINGGI_BILAH))
	_bawah = _kotak(Color.BLACK, Vector2(ukuran.x, TINGGI_BILAH), Vector2(0, ukuran.y))
	_hitam = _kotak(Color.BLACK, ukuran, Vector2.ZERO)
	_hitam.modulate.a = 0.0
	_judul = VBoxContainer.new()
	_judul.alignment = BoxContainer.ALIGNMENT_CENTER
	_judul.position = Vector2(0, 0)
	_judul.size = ukuran
	_judul_kecil = _label(7, Color(0.55, 0.92, 0.86))
	_judul_besar = _label(14, Color(0.95, 0.8, 0.45))
	_judul.add_child(_judul_kecil)
	_judul.add_child(_judul_besar)
	_judul.modulate.a = 0.0
	add_child(_judul)
	_lewati = _label(6, Color(1, 1, 1, 0.6))
	_lewati.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lewati.size = Vector2(170, 10)
	_lewati.position = Vector2(ukuran.x - 176, ukuran.y - 14)
	_lewati.text = "Tahan [E] untuk melewati"
	_lewati.visible = false
	add_child(_lewati)

func _kotak(w: Color, s: Vector2, p: Vector2) -> ColorRect:
	var c := ColorRect.new()
	c.color = w
	c.size = s
	c.position = p
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c

func _label(ukuran: int, warna: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	return l

func _process(delta: float) -> void:
	_lewati.visible = boleh_lewati
	if not boleh_lewati:
		_tahan = 0.0
		return
	if Input.is_action_pressed("interaksi"):
		_tahan += delta
		_lewati.text = "Melewati" + ".".repeat(int(_tahan * 6.0) % 4)
		if _tahan >= LAMA_TAHAN_LEWATI:
			boleh_lewati = false
			minta_lewati.emit()
	else:
		_tahan = 0.0
		_lewati.text = "Tahan [E] untuk melewati"

## Bilah hitam atas/bawah masuk (true) atau keluar (false).
func bilah(masuk: bool, lama := 0.6) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_atas, "position:y", 0.0 if masuk else -TINGGI_BILAH, lama).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_bawah, "position:y", 324.0 - TINGGI_BILAH if masuk else 324.0, lama).set_trans(Tween.TRANS_CUBIC)

func langsung_hitam() -> void:
	_hitam.modulate.a = 1.0

## Layar dari hitam ke terang (masuk=true) atau ke hitam (masuk=false). Bisa di-await.
func pudar(ke_terang: bool, lama := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(_hitam, "modulate:a", 0.0 if ke_terang else 1.0, lama)
	await tw.finished

## Kartu judul bab di tengah layar.
func kartu_judul(kecil: String, besar: String, lama := 3.0) -> void:
	_judul_kecil.text = kecil
	_judul_besar.text = besar
	var tw := create_tween()
	tw.tween_property(_judul, "modulate:a", 1.0, 0.8)
	tw.tween_interval(lama)
	tw.tween_property(_judul, "modulate:a", 0.0, 0.8)
	await tw.finished
