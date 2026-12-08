# DASAR MUTAN REFLECT (Bab 2 Adegan 3 & 5): dipakai mutan_peludah.gd & mutan_penerjang.gd.
# Keputusan tim 7 Des 2026: Mutan Adaptif (serigala kristal) diganti dua tipe mutan dengan mekanik PERFECT REFLECT
# (lihat arena_reflect.gd & SPEK_ADEGAN3/5.md). Mutan punya 3 HP (titik merah di atas kepala). HP mutan habis =
# cahaya meredup, jatuh, menjadi debu energi (naskah). Aksa punya 3 nyawa (hati, sama seperti Fight Mode Bab 1):
# terkena serangan = nyawa berkurang, terdorong mundur & berkedip. Nyawa 0 = panel AKSA TUMBANG.
extends Node2D

signal kena_pantulan(sisa_hp: int)
signal lenyap_selesai

const BUNYI_KENA := preload("res://SFX/Combat/energy_hit_01.wav")
const BUNYI_TUMBANG := preload("res://SFX/Combat/enemy_explode_02.wav")
const BUNYI_LENYAP := preload("res://SFX/Resonansi/resonance_activate.wav")
const WARNA_HP := Color(0.95, 0.25, 0.3)
const WARNA_HP_KOSONG := Color(0.2, 0.12, 0.14, 0.8)

@export var hp_maks := 3
@export var skala := 2.0
@export var mulai_tidur := true
@export var x_min := -100000.0          # batas ruang (koordinat wilayah; ditambah geser Wilayah saat _ready)
@export var x_max := 100000.0

var hp := 3
var aktif := false                      # ikut giliran serangan arena
var sudah_lenyap := false
var hadap := -1.0                       # -1 = menghadap kiri
var _anim: AnimatedSprite2D
var _pemain: CharacterBody2D
var _kilat := 0.0
var _tinggi_hp := -60.0                 # posisi titik HP (lokal)
var _posisi_awal := Vector2.ZERO        # dipakai pulihkan() saat Aksa memilih Coba Lagi

func _ready() -> void:
	_posisi_awal = global_position
	var w := get_parent() as Node2D
	while w and not w.name.begins_with("Wilayah") and w.get_parent() is Node2D:
		w = w.get_parent() as Node2D
	if w and w.name.begins_with("Wilayah"):
		x_min += w.global_position.x
		x_max += w.global_position.x
	hp = hp_maks
	z_index = 5
	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = _buat_frames()
	_anim.scale = Vector2.ONE * skala
	_anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_anim)
	_cari_pemain.call_deferred()
	if mulai_tidur:
		visible = false
		modulate.a = 0.0

func _cari_pemain() -> void:
	_pemain = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if _pemain == null:
		for n in get_tree().root.find_children("*", "CharacterBody2D", true, false):
			if n.name == "Player" or n.has_method("dorong_mundur"):
				_pemain = n
				break

## Disusun turunan: SpriteFrames dari strip PNG.
func _buat_frames() -> SpriteFrames:
	return SpriteFrames.new()

static func strip(sf: SpriteFrames, nama: String, tex: Texture2D, w: int, h: int, fps: float, ulang: bool) -> void:
	sf.add_animation(nama)
	sf.set_animation_speed(nama, fps)
	sf.set_animation_loop(nama, ulang)
	for i in tex.get_width() / w:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * w, 0, w, h)
		sf.add_frame(nama, at)

func bangkit(lama := 1.0) -> void:
	visible = true
	create_tween().tween_property(self, "modulate:a", 1.0, lama)

## Coba Lagi: hidup lagi dengan HP penuh di posisi awal (progres adaptasi TIDAK direset).
func pulihkan() -> void:
	hp = hp_maks
	sudah_lenyap = false
	aktif = false
	visible = true
	modulate = Color.WHITE
	_kilat = 0.0
	global_position = _posisi_awal
	_pulihkan_khusus()
	queue_redraw()

## Tandai posisi sekarang sebagai titik hidup saat Coba Lagi (dipanggil arena saat giliran dimulai).
func simpan_posisi() -> void:
	_posisi_awal = global_position

func _pulihkan_khusus() -> void:
	pass

func hidup() -> bool:
	return hp > 0 and not sudah_lenyap

## Kaki Aksa (dunia).
func kaki_aksa() -> Vector2:
	if _pemain == null:
		return global_position
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)

## Titik yang dituju bola pantulan (dunia).
func titik_kena() -> Vector2:
	return global_position + Vector2(0, -24)

## Bola pantulan mengenai mutan. Mengembalikan true bila HP berkurang.
func terima_pantulan() -> bool:
	hp = maxi(hp - 1, 0)
	_kilat = 0.35
	_bunyi(BUNYI_KENA, -4.0)
	kena_pantulan.emit(hp)
	if hp == 0:
		tumbang()
	return true

## HP habis: cahaya meredup, jatuh diam, menjadi debu energi yang terserap akar (naskah Adegan 3).
func tumbang() -> void:
	aktif = false
	_bunyi(BUNYI_TUMBANG, -8.0)
	await _animasi_tumbang()
	lenyap()

func _animasi_tumbang() -> void:
	pass

func lenyap(lama := 2.0) -> void:
	if sudah_lenyap:
		return
	sudah_lenyap = true
	_bunyi(BUNYI_LENYAP, -10.0)
	var debu := CPUParticles2D.new()
	debu.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	debu.amount = 40
	debu.lifetime = 1.6
	debu.one_shot = true
	debu.explosiveness = 0.3
	debu.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	debu.emission_rect_extents = Vector2(18, 16)
	debu.direction = Vector2(0, 1)
	debu.spread = 40.0
	debu.gravity = Vector2(0, 60)
	debu.initial_velocity_min = 10.0
	debu.initial_velocity_max = 40.0
	debu.scale_amount_min = 0.03
	debu.scale_amount_max = 0.07
	debu.color = Color(0.5, 1.0, 0.85, 0.9)
	debu.position = Vector2(0, -20)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	debu.material = m
	add_child(debu)
	debu.emitting = true
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color(0.4, 1.0, 0.85, 0.0), lama)
	await tw.finished
	lenyap_selesai.emit()

func _process(delta: float) -> void:
	_kilat = maxf(_kilat - delta, 0.0)
	if _anim:
		_anim.flip_h = hadap < 0.0
		_anim.modulate = Color(2.2, 1.4, 1.4) if _kilat > 0.0 and int(_kilat * 20.0) % 2 == 0 else _warna_dasar()
	queue_redraw()

func _warna_dasar() -> Color:
	return Color.WHITE

func _draw() -> void:
	# titik HP di atas kepala (digambar script, bukan aset)
	if not visible or sudah_lenyap or not aktif and hp == hp_maks:
		return
	var lebar := hp_maks * 7.0 - 2.0
	for i in hp_maks:
		var r := Rect2(-lebar / 2.0 + i * 7.0, _tinggi_hp, 5, 5)
		draw_rect(r.grow(1.0), Color(0.05, 0.05, 0.06, 0.8))
		draw_rect(r, WARNA_HP if i < hp else WARNA_HP_KOSONG)

func _bunyi(s: AudioStream, db: float, nada := 1.0) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = nada
	p.max_distance = 900.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
