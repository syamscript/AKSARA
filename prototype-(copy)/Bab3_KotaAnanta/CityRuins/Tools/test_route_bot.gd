# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends SceneTree
# Bot test: a body with the player's physics (gravity 2300, jump -550 + double jump, speed 120)
# walks right from PlayerSpawn and jumps whenever blocked. Reports progress per area.

var bot: CharacterBody2D
var jumps := 0
var lvl: Node2D
var t := 0.0
var best_x := 0.0
var stuck := 0.0

func _initialize() -> void:
	lvl = (load("res://Scene/city_ruins_level.tscn") as PackedScene).instantiate()
	root.add_child(lvl)
	# main-route test: treat fake walls as solid so the bot ignores secrets
	lvl.get_node("SecretWalls").set_script(null)
	lvl.get_node("SecretWalls").collision_enabled = true
	bot = CharacterBody2D.new()
	var cs := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 9; cap.height = 34
	cs.shape = cap
	cs.position = Vector2(0, -17)
	bot.add_child(cs)
	bot.add_to_group("player")
	root.add_child(bot)
	bot.global_position = lvl.get_spawn_position()
	var ce := lvl.get_node_or_null("ChapterEnd")
	if ce:
		ce.chapter_finished.connect(func(): print("REACHED CHAPTER END at t=%.1f" % t); quit())

func _physics_process(delta: float) -> bool:
	t += delta
	if bot.is_on_floor():
		jumps = 0
	else:
		bot.velocity.y += 2300.0 * delta
	bot.velocity.x = 120.0
	if bot.is_on_wall() and jumps < 2 and (bot.is_on_floor() or bot.velocity.y > -50):
		bot.velocity.y = -550.0
		jumps += 1
	bot.move_and_slide()
	if bot.global_position.x > best_x + 4:
		best_x = bot.global_position.x; stuck = 0
	else:
		stuck += delta
	if int(t * 60) % 600 == 0:
		print("t=%.0f x=%d y=%d tile=(%d,%d)" % [t, bot.global_position.x, bot.global_position.y, bot.global_position.x / 32, bot.global_position.y / 32])
	if bot.global_position.x >= 9376.0:
		print("REACHED CHAPTER END at t=%.1f" % t)
		quit()
	if stuck > 6.0 or t > 200 or bot.global_position.y > 46 * 32:
		print("STOPPED at tile (%d,%d) t=%.1f" % [bot.global_position.x / 32, bot.global_position.y / 32, t])
		quit()
	return false
