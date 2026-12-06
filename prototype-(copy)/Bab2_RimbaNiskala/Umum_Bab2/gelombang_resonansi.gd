# GELOMBANG RESONANSI (Bab 2) - pengganti Sword Saber (keputusan tim 6 Des 2026: pedang tidak dipakai lagi di Bab 2).
# Aksa mendorong telapak: gelang & Nara menyala, busur cahaya meluncur ke arah hadap. TANPA pertarungan (revisi dosen):
# gelombang hanya MENYILAUKAN Mutan Adaptif (mundur) dan memutus simpul penahan jerat akar - objek di grup "bisa_ditebas"
# tetap dipanggil `ditebas(sumber)` supaya mutan_adaptif.gd & jerat_akar.gd tidak perlu berubah aturannya.
# Kontrol: [K] atau [Klik Kiri] (aksi "resonansi", ditambahkan saat runtime). Pose dorong = animasi "serang" (aksa_pukul.png).
# Busur, cahaya gelang = BENTUK SEDERHANA digambar script (bukan aset).
# Pakai: var g = GelombangResonansi.new(); pemain.add_child(g); g.nyalakan(); g.kena.connect(...)
extends Node2D

signal menebas                 # setiap gelombang dilepas (nama sinyal dipertahankan dari Sword Saber)
signal kena(benda)             # gelombang mengenai benda grup "bisa_ditebas"

const BUNYI_LEPAS := [preload("res://SFX/Resonansi/resonance_note_2.wav"), preload("res://SFX/Resonansi/resonance_note_3.wav"), preload("res://SFX/Resonansi/resonance_note_4.wav")]
const BUNYI_NYALA := preload("res://SFX/Resonansi/resonance_activate.wav")
const POSE := preload("res://Umum/Aksa/Gambar/aksa_pukul.png")
const WARNA := Color(0.45, 0.95, 1.0)

@export var jangkauan := 96.0           # jauh busur meluncur dari tangan (px)
@export var jeda_lepas := 0.45

var aktif := false                      # Aksa boleh melepas gelombang
var terang := 0.0                       # 0 = gelang padam, 1 = siaga penuh
var boleh_menebas := true               # nama dipertahankan (dipakai adegan lama)
var _pemain: CharacterBody2D
var _arah := 1.0
var _jeda := 0.0
var _gel := []                          # [{asal, arah, t}] busur yang sedang meluncur
var _kombo := 0
var _cahaya: PointLight2D
var _suara: AudioStreamPlayer

static func pastikan_aksi() -> void:
	if InputMap.has_action("resonansi"):
		return
	InputMap.add_action("resonansi")
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("resonansi", m)
	var k := InputEventKey.new()
	k.physical_keycode = KEY_K
	InputMap.action_add_event("resonansi", k)

func _ready() -> void:
	pastikan_aksi()
	top_level = true
	z_index = 23
	z_as_relative = false
	_pemain = get_parent() as CharacterBody2D
	_cahaya = PointLight2D.new()
	_cahaya.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_cahaya.color = WARNA
	_cahaya.texture_scale = 0.6
	_cahaya.energy = 0.0
	add_child(_cahaya)
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m
	_pasang_pose.call_deferred()
	visible = false

## Animasi "serang" (dorong telapak) ditambahkan ke sprite Aksa bila belum ada.
func _pasang_pose() -> void:
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D if _pemain else null
	if aksa == null or aksa.sprite_frames.has_animation("serang"):
		return
	var sf := aksa.sprite_frames.duplicate() as SpriteFrames
	sf.add_animation("serang")
	sf.set_animation_loop("serang", false)
	sf.set_animation_speed("serang", 22.0)
	for i in 7:
		var at := AtlasTexture.new()
		at.atlas = POSE
		at.region = Rect2(i * 64, 0, 64, 64)
		sf.add_frame("serang", at)
	aksa.sprite_frames = sf

## Tangan Aksa (dunia), dihitung dari kaki collision pemain.
func tangan() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	var kaki := s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return kaki + Vector2(14.0 * _arah, -30.0)

func nyalakan(lama := 0.35) -> void:
	visible = true
	aktif = true
	_suara.stream = BUNYI_NYALA
	_suara.play()
	create_tween().tween_property(self, "terang", 1.0, lama)

## Gelang meredup perlahan (dipakai adegan setelah mutan dijerat).
func redupkan(sampai := 0.25, lama := 2.5) -> void:
	create_tween().tween_property(self, "terang", sampai, lama)

func _process(delta: float) -> void:
	if _pemain == null:
		return
	if absf(_pemain.velocity.x) > 5.0:
		_arah = signf(_pemain.velocity.x)
	elif "facing" in _pemain:
		_arah = -1.0 if _pemain.facing == "walk_L" else 1.0
	global_position = tangan()
	_jeda = maxf(_jeda - delta, 0.0)
	for g in _gel:
		g.t += delta / 0.32
	_gel = _gel.filter(func(g): return g.t < 1.0)
	_cahaya.energy = 0.5 * terang + (0.9 if not _gel.is_empty() else 0.0)
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if not aktif or not boleh_menebas or not e.is_action_pressed("resonansi"):
		return
	if _pemain.get("terkunci") or not _pemain.is_physics_processing():
		return
	ayun()

## Lepas satu gelombang (nama fungsi dipertahankan dari Sword Saber).
func ayun() -> void:
	if _jeda > 0.0:
		return
	_jeda = jeda_lepas
	_kombo += 1
	_suara.stream = BUNYI_LEPAS[_kombo % 3]
	_suara.play()
	if _pemain.has_method("mainkan_aksi"):
		_pemain.mainkan_aksi("serang", 0.3, false)
	var t := tangan()
	_gel.append({"asal": t, "arah": _arah, "t": 0.0})
	menebas.emit()
	# kena: benda "bisa_ditebas" terdekat di depan Aksa, dalam jangkauan busur
	var terdekat: Node2D = null
	var jarak_min := INF
	for b in get_tree().get_nodes_in_group("bisa_ditebas"):
		if not (b is Node2D) or not b.is_visible_in_tree():
			continue
		var p: Vector2 = b.global_position + (b.get_meta("titik_tebas", Vector2.ZERO) as Vector2)
		var dx := (p.x - t.x) * _arah
		if dx < -10.0 or dx > jangkauan or absf(p.y - t.y) > 70.0:
			continue
		if dx < jarak_min:
			jarak_min = dx
			terdekat = b
	if terdekat and terdekat.has_method("ditebas"):
		terdekat.ditebas(self)
		kena.emit(terdekat)

func _draw() -> void:
	# gelang menyala di pergelangan
	if terang > 0.02:
		draw_circle(Vector2.ZERO, 2.5, Color(WARNA, 0.9 * terang))
		draw_circle(Vector2.ZERO, 5.0, Color(WARNA, 0.25 * terang))
	# busur gelombang yang meluncur
	for g in _gel:
		var r: float = 6.0 + g.t * jangkauan
		var a: float = 1.0 - g.t
		var pusat: Vector2 = (g.asal as Vector2) - global_position
		var pts := PackedVector2Array()
		for i in 13:
			var sudut := deg_to_rad(-65.0 + i * 130.0 / 12.0)
			pts.append(pusat + Vector2(cos(sudut) * r * g.arah, sin(sudut) * r * 0.8))
		draw_polyline(pts, Color(WARNA, 0.45 * a), 6.0)
		draw_polyline(pts, Color(WARNA, 0.9 * a), 3.0)
		draw_polyline(pts, Color(1, 1, 1, a), 1.2)
