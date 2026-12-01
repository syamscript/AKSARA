# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Latar depan parallax (siluet kota, z 20) disembunyikan saat Aksa berada di dalam ruangan/bawah tanah,
# supaya siluet luar tidak terlihat "menembus" lorong, gedung, dan aula bawah tanah.
extends Node

@export var lapisan: NodePath = ^"../Parallax/ForegroundParallax"
## Area dalam ruangan (piksel dunia): x, y, lebar, tinggi
@export var area_dalam: Array[Rect2] = [
	Rect2(32, 1030, 1730, 220),      # lorong kanal kering + ruang gerbang
	Rect2(3072, 1030, 512, 220),     # ruang bawah jalan
	Rect2(4288, 280, 1830, 820),     # gedung hunian
	Rect2(8300, 740, 1240, 620),     # aula bawah tanah (Adegan 4)
]
@export var lama_pudar := 0.4

var _target: CanvasItem
var _di_dalam := false
var _pemain: Node2D

func _ready() -> void:
	_target = get_node_or_null(lapisan) as CanvasItem

func _process(_delta: float) -> void:
	if _target == null:
		return
	if _pemain == null or not is_instance_valid(_pemain):
		_pemain = get_tree().get_first_node_in_group("player") as Node2D
		if _pemain == null:
			return
	var p := _pemain.global_position
	var dalam := false
	for r in area_dalam:
		if r.has_point(p):
			dalam = true
			break
	if dalam != _di_dalam:
		_di_dalam = dalam
		create_tween().tween_property(_target, "modulate:a", 0.0 if dalam else 1.0, lama_pudar)
