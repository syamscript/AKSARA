# BOLA SPORA (Bab 2 Adegan 3 & 5) - ludah Mutan Peludah Terbang. Diatur arena_reflect.gd.
#   luncur()  : melengkung dari mulut peludah ke dada Aksa (mengikuti posisi Aksa) dalam `lama` detik.
#   tahan()   : tertahan di depan telapak Aksa setelah PERFECT REFLECT (menunggu pilihan arah).
#   pantul()  : meluncur lurus ke mutan sasaran.
#   pecah()   : percikan lalu hilang.
# Gambar: spora_terbang.png / spora_pecah.png (Floating Demon, locotegames; lihat Kredit/CREDITS.md).
extends Node2D

const TEX_TERBANG := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/spora_terbang.png")
const TEX_PECAH := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/spora_pecah.png")

enum Keadaan { LUNCUR, TAHAN, PANTUL, PECAH }

var keadaan := Keadaan.LUNCUR
var lama := 1.3
var t := 0.0
var _asal := Vector2.ZERO
var _sasaran: Node2D
var _sasaran_ofs := Vector2.ZERO
var _anim: AnimatedSprite2D
var _cahaya: PointLight2D
var _tahan_di := Vector2.ZERO
var _arah_lalu := Vector2.LEFT

func _ready() -> void:
	z_index = 24
	z_as_relative = false
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for a in [["terbang", TEX_TERBANG, 12.0, true], ["pecah", TEX_PECAH, 14.0, false]]:
		sf.add_animation(a[0])
		sf.set_animation_speed(a[0], a[2])
		sf.set_animation_loop(a[0], a[3])
		var tex: Texture2D = a[1]
		for i in tex.get_width() / 50:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * 50, 0, 50, 50)
			sf.add_frame(a[0], at)
	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = sf
	_anim.offset = Vector2(-1, 0)            # bola di tengah bingkai 50x50 (x 17-35, y 21-29)
	_anim.scale = Vector2(1.6, 1.6)
	_anim.play("terbang")
	add_child(_anim)
	_cahaya = PointLight2D.new()
	_cahaya.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_cahaya.color = Color(0.6, 1.0, 0.35)
	_cahaya.texture_scale = 0.25
	_cahaya.energy = 0.7
	add_child(_cahaya)

## Titik dada Aksa (sasaran ludah).
func _titik(n: Node2D, ofs: Vector2) -> Vector2:
	return n.global_position + ofs

func luncur(dari: Vector2, sasaran: Node2D, ofs: Vector2, detik: float) -> void:
	_asal = dari
	_sasaran = sasaran
	_sasaran_ofs = ofs
	lama = detik
	t = 0.0
	global_position = dari
	keadaan = Keadaan.LUNCUR

## Sisa detik sebelum bola mengenai sasaran (dipakai penanda ritme & jendela perfect).
func sisa() -> float:
	return lama - t if keadaan == Keadaan.LUNCUR else -1.0

func tahan(di: Vector2) -> void:
	keadaan = Keadaan.TAHAN
	_tahan_di = di
	t = 0.0

func pantul(sasaran: Node2D, ofs: Vector2, detik: float) -> void:
	_asal = global_position
	_sasaran = sasaran
	_sasaran_ofs = ofs
	lama = detik
	t = 0.0
	keadaan = Keadaan.PANTUL
	_anim.modulate = Color(1.3, 1.6, 1.4)
	_cahaya.color = Color(0.45, 0.95, 1.0)
	_cahaya.energy = 1.1

## Arah luncur lurus ke posisi tertentu (dipakai saat sasaran menghindar: bola terus melesat).
func lepas_ke(titik: Vector2, detik: float) -> void:
	_asal = global_position
	_sasaran = null
	_sasaran_ofs = titik
	lama = detik
	t = 0.0
	keadaan = Keadaan.PANTUL

func pecah() -> void:
	if keadaan == Keadaan.PECAH:
		return
	keadaan = Keadaan.PECAH
	_anim.rotation = 0.0
	_anim.play("pecah")
	create_tween().tween_property(_cahaya, "energy", 0.0, 0.25)
	await _anim.animation_finished
	queue_free()

func _process(delta: float) -> void:
	match keadaan:
		Keadaan.LUNCUR:
			t += delta
			var u := clampf(t / lama, 0.0, 1.0)
			var ke := _titik(_sasaran, _sasaran_ofs) if is_instance_valid(_sasaran) else _asal
			var p := _asal.lerp(ke, u) + Vector2(0, -70.0 * sin(PI * u))      # lengkung ludah
			_putar(p - global_position)
			global_position = p
		Keadaan.TAHAN:
			t += delta
			global_position = _tahan_di + Vector2(0, sin(t * 14.0) * 1.5)
			_anim.scale = Vector2.ONE * (1.6 + 0.12 * sin(t * 18.0))
		Keadaan.PANTUL:
			t += delta
			var u := clampf(t / lama, 0.0, 1.0)
			var ke: Vector2 = _titik(_sasaran, _sasaran_ofs) if is_instance_valid(_sasaran) else _sasaran_ofs
			var p := _asal.lerp(ke, u)
			_putar(p - global_position)
			global_position = p

func _putar(arah: Vector2) -> void:
	if arah.length() < 0.01:
		return
	_arah_lalu = arah
	# gambar asli: ekor di kiri, kepala di kanan
	_anim.rotation = arah.angle()
