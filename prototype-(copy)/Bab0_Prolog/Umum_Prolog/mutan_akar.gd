# Mutan Prolog: tubuh manusia yang ditumbuhi akar dan serat cahaya (naskah Adegan 4). TANPA pertarungan:
# mutan hanya berjalan, berpatroli, menerjang (visual), atau terjungkal oleh tembakan Aron.
# Gambar: `frames_tim` = BOT TERINFEKSI (keputusan tim 6 Des 2026, menggantikan "tubuh manusia"): baris penjaga bot dari
# lembar NPC tim diwarnai ulang toska/karat (Umum_Prolog/Gambar/Mutan/, alat_bantu/buat_mutan_robot_prolog.py),
# ditambah cahaya serat & mata merah (PointLight2D), tanpa garis akar. Tanpa frames_tim: siluet "The Guard" (knekko, CC0) + garis akar.
# Patroli: atur x_kiri/x_kanan lalu `aktif = true`. Kerucut pandang merah tipis menunjukkan arah lihat.
extends Node2D

const FRAME_DIAM := preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_diam.png")
const FRAME_JALAN := [
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_4.png"),
]
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")
const BUNYI_RAUNG := preload("res://SFX/UI/glitch_01.wav")

@export var x_kiri := 0.0
@export var x_kanan := 100.0
@export var kecepatan := 38.0
@export var jeda_ujung := 1.4
@export var jarak_lihat := 110.0
@export var pincang := false
@export var frames_tim: SpriteFrames
@export var skala_tim := 1.0           # bot tim: sel 64x64, sudah setinggi Aksa

var aktif := false
var arah := -1.0
var sprite: AnimatedSprite2D
var _jeda := 0.0
var _t := 0.0
var _akar: Array[Line2D] = []
var _serat: PointLight2D
var _mata: PointLight2D
var _kerucut: Polygon2D
var _skala := Vector2(1.2, 1.2)

func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames_tim if frames_tim else _buat_frames()
	sprite.offset = Vector2(0, -27)
	if frames_tim:
		sprite.offset = Vector2(0, -frames_tim.get_frame_texture("diam", 0).get_height() / 2.0)   # kaki di dasar sel
		_skala = Vector2(skala_tim, skala_tim)
	sprite.scale = _skala
	sprite.modulate = Color(0.55, 0.62, 0.6) if frames_tim == null else Color.WHITE
	sprite.play("diam")
	add_child(sprite)
	for i in (0 if frames_tim else 3):          # sprite bot: tanpa garis akar (keputusan tim), cukup cahaya serat
		var l := Line2D.new()
		l.width = 2.0 - i * 0.4
		l.default_color = Color(0.25, 0.85, 0.7, 0.9)
		l.z_index = 1
		add_child(l)
		_akar.append(l)
	_serat = PointLight2D.new()
	_serat.texture = TEX_CAHAYA
	_serat.texture_scale = 0.5
	_serat.color = Color(0.35, 1.0, 0.8)
	_serat.energy = 0.6
	_serat.position = Vector2(0, -34)
	add_child(_serat)
	_mata = PointLight2D.new()
	_mata.texture = TEX_CAHAYA
	_mata.texture_scale = 0.22
	_mata.color = Color(1.0, 0.35, 0.25)
	_mata.energy = 0.8
	_mata.position = Vector2(5, -55)
	add_child(_mata)
	_kerucut = Polygon2D.new()
	_kerucut.polygon = PackedVector2Array([Vector2(8, -52), Vector2(jarak_lihat, -66), Vector2(jarak_lihat, 0), Vector2(8, 0)])
	_kerucut.vertex_colors = PackedColorArray([Color(1, 0.3, 0.2, 0.22), Color(1, 0.3, 0.2, 0.0), Color(1, 0.3, 0.2, 0.0), Color(1, 0.3, 0.2, 0.22)])
	_kerucut.z_index = -1
	_kerucut.visible = false
	add_child(_kerucut)
	hadap(arah)

func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("jalan")
	sf.set_animation_speed("jalan", 4.0 if pincang else 6.0)
	for f in FRAME_JALAN:
		sf.add_frame("jalan", f)
	sf.add_animation("diam")
	sf.add_frame("diam", FRAME_DIAM)
	return sf

