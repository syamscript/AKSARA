# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends TileMapLayer
## Fake walls: drawn like solid ground but without collision.
## When the player stands inside one, the layer fades so the hidden path is revealed.

@export var hidden_alpha: float = 0.25
@export var fade_time: float = 0.25

var _player: Node2D
var _revealed := false


func _ready() -> void:
	collision_enabled = false


func _physics_process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = _find_player()
		if _player == null:
			return
	var cell := local_to_map(to_local(_player.global_position + Vector2(0, -8)))
	var inside := get_cell_source_id(cell) != -1
	if inside != _revealed:
		_revealed = inside
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", hidden_alpha if inside else 1.0, fade_time)


func _find_player() -> Node2D:
	var g := get_tree().get_nodes_in_group("player")
	if g.size() > 0:
		return g[0] as Node2D
	return _find_body(get_tree().current_scene)


func _find_body(n: Node) -> Node2D:
	if n == null:
		return null
	if n is CharacterBody2D:
		return n
	for c in n.get_children():
		var r := _find_body(c)
		if r:
			return r
	return null
