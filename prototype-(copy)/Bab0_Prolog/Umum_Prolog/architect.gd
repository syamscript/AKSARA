# THE ARCHITECT - penjaga biomekanis Inti Aksara (Prolog Adegan 1, sinematik). SILUET SEMENTARA:
# tubuh = siluet The Guard (knekko, CC0) diperbesar & digelapkan; deretan mata berpola aksara merah, simpul cahaya di
# punggung & dada, akar berdenyut, lengan raksasa = BENTUK SEDERHANA digambar script. SLOT TIM: sprite The Architect.
# Titik node = kaki (lantai).
extends Node2D

const TUBUH := preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_diam.png")
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")

@export var skala := 5.0
@export var arah := -1.0                 # menghadap kiri (ke arah tim)

var tubuh: Sprite2D
var lengan: Polygon2D
var _mata: Array[PointLight2D] = []
var _simpul: Array[PointLight2D] = []
var _akar: Array[Line2D] = []
var _t := 0.0
var _redup := 0.0

func _ready() -> void:
	tubuh = Sprite2D.new()
	tubuh.texture = TUBUH
	tubuh.scale = Vector2(skala, skala)
	tubuh.offset = Vector2(0, -27)
	tubuh.flip_h = arah < 0.0
	tubuh.modulate = Color(0.46, 0.38, 0.4)
	add_child(tubuh)
	# deretan mata berpola aksara (merah)
	for i in 5:
		var m := PointLight2D.new()
		m.texture = TEX_CAHAYA
		m.color = Color(1.0, 0.18, 0.12)
		m.energy = 1.6
		m.texture_scale = 0.22
		m.position = Vector2((-14.0 + i * 7.0) * arah, -50.0 * skala * 0.92 - absf(i - 2.0) * 3.0)
		add_child(m)
		_mata.append(m)
	# simpul energi di punggung & dada
	for p in [Vector2(-12, -36), Vector2(-10, -26), Vector2(8, -32)]:
		var s := PointLight2D.new()
		s.texture = TEX_CAHAYA
		s.color = Color(0.4, 1.0, 0.85)
		s.energy = 1.2
		s.texture_scale = 0.4
		s.position = Vector2(p.x * arah, p.y) * skala
		add_child(s)
		_simpul.append(s)
	# akar berdenyut yang menjuntai
	for i in 5:
		var l := Line2D.new()
		l.width = 3.0
		l.default_color = Color(0.25, 0.85, 0.7, 0.85)
		add_child(l)
		_akar.append(l)
	# lengan raksasa (untuk sapuan)
	lengan = Polygon2D.new()
	lengan.polygon = PackedVector2Array([Vector2(0, -6), Vector2(150, -18), Vector2(170, 0), Vector2(150, 16), Vector2(0, 8)])
	lengan.color = Color(0.3, 0.26, 0.28)
	lengan.position = Vector2(6 * arah, -34) * skala
	lengan.rotation = (PI * 0.5) if arah > 0.0 else (PI * 0.5)
	lengan.scale = Vector2(arah, 1)
	lengan.visible = false
	add_child(lengan)

func _process(delta: float) -> void:
	_t += delta
	for i in _akar.size():
		var l := _akar[i]
		l.clear_points()
		var asal := Vector2((-16.0 + i * 8.0) * arah, -40.0) * skala
		for k in 6:
			var t := k / 5.0
			l.add_point(asal + Vector2(sin(_t * 1.8 + i + t * 4.0) * 8.0 * t, t * 34.0 * skala))
	for s in _simpul:
		s.energy = (0.9 + 0.5 * absf(sin(_t * 2.5))) * (1.0 - _redup)
	for m in _mata:
		m.energy = 1.6 * (1.0 - _redup * 0.8)

## Bangkit melepaskan diri dari batu: naik dari bawah garis lantai sambil membesar.
func bangkit(lama := 2.4) -> void:
	modulate.a = 0.0
	var y0 := position.y
	position.y += 40.0 * skala
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "modulate:a", 1.0, lama * 0.6)
	tw.tween_property(self, "position:y", y0, lama).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished

## Lengan raksasa menyapu ke arah `arah` (visual).
func sapu() -> void:
	lengan.visible = true
	lengan.rotation = -1.3 * arah
	var tw := create_tween()
	tw.tween_property(lengan, "rotation", 0.5 * arah, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.3)
	tw.tween_property(lengan, "rotation", -0.4 * arah, 0.4)
	await tw.finished

## Melangkah berat ke x (dunia).
func melangkah_ke(x: float, lama: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x, lama).set_trans(Tween.TRANS_SINE)
	await tw.finished

## Simpul di punggung meredup (protokol penjaga ditangguhkan).
func redup(lama := 1.6) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_redup", 1.0, lama)
	await tw.finished
