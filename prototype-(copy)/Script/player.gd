extends CharacterBody2D


const SPEED = 120.0
const RUN_SPEED = 200.0
const DOUBLE_TAP_TIME = 0.3
const JUMP_VELOCITY = -550.0
const MAX_JUMPS = 2

# Suara gerakan
const SFX_DIR := "res://SFX/Player/"
const WALK_STEP_INTERVAL := 0.38
const RUN_STEP_INTERVAL := 0.27
const FIRST_STEP_DELAY := 0.1
const LAND_MIN_SPEED := 150.0
const LAND_HEAVY_SPEED := 800.0

@onready var player_ui: AnimatedSprite2D = $Aksa

var jump_count := 0
var facing := "walk_R"
var is_running := false
var last_tap_time := 0.0
var last_tap_direction := 0.0
var step_timer := FIRST_STEP_DELAY

var sfx_step: AudioStreamPlayer
var sfx_jump: AudioStreamPlayer
var sfx_double_jump: AudioStreamPlayer
var sfx_land: AudioStreamPlayer
var sfx_land_heavy: AudioStreamPlayer

func _ready() -> void:
	add_to_group("player")
	sfx_step = _make_sfx(["footstep_concrete_01", "footstep_concrete_02", "footstep_concrete_03", "footstep_concrete_04", "footstep_concrete_05"], -10.0)
	sfx_jump = _make_sfx(["jump_01", "jump_02"], -10.0)
	sfx_double_jump = _make_sfx(["double_jump"], -10.0)
	sfx_land = _make_sfx(["land_01", "land_02", "land_03"], -8.0)
	sfx_land_heavy = _make_sfx(["land_heavy_01", "land_heavy_02"], -6.0)

# Buat pemutar suara; kalau lebih dari satu file, dipilih acak tiap diputar.
func _make_sfx(names: Array, volume_db: float) -> AudioStreamPlayer:
	var randomizer := AudioStreamRandomizer.new()
	for sound_name in names:
		randomizer.add_stream(-1, load(SFX_DIR + sound_name + ".wav"))
	var audio := AudioStreamPlayer.new()
	audio.stream = randomizer
	audio.volume_db = volume_db
	add_child(audio)
	return audio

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
		if jump_count == 0:
			sfx_jump.play()
		else:
			sfx_double_jump.play()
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

	var was_on_floor := is_on_floor()
	var fall_speed := velocity.y

	move_and_slide()

	# Suara mendarat: baru menyentuh lantai setelah jatuh cukup cepat.
	if not was_on_floor and is_on_floor() and fall_speed > LAND_MIN_SPEED:
		if fall_speed > LAND_HEAVY_SPEED:
			sfx_land_heavy.play()
		else:
			sfx_land.play()

	# Suara langkah: hanya saat di lantai dan benar-benar bergerak.
	if is_on_floor() and direction != 0 and absf(get_real_velocity().x) > 10.0:
		step_timer -= delta
		if step_timer <= 0.0:
			sfx_step.play()
			step_timer = RUN_STEP_INTERVAL if is_running or shift_running else WALK_STEP_INTERVAL
	else:
		step_timer = FIRST_STEP_DELAY
