# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Pola aksara sederhana untuk puzzle Kolam Memori (Bab 2 Adegan 4): tiga pola berbeda pada simpul & relief.
# BENTUK DIGAMBAR SCRIPT (garis & lingkaran), BUKAN huruf aksara sungguhan. SLOT TIM: `tekstur_tim` (PNG pola aksara)
# menggantikan gambar garis bila diisi.
#   jenis 0 = lingkaran bertitik, 1 = tiga garis bertingkat, 2 = gelombang berkait
@tool
extends Node2D

@export_range(0, 2) var jenis := 0:
	set(v):
		jenis = v
		queue_redraw()
@export var ukuran := 10.0:
	set(v):
		ukuran = v
		queue_redraw()
@export var warna := Color(0.55, 1.0, 0.85):
	set(v):
		warna = v
		queue_redraw()
@export var tekstur_tim: Texture2D
@export var tebal := 1.5

func _ready() -> void:
	if not Engine.is_editor_hint():
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		material = m
	queue_redraw()

func _draw() -> void:
	if tekstur_tim:
		draw_texture(tekstur_tim, -tekstur_tim.get_size() / 2.0, warna)
		return
	var u := ukuran
	match jenis:
		0:
			draw_arc(Vector2.ZERO, u, 0.0, TAU, 20, warna, tebal)
			draw_circle(Vector2.ZERO, u * 0.25, warna)
			draw_line(Vector2(0, -u * 1.4), Vector2(0, -u), warna, tebal)
		1:
			for i in 3:
				var y := (i - 1) * u * 0.7
				draw_line(Vector2(-u + i * u * 0.3, y), Vector2(u - i * u * 0.3, y), warna, tebal)
			draw_line(Vector2(-u, -u * 0.7), Vector2(-u, u * 0.7), warna, tebal)
		2:
			var pts := PackedVector2Array()
			for k in 13:
				var t := k / 12.0
				pts.append(Vector2(lerpf(-u, u, t), sin(t * TAU) * u * 0.45))
			draw_polyline(pts, warna, tebal)
			draw_line(Vector2(u, 0), Vector2(u, -u), warna, tebal)
			draw_line(Vector2(u, -u), Vector2(u * 0.5, -u * 0.8), warna, tebal)
