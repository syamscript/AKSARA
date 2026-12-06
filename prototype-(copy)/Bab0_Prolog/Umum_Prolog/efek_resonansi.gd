# Efek Resonansi di tangan Aksa (Prolog): cincin cahaya emas di telapak, empat titik aksara mengorbit, guratan aksara
# berdenyut dari telapak ke siku, dan serbuk cahaya naik. Pengganti garis zigzag lama (keputusan tim 6 Des 2026).
# BENTUK SEDERHANA digambar script (_draw + CPUParticles2D), dalam satuan piksel dunia.
extends Node2D

const EMAS := Color(1.0, 0.82, 0.35)
var arah := 1.0          # 1 = Aksa menghadap kanan
var kuat := 0.0          # 0..1, dinaikkan oleh tween pemanggil
var kaki_lokal := Vector2.ZERO   # kaki Aksa dalam koordinat pemain; efek mengikuti arah hadap Aksa
var _t := 0.0

func _ready() -> void:
	var p := CPUParticles2D.new()
	p.amount = 12
	p.lifetime = 0.9
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 5.0
	p.direction = Vector2(0, -1)
	p.spread = 35.0
	p.gravity = Vector2(0, -18)
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 10.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.9, 0.55, 1.0))
	g.set_color(1, Color(1.0, 0.7, 0.25, 0.0))
	p.color_ramp = g
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = m
	add_child(p)
	material = m

func _process(delta: float) -> void:
	_t += delta
	var pemain := get_parent() as Node2D
	if pemain and "facing" in pemain:
		arah = 1.0 if pemain.facing == "walk_R" else -1.0
		position = kaki_lokal + Vector2(14 * arah, -28) / pemain.scale.x
	queue_redraw()

func _draw() -> void:
	if kuat <= 0.01:
		return
	var a := kuat
	# cincin di telapak (berdenyut)
	var r := 6.0 + sin(_t * 5.0) * 1.0
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 20, Color(EMAS, 0.85 * a), 1.0)
	draw_circle(Vector2.ZERO, 2.0, Color(1, 0.95, 0.75, 0.9 * a))
	# empat titik aksara mengorbit
	for i in 4:
		var sudut := _t * 2.2 + i * TAU / 4.0
		var p := Vector2(cos(sudut), sin(sudut) * 0.6) * 10.0
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(EMAS, a))
	# guratan aksara dari telapak ke siku: tiga garis pendek menyala bergantian
	for i in 3:
		var nyala := 0.4 + 0.6 * maxf(0.0, sin(_t * 4.0 - i * 0.9))
		var asal := Vector2(-(5.0 + i * 5.0) * arah, 2.0 + i * 1.5)
		draw_line(asal, asal + Vector2(-3.0 * arah, -2.0), Color(EMAS, nyala * a), 1.0)
		draw_line(asal + Vector2(-3.0 * arah, -2.0), asal + Vector2(-4.0 * arah, 1.0), Color(EMAS, nyala * a * 0.8), 1.0)
