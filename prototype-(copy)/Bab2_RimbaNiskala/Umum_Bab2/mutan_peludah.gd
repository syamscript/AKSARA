# MUTAN PELUDAH TERBANG (Bab 2 Adegan 3 & 5). Keputusan tim 7 Des 2026 (pengganti serigala kristal).
# Melayang di luar jangkauan pukul (jalur udara), menembakkan BOLA SPORA ke Aksa. Hanya bisa dilukai bola spora yang
# dipantulkan Aksa (perfect reflect, arena_reflect.gd). 3 HP.
# ADAPTIF (Adegan 3, `adaptif = true`): setelah terkena satu pantulan, lapisan kristal tumbuh di bagian DEPAN tubuhnya;
#   pantulan yang mengenai depan TERTAHAN (sinyal `tertahan`). Setelah dialog adaptasi (`punggung_aktif = true`):
#   tiap kali bola tertahan di telapak Aksa, ia berbalik dan pindah posisi menjauh; PUNGGUNG-nya menyala selama
#   berpindah = celah untuk melepas pantulan (naskah: "punggungnya menyala setiap kali ia mengubah posisi").
# Gambar: Floating Demon (locotegames, itch.io; tanpa AI) - peludah_*.png. Lapisan kristal = kristal_mutan.png Bab 1.
extends "res://Bab2_RimbaNiskala/Umum_Bab2/mutan_reflect.gd"

signal ludah_lepas(mulut: Vector2)
signal tertahan

const TEX_MELAYANG := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/peludah_melayang.png")
const TEX_MELUDAH := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/peludah_meludah.png")
const TEX_TUMBANG := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/peludah_tumbang.png")
const TEX_KRISTAL := preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/Gambar/kristal_mutan.png")
const BUNYI_LUDAH := preload("res://SFX/Combat/enemy_shot_01.wav")
const BUNYI_TAHAN := preload("res://SFX/Combat/energy_hit_metal_02.wav")
const BUNYI_KERAS := preload("res://SFX/Environment/glass_crunch_02.wav")
const WARNA_KERAS := Color(0.75, 0.5, 1.4)
const WARNA_PUNGGUNG := Color(2.4, 1.9, 0.6)

@export var tinggi_layang := 118.0      # di atas lantai
@export var jarak_layang := 165.0       # jarak mendatar dari Aksa (tetap terlihat di layar)
@export var adaptif := false
@export var lantai_y := 640.0           # koordinat wilayah

var punggung_aktif := false
var lapisan_depan := false
var berpindah := false                  # sedang pindah posisi (punggung terbuka bila punggung_aktif)
var diam_di_tempat := false             # adegan menahan (dialog)
var sisi := 1.0                         # di kanan (1) / kiri (-1) Aksa
var _t := 0.0
var _tuju := Vector2.ZERO
var _meludah := false
var _lapisan: Sprite2D
var _cahaya_punggung: PointLight2D

func _ready() -> void:
	super._ready()
	var w := get_parent() as Node2D
	while w and not w.name.begins_with("Wilayah") and w.get_parent() is Node2D:
		w = w.get_parent() as Node2D
	if w and w.name.begins_with("Wilayah"):
		lantai_y += w.global_position.y
	_tinggi_hp = -58.0
	_anim.offset = Vector2(0, -2)
	_anim.play("melayang")
	_anim.frame_changed.connect(_saat_bingkai)
	_tuju = global_position
	_lapisan = Sprite2D.new()
	_lapisan.texture = TEX_KRISTAL
	_lapisan.scale = Vector2(0.7, 1.1)
	_lapisan.modulate = Color(WARNA_KERAS, 0.0)
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_lapisan.material = m
	add_child(_lapisan)
	_cahaya_punggung = PointLight2D.new()
	_cahaya_punggung.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_cahaya_punggung.color = Color(1.0, 0.85, 0.35)
	_cahaya_punggung.texture_scale = 0.35
	_cahaya_punggung.energy = 0.0
	add_child(_cahaya_punggung)

func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	strip(sf, "melayang", TEX_MELAYANG, 50, 50, 10.0, true)
	strip(sf, "meludah", TEX_MELUDAH, 50, 50, 14.0, false)
	strip(sf, "tumbang", TEX_TUMBANG, 50, 50, 12.0, false)
	return sf

## Posisi layang: di atas lantai, `jarak_layang` dari Aksa di sisi `sisi`, dibatasi ruang.
func posisi_layang() -> Vector2:
	var k := kaki_aksa()
	var x := clampf(k.x + sisi * jarak_layang, x_min + 30.0, x_max - 30.0)
	return Vector2(x, lantai_y - tinggi_layang)

