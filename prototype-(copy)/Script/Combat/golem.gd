extends Node2D

## Musuh tempur akhir Bab 1 memakai aset golem (Assets/Enemy/Golem/White_Swoosh_VFX).
## API sama dengan mutan_kristal.gd supaya combat_encounter.gd bisa memanggil keduanya:
## mulai_tidur, lantai_y, _arah, bangkit(), serang_visual(), kena(), tumbang().

const DIR := "res://Assets/Enemy/Golem/White_Swoosh_VFX/"
const UKURAN := Vector2i(90, 64)

var mulai_tidur := false
var lantai_y := 640.0
var _arah := -1.0
var _sprite: AnimatedSprite2D


func _ready() -> void:
	add_to_group("golem")
	z_index = 19
	z_as_relative = false
	_sprite = AnimatedSprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # pixel art tetap tajam
	_sprite.sprite_frames = _buat_frames()
	_sprite.offset = Vector2(0, -UKURAN.y / 2.0)   # origin di kaki = posisi lantai
	_sprite.flip_h = _arah < 0.0
	_sprite.animation_finished.connect(_saat_animasi_selesai)
	add_child(_sprite)
	_sprite.play("idle")
	global_position.y = lantai_y
	if mulai_tidur:
		modulate.a = 0.0


func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_tambah(sf, "idle", "Golem_1_idle", 8, 6.0, true)
	_tambah(sf, "walk", "Golem_1_walk", _jumlah_bingkai("Golem_1_walk"), 10.0, true)
	_tambah(sf, "attack", "Golem_1_attack", 11, 14.0, false)
	_tambah(sf, "hurt", "Golem_1_hurt", 4, 14.0, false)
	_tambah(sf, "tumbang", "Golem_1_die", 13, 16.0, false)
	return sf


func _jumlah_bingkai(file: String) -> int:
	var tex: Texture2D = load(DIR + file + ".png")
	return maxi(1, int(tex.get_width() / UKURAN.x))


func _tambah(sf: SpriteFrames, nama: String, file: String, jumlah: int, fps: float, ulang: bool) -> void:
	var tex: Texture2D = load(DIR + file + ".png")
	sf.add_animation(nama)
	sf.set_animation_speed(nama, fps)
	sf.set_animation_loop(nama, ulang)
	for i in jumlah:
		var a := AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(i * UKURAN.x, 0, UKURAN.x, UKURAN.y)
		sf.add_frame(nama, a)


func _saat_animasi_selesai() -> void:
	if _sprite.animation == "attack" or _sprite.animation == "hurt":
		_sprite.play("idle")


## Muncul memudar dari gelap.
func bangkit(lama := 1.2) -> void:
	_sprite.play("idle")
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, lama)


## Serangan visual: animasi pukul + maju sedikit ke arah pemain lalu kembali.
func serang_visual(jarak := 26.0) -> void:
	var x0 := global_position.x
	_sprite.play("attack")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x0 + _arah * jarak, 0.18)
	tw.tween_property(self, "global_position:x", x0, 0.25)


## Terkena serangan: animasi hurt + terpental sedikit.
func kena(jarak := 22.0) -> void:
	_sprite.play("hurt")
	var x0 := global_position.x
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x0 - _arah * jarak, 0.1)
	tw.tween_property(self, "global_position:x", x0, 0.25)


## Kalah: animasi runtuh; frame terakhir ditahan sampai encounter menghapus node.
func tumbang() -> void:
	_sprite.play("tumbang")


# --- dipakai Fight Mode Bab 1 (Adegan 3-4) ---
## Hadap ke kanan (1) atau kiri (-1).
func hadap(arah: float) -> void:
	_arah = signf(arah) if arah != 0.0 else _arah
	if _sprite:
		_sprite.flip_h = _arah < 0.0

## Tahan animasi di frame pertama (dipakai saat jatuh dari ventilasi agar tidak terlihat mantul dari animasi idle).
func bekukan() -> void:
	if _sprite:
		_sprite.stop()


## Lanjutkan animasi idle.
func lanjutkan() -> void:
	if _sprite:
		_sprite.play("idle")

## Berjalan ke x (bisa di-await).
func jalan_ke(x: float, kecepatan := 70.0) -> void:
	hadap(x - global_position.x)
	_sprite.play("walk")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x, maxf(absf(x - global_position.x) / kecepatan, 0.1))
	await tw.finished
	_sprite.play("idle")

## Menerjang ke x tujuan lalu tinggal di sana (tidak kembali seperti serang_visual).
func terjang_ke(x_tujuan: float, lama := 0.33) -> void:
	hadap(x_tujuan - global_position.x)
	_sprite.play("attack")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x_tujuan, lama)
	await tw.finished
	_sprite.play("idle")

## Setelah tumbang: memudar lalu hilang.
func padam(lama := 0.8) -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, lama).set_delay(0.6)
	tw.tween_callback(queue_free)
