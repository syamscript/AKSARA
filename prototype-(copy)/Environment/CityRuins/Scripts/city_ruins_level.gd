extends Node2D
## Root of the Abandoned City Ruins chapter level.
## Gives other nodes (player camera, game manager) the level bounds and spawn point.

const TILE := 32

@export var level_size_tiles: Vector2i = Vector2i(300, 46)

func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	player.global_position = get_spawn_position()
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam:
		apply_camera_limits(cam)

## Level rectangle in pixels, for Camera2D limits.
func get_bounds() -> Rect2i:
	return Rect2i(Vector2i.ZERO, level_size_tiles * TILE)


func get_spawn_position() -> Vector2:
	var m := get_node_or_null("Markers/PlayerSpawn") as Marker2D
	return m.global_position if m else Vector2(128, 900)


## Call this from the player (or game manager) to clamp a Camera2D to the level.
func apply_camera_limits(cam: Camera2D) -> void:
	var b := get_bounds()
	cam.limit_left = b.position.x
	cam.limit_top = b.position.y
	cam.limit_right = b.end.x
	cam.limit_bottom = b.end.y
