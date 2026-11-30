# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Mutan Kota untuk bagian MENYELINAP Adegan 4 (proyek tanpa pertarungan, revisi dosen).
# Mutan berpatroli bolak-balik di satu lantai, berhenti di ujung lalu berbalik.
# Mutan hanya "melihat" ke arah hadapnya (jarak_lihat). Aksa yang bersembunyi di balik pipa tidak terlihat.
# Jangkauan pandang ditampilkan sebagai kerucut merah tipis (BENTUK SEDERHANA digambar script) agar mudah dibaca pemain.
# pancing(x): mutan berjalan ke arah suara (sirene) lalu menghilang ke kabut.
# Gambar sementara: siluet dari "The Guard" (knekko, CC0). Sprite Mutan Kota dari tim tinggal mengganti
# FRAME_JALAN / FRAME_DIAM (atau isi properti `frames_tim`).
extends Node2D

const FRAME_DIAM := preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_diam.png")
const FRAME_JALAN := [
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_4.png"),
]
const TEX_PELAT := preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/pelat_logam.png")
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")

## 0 = berpelat logam (pelindung pekerja), 1 = kabel dari punggung, 2 = bungkuk
@export_enum("pelat", "kabel", "bungkuk") var varian := 0
@export var x_kiri := 0.0
@export var x_kanan := 100.0
@export var kecepatan := 30.0
@export var jeda_ujung := 1.6
@export var jarak_lihat := 100.0
@export var frames_tim: SpriteFrames          # isi dengan sprite Mutan Kota buatan tim (animasi "jalan" & "diam")

var aktif := false
var arah := 1.0
var _jeda := 0.0
var _awal := Vector2.ZERO
var _arah_awal := 1.0
var _t := 0.0
var sprite: AnimatedSprite2D
var _pelat: Sprite2D
var _kabel: Array[Line2D] = []
var _mata: PointLight2D
var _kerucut: Polygon2D
var _dipancing := false

func _ready() -> void:
	add_to_group("musuh")
	_awal = position
	_arah_awal = arah
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames_tim if frames_tim else _buat_frames()
	sprite.offset = Vector2(0, -27)
	sprite.play("diam")
	add_child(sprite)
	if varian == 0:
		_pelat = Sprite2D.new()
		_pelat.texture = TEX_PELAT
		_pelat.position = Vector2(2, -30)
		add_child(_pelat)
	elif varian == 1:
		# kabel = Line2D (BENTUK SEDERHANA digambar script)
		for i in 3:
			var l := Line2D.new()
			l.width = 1.5
			l.default_color = Color(0.1, 0.12, 0.15)
			add_child(l)
			_kabel.append(l)
	else:
		sprite.scale = Vector2(1.08, 0.9)
		sprite.rotation = 0.12
	_mata = PointLight2D.new()
	_mata.texture = TEX_CAHAYA
	_mata.texture_scale = 0.25
	_mata.color = Color(1.0, 0.35, 0.25)
	_mata.energy = 0.7
	_mata.position = Vector2(4, -45)
	add_child(_mata)
	_kerucut = Polygon2D.new()
	_kerucut.polygon = PackedVector2Array([Vector2(6, -44), Vector2(jarak_lihat, -58), Vector2(jarak_lihat, 0), Vector2(6, 0)])
	_kerucut.vertex_colors = PackedColorArray([Color(1, 0.3, 0.2, 0.22), Color(1, 0.3, 0.2, 0.0), Color(1, 0.3, 0.2, 0.0), Color(1, 0.3, 0.2, 0.22)])
	_kerucut.z_index = -1
	_kerucut.visible = false
	add_child(_kerucut)
	_hadap()

func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.add_animation("jalan")
	sf.set_animation_speed("jalan", 6.0)
	for f in FRAME_JALAN:
		sf.add_frame("jalan", f)
	sf.add_animation("diam")
	sf.add_frame("diam", FRAME_DIAM)
	return sf