func _process(delta: float) -> void:
	_t += delta
	if hidup() and visible and not diam_di_tempat:
		if not berpindah and aktif:
			_tuju = posisi_layang()
		var ke := _tuju + Vector2(0, sin(_t * 2.2) * 6.0)
		global_position = global_position.lerp(ke, 1.0 - exp(-delta * (5.0 if berpindah else 2.5)))
		if not berpindah:
			hadap = signf(kaki_aksa().x - global_position.x)
			if hadap == 0.0:
				hadap = -1.0
	# lapisan kristal di DEPAN (arah hadap); punggung menyala saat berpindah
	_lapisan.position = Vector2(hadap * 16.0, -22.0)
	_lapisan.rotation = hadap * 0.3
	var nyala := berpindah and punggung_aktif
	_cahaya_punggung.position = Vector2(-hadap * 16.0, -24.0)
	_cahaya_punggung.energy = lerpf(_cahaya_punggung.energy, 1.2 if nyala else 0.0, 1.0 - exp(-delta * 10.0))
	super._process(delta)

func _warna_dasar() -> Color:
	if berpindah and punggung_aktif:
		return Color.WHITE.lerp(WARNA_PUNGGUNG, 0.45 + 0.25 * sin(_t * 18.0))
	return Color.WHITE

## Mulut (dunia), tempat bola spora keluar.
func mulut() -> Vector2:
	return global_position + Vector2(hadap * 34.0, -16.0)

## Mainkan animasi meludah; sinyal `ludah_lepas` saat ludah keluar dari mulut.
func meludah() -> void:
	if not hidup():
		return
	_meludah = true
	_anim.play("meludah")
	await _anim.animation_finished
	_meludah = false
	if hidup():
		_anim.play("melayang")

func _saat_bingkai() -> void:
	if _meludah and _anim.animation == "meludah" and _anim.frame == 6:
		_bunyi(BUNYI_LUDAH, -6.0, 0.8)
		ludah_lepas.emit(mulut())

## Bola tertahan di telapak Aksa: pada mode punggung, ia berbalik dan pindah posisi menjauh (punggung terbuka).
func saat_bola_ditahan() -> void:
	if not (adaptif and punggung_aktif) or not hidup():
		return
	berpindah = true
	var k := kaki_aksa()
	var ruang_kanan := x_max - k.x
	var ruang_kiri := k.x - x_min
	var arah := 1.0 if ruang_kanan > ruang_kiri else -1.0
	hadap = arah                                   # berbalik: punggung menghadap Aksa
	# pindah sedikit menjauh & naik (tetap terlihat di layar) sambil membelakangi Aksa
	_tuju = Vector2(clampf(k.x + arah * (jarak_layang + 45.0), x_min + 30.0, x_max - 30.0), lantai_y - tinggi_layang - 12.0)
	await get_tree().create_timer(1.6, false).timeout
	berpindah = false
	sisi = arah

## Punggung menghadap titik `dari` (bola datang dari belakang)?
func punggung_menghadap(dari: Vector2) -> bool:
	return signf(dari.x - global_position.x) == -hadap

## Bola pantulan tiba. Adaptif: depan berlapis kristal -> TERTAHAN kecuali dari punggung saat berpindah.
func terima_pantulan_dari(dari: Vector2) -> bool:
	if lapisan_depan and not (berpindah and punggung_aktif and punggung_menghadap(dari)):
		_bunyi(BUNYI_TAHAN, -4.0)
		var tw := create_tween()
		tw.tween_property(_lapisan, "modulate", Color(WARNA_KERAS * 1.8, 1.0), 0.06)
		tw.tween_property(_lapisan, "modulate", Color(WARNA_KERAS, 1.0), 0.3)
		tertahan.emit()
		return false
	terima_pantulan()
	if adaptif and not lapisan_depan and hp > 0:
		# naskah: kombinasi yang sama berulang -> lapisan kristal di sisi itu mengeras
		lapisan_depan = true
		_bunyi(BUNYI_KERAS, -6.0)
		create_tween().tween_property(_lapisan, "modulate:a", 1.0, 0.5)
	return true

func _animasi_tumbang() -> void:
	berpindah = false
	diam_di_tempat = true
	_lapisan.visible = false
	_anim.play("tumbang")
	var tw := create_tween()
	tw.tween_property(self, "global_position:y", lantai_y - 10.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _anim.animation_finished

## Coba Lagi: pulihkan hanya keadaan gerak; lapisan/punggung (progres adaptasi) dipertahankan.
func _pulihkan_khusus() -> void:
	berpindah = false
	diam_di_tempat = false
	_tuju = global_position
	_lapisan.visible = true
	_lapisan.modulate = Color(WARNA_KERAS, 1.0 if lapisan_depan else 0.0)
	_cahaya_punggung.energy = 0.0
	_anim.play("melayang")