func hadap(a: float) -> void:
	if a != 0.0:
		arah = signf(a)
	sprite.flip_h = arah < 0.0
	_mata.position.x = 5.0 * arah
	_kerucut.scale.x = arah

func _process(delta: float) -> void:
	_t += delta
	_gerak_akar()
	_serat.energy = 0.45 + 0.25 * absf(sin(_t * 3.0))
	if pincang and sprite.animation == "jalan":
		sprite.rotation = 0.08 * sin(_t * 5.0)
	_kerucut.visible = aktif
	if not aktif:
		return
	if _jeda > 0.0:
		_jeda -= delta
		sprite.play("diam")
		_kerucut.modulate.a = 0.5 + 0.5 * absf(sin(_t * 6.0))
		if _jeda <= 0.0:
			hadap(-arah)
		return
	_kerucut.modulate.a = 1.0
	sprite.play("jalan")
	position.x += arah * kecepatan * delta
	if (arah > 0.0 and position.x >= x_kanan) or (arah < 0.0 and position.x <= x_kiri):
		position.x = clampf(position.x, x_kiri, x_kanan)
		_jeda = jeda_ujung

func _gerak_akar() -> void:
	# akar menjalar dari bahu & punggung, bergoyang pelan
	for i in _akar.size():
		var l := _akar[i]
		l.clear_points()
		var asal := Vector2((-4.0 + i * 3.0) * arah, -46.0 + i * 8.0)
		var ujung := Vector2((-16.0 - i * 6.0) * arah, -60.0 + i * 22.0)
		for k in 5:
			var t := k / 4.0
			var p := asal.lerp(ujung, t)
			p.x += sin(_t * 2.0 + i + t * 3.0) * 2.0 * t
			l.add_point(p)

## Apakah kaki Aksa terlihat? (tersembunyi di ceruk = tidak)
func melihat(kaki: Vector2, tersembunyi: bool) -> bool:
	if tersembunyi or not visible:
		return false
	var dy := absf(kaki.y - global_position.y)
	var dx := kaki.x - global_position.x
	if absf(dx) < 16.0 and dy < 30.0:
		return true
	if dy > 40.0:
		return false
	var depan := dx * arah
	return depan > 0.0 and depan < jarak_lihat

## Berjalan ke x (dunia). Bisa di-await.
func jalan_ke(x: float, v := -1.0) -> void:
	var cepat := kecepatan if v <= 0.0 else v
	var jarak := x - global_position.x
	if absf(jarak) < 1.0:
		return
	hadap(signf(jarak))
	sprite.play("jalan")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x, absf(jarak) / cepat)
	await tw.finished
	sprite.play("diam")

## Raungan + mata menyala (melihat Aksa).
func raung() -> void:
	_mata.energy = 2.6
	sprite.play("diam")
	var p := AudioStreamPlayer2D.new()
	p.stream = BUNYI_RAUNG
	p.volume_db = -4.0
	p.pitch_scale = 0.6
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	var tw := create_tween()
	tw.tween_property(sprite, "scale", _skala * Vector2(1.08, 0.93), 0.1)
	tw.tween_property(sprite, "scale", _skala, 0.2)

## Menerjang ke arah x sejauh `jarak` (visual saja).
func terjang(jarak := 60.0, lama := 0.35) -> void:
	sprite.play("serang" if sprite.sprite_frames.has_animation("serang") else "jalan")
	var tw := create_tween()
	tw.tween_property(self, "position:x", position.x + jarak * arah, lama).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	sprite.play("diam")

## Terkena tembakan energi: terjungkal lalu memudar.
func terjungkal() -> void:
	aktif = false
	var tw := create_tween()
	tw.tween_property(self, "position:x", position.x - 18.0 * arah, 0.2)
	if sprite.sprite_frames.has_animation("tumbang"):
		sprite.rotation = 0.0
		sprite.play("tumbang")                            # animasi jatuh dari sprite
		tw.tween_interval(0.5)
	else:
		tw.parallel().tween_property(sprite, "rotation", -1.4 * arah, 0.3).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(sprite, "position:y", 12.0, 0.3)
	tw.tween_interval(0.8)
	tw.tween_property(self, "modulate:a", 0.0, 0.8)
	tw.tween_callback(func() -> void: visible = false)
	await tw.finished

func padam(lama := 0.6) -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, lama)
	tw.tween_callback(func() -> void: visible = false)
	await tw.finished