func atur_ulang() -> void:
	position = _awal
	arah = _arah_awal
	_jeda = 0.0
	_hadap()

func _hadap() -> void:
	sprite.flip_h = arah < 0.0
	if _pelat:
		_pelat.position.x = 2.0 * arah
	_mata.position.x = 4.0 * arah
	if _kerucut:
		_kerucut.scale.x = arah

func _process(delta: float) -> void:
	_t += delta
	_gerak_kabel()
	_kerucut.visible = aktif and not _dipancing
	if not aktif:
		return
	if _jeda > 0.0:
		_jeda -= delta
		sprite.play("diam")
		_mata.energy = 0.35 + 0.35 * absf(sin(_t * 6.0))     # tanda akan berbalik
		_kerucut.modulate.a = 0.5 + 0.5 * absf(sin(_t * 6.0))
		if _jeda <= 0.0:
			arah = -arah
			_hadap()
		return
	_mata.energy = 0.7
	_kerucut.modulate.a = 1.0
	sprite.play("jalan")
	position.x += arah * kecepatan * delta
	if (arah > 0.0 and position.x >= x_kanan) or (arah < 0.0 and position.x <= x_kiri):
		position.x = clampf(position.x, x_kiri, x_kanan)
		_jeda = jeda_ujung

## Apakah kaki Aksa (posisi dunia) terlihat oleh mutan ini?
func melihat(kaki: Vector2, tersembunyi: bool) -> bool:
	var dy := absf(kaki.y - global_position.y)
	var dx := kaki.x - global_position.x
	if absf(dx) < 14.0 and dy < 30.0:
		return true                      # bersentuhan
	if dy > 40.0 or tersembunyi:
		return false
	var depan := dx * arah
	return depan > 0.0 and depan < jarak_lihat

func kaget() -> void:
	_mata.energy = 2.5
	sprite.play("diam")
	var tw := create_tween()
	tw.tween_property(sprite, "position:x", 3.0 * arah, 0.08)
	tw.tween_property(sprite, "position:x", 0.0, 0.12)

func _gerak_kabel() -> void:
	# kabel menjulur dari punggung, menyentuh lantai di belakang, bergoyang
	for i in _kabel.size():
		var l := _kabel[i]
		l.clear_points()
		var asal := Vector2(-5.0 * arah, -36.0 + i * 3.0)
		var ujung := Vector2((-18.0 - i * 8.0) * arah, 0.0)
		for k in 6:
			var t := k / 5.0
			var p := asal.lerp(ujung, t)
			p.y -= sin(t * PI) * (10.0 + i * 3.0)
			p.x += sin(_t * 3.0 + i + t * 4.0) * 2.0 * t
			l.add_point(p)

## Terpancing suara sirene: menoleh, berjalan ke arah x_suara, lalu menghilang ke kabut. Mengembalikan tween.
func pancing(x_suara: float, jeda := 0.0) -> Tween:
	_dipancing = true
	aktif = false
	remove_from_group("musuh")
	var tw := create_tween()
	tw.tween_interval(jeda)
	tw.tween_callback(func() -> void:
		arah = -1.0 if x_suara < position.x else 1.0
		_hadap()
		_mata.energy = 1.6
		sprite.play("diam"))
	tw.tween_interval(0.5)
	tw.tween_callback(func() -> void: sprite.play("jalan"))
	var jarak := minf(absf(x_suara - position.x), 160.0)
	tw.tween_property(self, "position:x", position.x + arah_ke(x_suara) * jarak, jarak / (kecepatan * 2.0))
	tw.parallel().tween_property(self, "modulate:a", 0.0, jarak / (kecepatan * 2.0)).set_delay(0.4)
	tw.tween_callback(func() -> void: visible = false)
	return tw

func arah_ke(x: float) -> float:
	return -1.0 if x < position.x else 1.0
