# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# ALYA sebagai pendamping: berjalan mengikuti Aksa di tanah, bisa berkomentar lewat gelembung teks.
# Sprite memakai alya-right.png buatan tim (arah kiri = flip).
extends CharacterBody2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")

@export var jarak_ikut := 46.0          # jarak di belakang Aksa
@export var kecepatan_jalan := 115.0
@export var kecepatan_lari := 210.0
@export var jarak_teleport := 420.0      # kalau tertinggal terlalu jauh (misal Aksa naik platform), Alya menyusul

var _pemain: CharacterBody2D
var _arah_pemain := 1.0
var _bicara := false
var gravitasi: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("alya")

func _kaki_pemain() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

func _physics_process(delta: float) -> void:
	if _pemain == null or not is_instance_valid(_pemain):
		var scene := get_tree().current_scene
		_pemain = scene.find_child("Player", true, false) if scene else null
		if _pemain == null:
			return
		_susul()
	if absf(_pemain.velocity.x) > 5.0:
		_arah_pemain = signf(_pemain.velocity.x)
	var kaki := _kaki_pemain()
	var target_x := kaki.x - jarak_ikut * _arah_pemain
	var selisih := target_x - global_position.x
	if global_position.distance_to(kaki) > jarak_teleport or (kaki.y < global_position.y - 120.0 and _pemain.is_on_floor()):
		_susul()
		return
	if not is_on_floor():
		velocity.y += gravitasi * delta
	var cepat := kecepatan_lari if absf(selisih) > 140.0 else kecepatan_jalan
	if absf(selisih) > 10.0 and not _bicara:
		velocity.x = move_toward(velocity.x, signf(selisih) * cepat, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	move_and_slide()
	_animasi()

func _animasi() -> void:
	if absf(velocity.x) > 8.0:
		sprite.flip_h = velocity.x < 0.0
		sprite.speed_scale = 1.6 if absf(velocity.x) > kecepatan_jalan + 10.0 else 1.0
		if not sprite.is_playing():
			sprite.play("jalan")
	else:
		sprite.flip_h = (_pemain.global_position.x < global_position.x) if _pemain else sprite.flip_h
		sprite.stop()
		sprite.frame = 0

func _susul() -> void:
	var kaki := _kaki_pemain()
	global_position = Vector2(kaki.x - jarak_ikut * _arah_pemain, kaki.y - 22.0)
	velocity = Vector2.ZERO

## Alya berbicara. Bisa di-await: `await alya.bicara("...")`
func bicara(teks: String, durasi := 2.8) -> void:
	_bicara = true
	var g = Gelembung.tampil(get_parent(), global_position + Vector2(0, -34), "ALYA", teks, durasi, Color(0.98, 0.62, 0.55), "bubble")
	while is_instance_valid(g):
		g.titik = global_position + Vector2(0, -34)
		await (Engine.get_main_loop() as SceneTree).process_frame
	_bicara = false

func sedang_bicara() -> bool:
	return _bicara
