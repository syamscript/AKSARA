# Bayi berselimut cahaya (Prolog Adegan 1-2). BENTUK SEDERHANA digambar script: buntalan kain + cahaya + tangan mungil
# yang bisa berpendar emas. SLOT TIM: sprite bayi.
extends Node2D

const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")

var _cahaya: PointLight2D
var _tangan: Polygon2D
var _t := 0.0
var menangis := false

func _ready() -> void:
	var kain := Polygon2D.new()
	kain.polygon = PackedVector2Array([Vector2(-8, 0), Vector2(-9, -5), Vector2(-5, -9), Vector2(4, -9), Vector2(9, -5), Vector2(8, 0), Vector2(0, 2)])
	kain.color = Color(0.85, 0.9, 0.95)
	add_child(kain)
	var wajah := Polygon2D.new()
	wajah.polygon = PackedVector2Array([Vector2(3, -8), Vector2(7, -7), Vector2(7, -3), Vector2(3, -3)])
	wajah.color = Color(0.85, 0.65, 0.5)
	add_child(wajah)
	_tangan = Polygon2D.new()
	_tangan.polygon = PackedVector2Array([Vector2(8, -6), Vector2(12, -7), Vector2(12, -4), Vector2(8, -4)])
	_tangan.color = Color(0.85, 0.65, 0.5)
	add_child(_tangan)
	_cahaya = PointLight2D.new()
	_cahaya.texture = TEX_CAHAYA
	_cahaya.color = Color(0.6, 0.95, 1.0)
	_cahaya.energy = 0.6
	_cahaya.texture_scale = 0.5
	_cahaya.position = Vector2(0, -5)
	add_child(_cahaya)

func _process(delta: float) -> void:
	_t += delta
	if menangis:
		position.y += sin(_t * 18.0) * 0.15

## Tangan mungil terulur, telapak berpendar emas.
func pendar_emas() -> void:
	_tangan.color = Color(1.0, 0.85, 0.35)
	var c := PointLight2D.new()
	c.texture = TEX_CAHAYA
	c.color = Color(1.0, 0.8, 0.3)
	c.energy = 0.0
	c.texture_scale = 0.6
	c.position = Vector2(12, -6)
	add_child(c)
	create_tween().tween_property(c, "energy", 1.6, 0.8)
