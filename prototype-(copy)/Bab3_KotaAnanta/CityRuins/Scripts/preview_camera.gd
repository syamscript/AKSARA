# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends Camera2D
## Free-fly camera for previewing the level without the player.
## Arrows / WASD = pan, Shift = faster, Q/E = zoom out/in, 1-5 = jump to an area.

@export var speed: float = 420.0

var _level: Node


func _ready() -> void:
	_level = get_parent().get_child(0)
	if _level and _level.has_method("apply_camera_limits"):
		_level.apply_camera_limits(self)
		global_position = _level.get_spawn_position()
	make_current()


func _process(delta: float) -> void:
	var v := Vector2(
		Input.get_axis("ui_left", "ui_right") + float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		Input.get_axis("ui_up", "ui_down") + float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	var s := speed * (3.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
	global_position += v.limit_length(1.0) * s * delta / zoom.x
	if Input.is_physical_key_pressed(KEY_Q):
		zoom = (zoom * (1.0 - delta)).clamp(Vector2(0.25, 0.25), Vector2(2, 2))
	if Input.is_physical_key_pressed(KEY_E):
		zoom = (zoom * (1.0 + delta)).clamp(Vector2(0.25, 0.25), Vector2(2, 2))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and _level:
		var idx: int = event.physical_keycode - KEY_1
		var areas := _level.get_node_or_null("Areas")
		if areas and idx >= 0 and idx < areas.get_child_count():
			global_position = Vector2(areas.get_child(idx).position.x + 288, 30 * 32)
