# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# ALYA sebagai pendamping: mengikuti Aksa (berjalan, melompat naik, turun dari tepian), bisa berkomentar lewat gelembung.
# Sprite memakai alya-right.png buatan tim (arah kiri = flip).
# SLOT TIM: kalau SpriteFrames Alya punya animasi "lompat", animasi itu dipakai saat di udara.
#           Selama belum ada, dipakai frame jalan pertama yang ditahan.
extends CharacterBody2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")

@export var jarak_ikut := 46.0          # jarak di belakang Aksa
@export var kecepatan_jalan := 115.0
@export var kecepatan_lari := 210.0
@export var lompatan := -560.0           # sama kuat dengan lompatan Aksa
@export var jarak_teleport := 420.0      # tertinggal sejauh ini -> menyusul (memudar lalu muncul)
@export var batas_tersangkut := 1.4      # detik tidak bisa mendekat -> menyusul

var _pemain: CharacterBody2D
var _arah_pemain := 1.0
var _bicara := false
var _lompat_ke := 0                       # jumlah lompatan sejak menyentuh tanah (maks 2)
var _tersangkut := 0.0
var _jeda_susul := 0.0
var _jarak_sebelum := 0.0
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
	_jeda_susul = maxf(_jeda_susul - delta, 0.0)
	if absf(_pemain.velocity.x) > 5.0:
		_arah_pemain = signf(_pemain.velocity.x)
	var kaki := _kaki_pemain()
	var target_x := kaki.x - jarak_ikut * _arah_pemain
	var selisih := target_x - global_position.x
	var beda_tinggi := global_position.y - kaki.y      # > 0 : Aksa lebih tinggi
	var jarak := global_position.distance_to(kaki)

	# terlalu jauh (mis. setelah sinematik/pindah ruangan) -> menyusul
	if jarak > jarak_teleport and _jeda_susul <= 0.0:
		_susul()
		return

	if is_on_floor():
		_lompat_ke = 0
	else:
		velocity.y += gravitasi * delta

	# berjalan: zona diam 14 px supaya tidak bolak-balik
	var cepat := kecepatan_lari if absf(selisih) > 140.0 else kecepatan_jalan
	if absf(selisih) > 14.0 and not _bicara:
		velocity.x = move_toward(velocity.x, signf(selisih) * cepat, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	# melompat: Aksa lebih tinggi & dekat, atau Alya terbentur dinding/anak tangga
	var perlu_naik := beda_tinggi > 40.0 and absf(kaki.x - global_position.x) < 150.0 and _pemain.is_on_floor()
	var terbentur := is_on_wall() and absf(selisih) > 14.0
	if not _bicara and (perlu_naik or terbentur):
		if is_on_floor():
			velocity.y = lompatan
			_lompat_ke = 1
		elif _lompat_ke == 1 and velocity.y > -60.0 and beda_tinggi > 0.0:
			velocity.y = lompatan * 0.9     # lompatan kedua di puncak
			_lompat_ke = 2

	move_and_slide()

	# tersangkut: jarak tidak berkurang sementara Aksa berbeda lantai -> menyusul
	var berbeda_lantai := absf(beda_tinggi) > 40.0
	if berbeda_lantai and jarak >= _jarak_sebelum - 0.5 and _pemain.is_on_floor():
		_tersangkut += delta
	else:
		_tersangkut = 0.0
	_jarak_sebelum = jarak
	if _tersangkut > batas_tersangkut and _jeda_susul <= 0.0:
		_susul()
		return
	_animasi()

func _animasi() -> void:
	if not is_on_floor():
		if sprite.sprite_frames.has_animation("lompat"):
			if sprite.animation != "lompat":
				sprite.play("lompat")
		else:
			sprite.stop()
			sprite.frame = 1
		if absf(velocity.x) > 8.0:
			sprite.flip_h = velocity.x < 0.0
		return
	if absf(velocity.x) > 8.0:
		sprite.flip_h = velocity.x < 0.0
		sprite.speed_scale = 1.6 if absf(velocity.x) > kecepatan_jalan + 10.0 else 1.0
		if sprite.animation != "jalan" or not sprite.is_playing():
			sprite.play("jalan")
	else:
		sprite.flip_h = (_pemain.global_position.x < global_position.x) if _pemain else sprite.flip_h
		sprite.stop()
		sprite.frame = 0

## Menyusul Aksa: muncul tepat di belakangnya di lantai yang sama (memudar masuk), dengan jeda supaya tidak berulang.
func _susul() -> void:
	var kaki := _kaki_pemain()
	var x := kaki.x - jarak_ikut * _arah_pemain
	# kalau tempat di belakang Aksa bukan lantai (tepi platform sempit), muncul di posisi Aksa
	var ruang := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, kaki.y - 20.0), Vector2(x, kaki.y + 24.0))
	q.exclude = [get_rid(), _pemain.get_rid()]
	if ruang.intersect_ray(q).is_empty():
		x = kaki.x
	global_position = Vector2(x, kaki.y - 22.0)
	velocity = Vector2.ZERO
	_tersangkut = 0.0
	_jeda_susul = 1.0
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)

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
