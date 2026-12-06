# Tokoh Prolog (Aron, Dr. Sagara, penjaga bot). Sprite tim: `frames_tim` (animasi "diam" & "jalan", sel 64x64, kaki di dasar
# sel, menghadap kanan) dari lembar NPC buatan tim (Umum_Prolog/Gambar/Tokoh/npc_tim.png, alat_bantu/buat_tokoh_prolog.py).
# Tanpa frames_tim: SILUET SEMENTARA warga "Echo" Warped City 2 (ansimuz, CC0), digelapkan.
# Dipakai Percakapan.putar sebagai `sumber` (meta "kepala", "warna", "gaya" diisi di scene).
extends Node2D

const FRAME := [
	preload("res://Bab3_KotaAnanta/GedungHunian/echo_1.png"), preload("res://Bab3_KotaAnanta/GedungHunian/echo_2.png"),
	preload("res://Bab3_KotaAnanta/GedungHunian/echo_3.png"), preload("res://Bab3_KotaAnanta/GedungHunian/echo_4.png"),
]
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")
const BUNYI_TEMBAK := [preload("res://SFX/Combat/enemy_shot_01.wav"), preload("res://SFX/Combat/enemy_shot_02.wav")]

@export var nomor := 1                       # 1..4: pose Echo yang dipakai sebagai siluet
@export var warna := Color(0.14, 0.13, 0.16)
@export var senjata := false                 # senapan energi (Aron)
@export var frames_tim: SpriteFrames
@export var warna_tembakan := Color(1.0, 0.62, 0.22)   # oranye: beda dari mutan bot toska; penjaga bot = merah (mata merah)

var sprite: AnimatedSprite2D
var _laras: Line2D
var arah := -1.0

func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames_tim if frames_tim else _buat_frames()
	sprite.offset = Vector2(0, -40) if frames_tim == null else Vector2(0, -32)
	sprite.modulate = warna if frames_tim == null else Color.WHITE
	sprite.play("diam")
	add_child(sprite)
	# garis tepi tipis supaya siluet terbaca di latar gelap (BENTUK SEDERHANA)
	var tepi := PointLight2D.new()
	tepi.texture = TEX_CAHAYA
	tepi.texture_scale = 0.45
	tepi.energy = 0.35
	tepi.color = Color(1.0, 0.75, 0.55)
	tepi.position = Vector2(0, -36)
	add_child(tepi)
	if senjata and frames_tim == null:         # sprite tim sudah menggambar senjatanya
		_laras = Line2D.new()
		_laras.points = PackedVector2Array([Vector2(0, 0), Vector2(16, -1)])
		_laras.width = 3.0
		_laras.default_color = Color(0.18, 0.18, 0.2)
		_laras.position = Vector2(4, -38)
		add_child(_laras)
	hadap(arah)

func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("diam")
	sf.set_animation_speed("diam", 3.0)
	var f: Texture2D = FRAME[clampi(nomor, 1, 4) - 1]
	sf.add_frame("diam", f)
	sf.add_animation("jalan")
	sf.set_animation_speed("jalan", 8.0)
	for t in FRAME:
		sf.add_frame("jalan", t)
	return sf

func hadap(a: float) -> void:
	arah = signf(a) if a != 0.0 else arah
	sprite.flip_h = arah < 0.0
	if _laras:
		_laras.scale.x = arah
		_laras.position.x = 4.0 * arah

## Berjalan/berlari ke x (dunia). Bisa di-await.
func jalan_ke(x: float, kecepatan := 110.0) -> void:
	var jarak := x - global_position.x
	if absf(jarak) < 1.0:
		return
	hadap(signf(jarak))
	sprite.play("jalan")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x, absf(jarak) / kecepatan)
	await tw.finished
	sprite.play("diam")

## Tembakan energi ke titik dunia (garis cahaya singkat + bunyi). Tanpa HP: hanya visual.
func tembak(sasaran: Vector2) -> void:
	hadap(signf(sasaran.x - global_position.x))
	var asal := global_position + (Vector2(14.0 * arah, -24) if frames_tim else Vector2(20.0 * arah, -39))   # sprite tim: tangan
	var bolt := Line2D.new()
	bolt.points = PackedVector2Array([asal, sasaran])
	bolt.width = 3.0
	bolt.default_color = warna_tembakan
	bolt.top_level = true
	bolt.z_index = 10
	add_child(bolt)
	var inti := Line2D.new()                         # inti terang di tengah sinar
	inti.points = bolt.points
	inti.width = 1.0
	inti.default_color = warna_tembakan.lerp(Color(1, 1, 0.9), 0.7)
	bolt.add_child(inti)
	var cahaya := PointLight2D.new()
	cahaya.texture = TEX_CAHAYA
	cahaya.color = warna_tembakan
	cahaya.energy = 1.4
	cahaya.texture_scale = 0.8
	cahaya.top_level = true
	cahaya.global_position = asal
	add_child(cahaya)
	var p := AudioStreamPlayer.new()
	p.stream = BUNYI_TEMBAK.pick_random()
	p.volume_db = -6.0
	add_child(p)
	p.play()
	var tw := create_tween()
	tw.tween_property(bolt, "modulate:a", 0.0, 0.25)
	tw.parallel().tween_property(cahaya, "energy", 0.0, 0.25)
	tw.tween_callback(bolt.queue_free)
	tw.tween_callback(cahaya.queue_free)
	tw.tween_interval(0.6)
	tw.tween_callback(p.queue_free)
