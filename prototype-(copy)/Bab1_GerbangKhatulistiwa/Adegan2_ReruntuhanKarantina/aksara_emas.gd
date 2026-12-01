# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Efek "aksara emas menjalar" dari tangan Aksa ke panel terminal (naskah Bab 1 Adegan 2).
# SEMENTARA: BENTUK SEDERHANA digambar script (garis patah & titik emas), BUKAN huruf aksara.
# SLOT TIM: isi `tekstur_tim` dengan gambar satu huruf/ornamen aksara emas (PNG transparan, +-8-12 px)
#           -> huruf itu yang disebar di sepanjang jalur dan di permukaan panel.
# Pakai: var e = AksaraEmas.new(); add_child(e); await e.jalankan(dari, ke, lebar_panel)
extends Node2D

@export var tekstur_tim: Texture2D
@export var warna := Color(1.0, 0.8, 0.35)

var _dari := Vector2.ZERO
var _ke := Vector2.ZERO
var _lebar := 50.0
var _maju := 0.0        # 0..1 jalur dari tangan ke panel
var _sebar := 0.0       # 0..1 menjalar di permukaan panel
var _redup := 1.0
var _titik: Array = []  # titik acak di permukaan panel

func _ready() -> void:
	z_index = 16
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m

func jalankan(dari: Vector2, ke: Vector2, lebar := 50.0) -> void:
	_dari = dari
	_ke = ke
	_lebar = lebar
	for i in 18:
		_titik.append(Vector2(randf_range(-0.5, 0.5) * lebar, randf_range(-0.5, 0.5) * lebar * 0.7))
	var tw := create_tween()
	tw.tween_property(self, "_maju", 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_sebar", 1.0, 1.0)
	tw.tween_interval(0.6)
	tw.tween_property(self, "_redup", 0.0, 0.8)
	await tw.finished
	queue_free()

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	var w := Color(warna, _redup)
	var langkah := 14
	var ujung := int(langkah * _maju)
	var sebelum := _dari
	for i in range(1, ujung + 1):
		var t := float(i) / langkah
		var p := _dari.lerp(_ke, t) + Vector2(0, sin(t * 18.0 + Time.get_ticks_msec() * 0.01) * 3.0)
		draw_line(sebelum, p, w, 1.5)
		_huruf(p, w, i)
		sebelum = p
	if _sebar > 0.0:
		var n := int(_titik.size() * _sebar)
		for i in n:
			var q: Vector2 = _ke + _titik[i]
			draw_line(_ke, q, Color(w, w.a * 0.5), 1.0)
			_huruf(q, w, i)

func _huruf(p: Vector2, w: Color, i: int) -> void:
	if tekstur_tim:
		draw_texture(tekstur_tim, p - tekstur_tim.get_size() / 2.0, w)
		return
	# bentuk sementara: kait kecil seperti goresan
	var a := 3.0
	match i % 3:
		0:
			draw_polyline(PackedVector2Array([p + Vector2(-a, a), p + Vector2(0, -a), p + Vector2(a, a)]), w, 1.0)
		1:
			draw_polyline(PackedVector2Array([p + Vector2(-a, 0), p + Vector2(a, 0), p + Vector2(a, a)]), w, 1.0)
		_:
			draw_circle(p, 1.3, w)
