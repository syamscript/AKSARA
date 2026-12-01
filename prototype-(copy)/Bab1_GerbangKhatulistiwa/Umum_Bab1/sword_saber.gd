# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# SWORD SABER sebagai ALAT ENERGI (revisi dosen: proyek TANPA pertarungan).
# Bilah hanya memotong benda di grup "bisa_ditebas" (kabel penahan, akar). Bilah TIDAK berpengaruh pada mutan.
# Kontrol: [Klik Kiri] atau [K] = tebas (aksi "tebas" ditambahkan saat runtime).
# SEMENTARA: gagang & bilah = BENTUK SEDERHANA digambar script. SLOT TIM: isi `tekstur_gagang` (PNG gagang ±16x4 px,
#            ujung pemancar di kanan) -> gagang memakai gambar itu; bilah tetap garis cahaya.
# Pakai: var s = SwordSaber.new(); pemain.add_child(s); s.nyalakan(); s.ditebas.connect(...)
extends Node2D

signal menebas                 # setiap ayunan
signal kena(benda)             # ayunan mengenai benda grup "bisa_ditebas"

const BUNYI_AYUN := [preload("res://SFX/Combat/energy_swing_01.wav"), preload("res://SFX/Combat/energy_swing_02.wav"), preload("res://SFX/Combat/energy_swing_03.wav")]
const BUNYI_NYALA := preload("res://SFX/Combat/shield.wav")
const WARNA := Color(0.45, 0.85, 1.0)

@export var tekstur_gagang: Texture2D
@export var panjang := 30.0
@export var jangkauan := 46.0          # radius kena dari tangan, ke arah hadap
@export var jeda_ayun := 0.16

var aktif := false                     # pemain sudah memegang & boleh menebas
var terang := 0.0                      # 0 = bilah padam, 1 = menyala penuh
var boleh_menebas := true
var _pemain: CharacterBody2D
var _arah := 1.0
var _sudut := -0.9                     # sudut bilah (radian, relatif horizontal)
var _ayun := 0.0                       # sisa waktu animasi ayunan
var _jeda := 0.0
var _kombo := 0
var _cahaya: PointLight2D
var _suara: AudioStreamPlayer

static func pastikan_aksi() -> void:
	if InputMap.has_action("tebas"):
		return
	InputMap.add_action("tebas")
	var m := InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("tebas", m)
	var k := InputEventKey.new()
	k.physical_keycode = KEY_K
	InputMap.action_add_event("tebas", k)

func _ready() -> void:
	pastikan_aksi()
	top_level = true
	z_index = 23
	z_as_relative = false
	_pemain = get_parent() as CharacterBody2D
	_cahaya = PointLight2D.new()
	_cahaya.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_cahaya.color = WARNA
	_cahaya.texture_scale = 0.7
	_cahaya.energy = 0.0
	add_child(_cahaya)
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	visible = false

## Tangan Aksa (dunia): dari kaki pemain
func tangan() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	var kaki := s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return kaki + Vector2(10.0 * _arah, -27.0)

func nyalakan(lama := 0.35) -> void:
	visible = true
	aktif = true
	_suara.stream = BUNYI_NYALA
	_suara.play()
	create_tween().tween_property(self, "terang", 1.0, lama)

## "energi dari pedang mereda perlahan"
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
	if _ayun > 0.0:
		_ayun = maxf(_ayun - delta, 0.0)
		var t := 1.0 - _ayun / 0.14
		var dari := -1.3 if _kombo % 2 == 1 else 0.9
		var ke := 0.9 if _kombo % 2 == 1 else -1.3
		_sudut = lerpf(dari, ke, t)
	else:
		_sudut = lerpf(_sudut, -0.9, 0.2)
	_cahaya.energy = 0.9 * terang
	_cahaya.position = Vector2(cos(_sudut) * _arah, sin(_sudut)) * panjang * 0.6
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if not aktif or not boleh_menebas or not e.is_action_pressed("tebas"):
		return
	if _pemain.get("terkunci") or not _pemain.is_physics_processing():
		return
	ayun()

func ayun() -> void:
	if _jeda > 0.0:
		return
	_jeda = jeda_ayun
	_ayun = 0.14
	_kombo += 1
	_suara.stream = BUNYI_AYUN[_kombo % 3]
	_suara.play()
	menebas.emit()
	var t := tangan()
	var pusat := t + Vector2(_arah * jangkauan * 0.55, -4)
	var terdekat: Node2D = null
	var jarak_min := jangkauan
	for b in get_tree().get_nodes_in_group("bisa_ditebas"):
		if not (b is Node2D) or not b.is_visible_in_tree():
			continue
		var p: Vector2 = b.global_position + (b.get_meta("titik_tebas", Vector2.ZERO) as Vector2)
		var d := p.distance_to(pusat)
		if d < jarak_min:
			jarak_min = d
			terdekat = b
	if terdekat and terdekat.has_method("ditebas"):
		terdekat.ditebas(self)
		kena.emit(terdekat)

func _draw() -> void:
	var arah := Vector2(cos(_sudut) * _arah, sin(_sudut))
	# gagang
	if tekstur_gagang:
		draw_set_transform(Vector2.ZERO, arah.angle(), Vector2.ONE)
		draw_texture(tekstur_gagang, Vector2(-tekstur_gagang.get_width() + 2, -tekstur_gagang.get_height() / 2.0))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_line(-arah * 7.0, arah * 2.0, Color(0.25, 0.26, 0.3), 3.0)
		draw_line(arah * 1.0, arah * 2.5, Color(0.7, 0.72, 0.76), 3.5)
	if terang <= 0.02:
		return
	# bilah energi: inti putih + pendar biru
	var ujung := arah * (2.5 + panjang * terang)
	draw_line(arah * 2.5, ujung, Color(WARNA, 0.35 * terang), 6.0)
	draw_line(arah * 2.5, ujung, Color(WARNA, 0.8 * terang), 3.0)
	draw_line(arah * 2.5, ujung, Color(1, 1, 1, terang), 1.2)
	# jejak ayunan
	if _ayun > 0.0:
		var dari := -1.3 if _kombo % 2 == 1 else 0.9
		var pts := PackedVector2Array()
		for i in 7:
			var a := lerpf(dari, _sudut, i / 6.0)
			pts.append(Vector2(cos(a) * _arah, sin(a)) * (panjang + 2.5))
		draw_polyline(pts, Color(WARNA, 0.5 * terang), 2.0)
