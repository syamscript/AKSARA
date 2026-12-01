# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Efek gelombang pindai Nara: lingkaran yang membesar lalu memudar (digambar prosedural, bukan gambar).
extends Node2D

var radius_akhir := 260.0
var lama := 0.55
var _t := 0.0

func _ready() -> void:
	z_index = 55
	z_as_relative = false

func _process(delta: float) -> void:
	_t += delta
	if _t >= lama + 0.25:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var k := clampf(_t / lama, 0.0, 1.0)
	var r := lerpf(8.0, radius_akhir, 1.0 - pow(1.0 - k, 3.0))
	var a := (1.0 - k) * 0.8 if _t < lama else 0.0
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 64, Color(0.45, 0.95, 0.9, a), 2.0)
	draw_arc(Vector2.ZERO, r * 0.92, 0.0, TAU, 64, Color(0.45, 0.95, 0.9, a * 0.35), 1.0)
