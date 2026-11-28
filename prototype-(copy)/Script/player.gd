extends CharacterBody2D


const SPEED = 120.0
const RUN_SPEED = 200.0
const DOUBLE_TAP_TIME = 0.3
const JUMP_VELOCITY = -550.0
const MAX_JUMPS = 2

@onready var player_ui: AnimatedSprite2D = $Aksa

var jump_count := 0
var facing := "walk_R"
var is_running := false
var last_tap_time := 0.0
var last_tap_direction := 0.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	
	# Reset jumlah lompatan saat menyentuh lantai.
	if is_on_floor():
		jump_count = 0
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		#player_ui.animation = "jump"

	# Handle jump (termasuk double jump).
	if Input.is_action_just_pressed("lompat") and jump_count < MAX_JUMPS:
		velocity.y = JUMP_VELOCITY
		jump_count += 1

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("kiri", "kanan")
	
	# Handle double tap untuk lari.
	if Input.is_action_just_pressed("kiri") or Input.is_action_just_pressed("kanan"):
		var current_time := Time.get_ticks_msec() / 500.0

		is_running = direction == last_tap_direction and current_time - last_tap_time <= DOUBLE_TAP_TIME
		last_tap_time = current_time
		last_tap_direction = direction
		
	if direction == 0:
		is_running = false
	
	var shift_running := Input.is_action_pressed("lari") and direction != 0
	
	var current_speed := RUN_SPEED if is_running or shift_running else SPEED
	
	if direction < 0:
		facing = "walk_L"
		player_ui.flip_h = false
		player_ui.play("walk_L")
		player_ui.speed_scale = 1.3 if is_running or shift_running else 1.0
		velocity.x = direction * current_speed
	elif direction > 0:
		facing = "walk_R"
		player_ui.flip_h = false
		player_ui.play("walk_R")
		player_ui.speed_scale = 1.3 if is_running or shift_running else 1.0
		velocity.x = direction * current_speed
	else:
		player_ui.flip_h = facing == "walk_L"
		player_ui.play("idle")
		player_ui.speed_scale = 1.0
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
