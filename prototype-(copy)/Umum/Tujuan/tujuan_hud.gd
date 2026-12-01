# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# HUD TUJUAN (objective) di pojok kiri atas. Dipakai semua adegan.
#   var hud = get_tree().get_first_node_in_group("tujuan_hud")
#   hud.atur("Masuki Distrik Hunian Kota Ananta")   -> muncul dengan animasi + bunyi
#   hud.selesai()                                   -> dicentang, lalu memudar
extends CanvasLayer

const BUNYI_BARU := preload("res://SFX/Interaction/scanner_ping.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_note_5.wav")
const JurnalHUD = preload("res://Umum/Arsip/jurnal_hud.gd")
const WARNA_JUDUL := Color(0.55, 0.92, 0.86)
const WARNA_TEKS := Color(0.92, 0.95, 0.96)
const WARNA_SELESAI := Color(0.95, 0.8, 0.45)

var tujuan_sekarang := ""
var _panel: PanelContainer
var _judul: Label
var _teks: Label
var _suara: AudioStreamPlayer
var _tw: Tween

func _ready() -> void:
	layer = 15
	add_to_group("tujuan_hud")
	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.05, 0.07, 0.6)
	sb.border_color = Color(WARNA_JUDUL, 0.7)
	sb.border_width_left = 2
	sb.set_corner_radius_all(2)
	sb.content_margin_left = 6; sb.content_margin_right = 7
	sb.content_margin_top = 3; sb.content_margin_bottom = 4
	_panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	_judul = Label.new()
	_judul.text = "TUJUAN"
	_judul.add_theme_font_size_override("font_size", 6)
	_judul.add_theme_color_override("font_color", WARNA_JUDUL)
	_teks = Label.new()
	_teks.add_theme_font_size_override("font_size", 7)
	_teks.add_theme_color_override("font_color", WARNA_TEKS)
	_teks.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	v.add_child(_judul)
	v.add_child(_teks)
	_panel.add_child(v)
	_panel.position = Vector2(8, 8)
	_panel.modulate.a = 0.0
	add_child(_panel)
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -10.0
	add_child(_suara)
	add_child(JurnalHUD.new())

## Tampilkan tujuan baru.
func atur(teks: String) -> void:
	tujuan_sekarang = teks
	if _tw:
		_tw.kill()
	_judul.text = "TUJUAN BARU"
	_judul.add_theme_color_override("font_color", WARNA_JUDUL)
	_teks.text = teks
	_teks.add_theme_color_override("font_color", WARNA_TEKS)
	_teks.visible_characters = 0
	_panel.position = Vector2(-4, 8)
	_suara.stream = BUNYI_BARU
	_suara.play()
	_tw = create_tween()
	_tw.tween_property(_panel, "modulate:a", 1.0, 0.25)
	_tw.parallel().tween_property(_panel, "position:x", 8.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.tween_property(_teks, "visible_characters", teks.length(), teks.length() / 45.0)
	_tw.tween_interval(2.5)
	_tw.tween_callback(func() -> void: _judul.text = "TUJUAN")

## Tandai tujuan sekarang selesai.
func selesai() -> void:
	if tujuan_sekarang == "":
		return
	tujuan_sekarang = ""
	if _tw:
		_tw.kill()
	_judul.text = "TUJUAN SELESAI"
	_judul.add_theme_color_override("font_color", WARNA_SELESAI)
	_teks.visible_characters = -1
	_teks.add_theme_color_override("font_color", Color(WARNA_TEKS, 0.6))
	_suara.stream = BUNYI_SELESAI
	_suara.play()
	_tw = create_tween()
	_tw.tween_interval(2.2)
	_tw.tween_property(_panel, "modulate:a", 0.0, 0.5)

func sembunyikan(ya: bool) -> void:
	_panel.visible = not ya
