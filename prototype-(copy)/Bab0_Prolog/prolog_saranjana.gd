# PROLOG (Bab 0) "The Child Beneath the World" - level Saranjana tahun 3187 (Adegan 3-6; Adegan 7 di tahap 3).
# Alur adegan ada di node Adegan3 / Adegan4 / Adegan5 / Adegan6. Script ini hanya mengurus hal bersama:
#   musik prolog, alarm & lampu darurat merah berdenyut, batas kamera, cahaya fajar di Dek Tambat-9,
#   dan kembali ke titik cek (tanpa HP).
# Untuk menguji tanpa sinematik pembuka: set `putar_sinematik = false`.
extends Node2D

const LAGU := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab0_prolog_saranjana.ogg")
const AMB_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_LEDAKAN := [preload("res://SFX/Environment/rubble_fall_01.wav"), preload("res://SFX/Environment/rubble_fall_02.wav")]

@export var putar_sinematik := true
@export var batas_kamera := Rect2i(-96, 0, 6576, 768)        # kiri, atas, lebar, tinggi (bawah = 768)
@export var awal_dek_x := 5380.0                            # sesudah ini: cahaya fajar (luar ruangan)
@export var guncangan_jauh := true                          # ledakan jauh sesekali (kota sedang diserang)

var lagu: AudioStreamPlayer
var _dengung: AudioStreamPlayer
var _pemain: CharacterBody2D
var _t := 0.0
var _ledakan_t := 9.0
var _darurat: Array[PointLight2D] = []
var _gelap: CanvasModulate
var _warna_dalam := Color.WHITE

func _ready() -> void:
	lagu = _putar(LAGU, -14.0 if not putar_sinematik else -40.0)
	_dengung = _putar(AMB_DENGUNG, -22.0)
	_pemain = find_child("Player", true, false) as CharacterBody2D
	if _pemain:
		var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
		if cam:
			cam.limit_left = batas_kamera.position.x
			cam.limit_top = batas_kamera.position.y
			cam.limit_right = batas_kamera.end.x
			cam.limit_bottom = batas_kamera.end.y
	_gelap = get_node_or_null("Gelap") as CanvasModulate
	if _gelap:
		_warna_dalam = _gelap.color
	for l in find_children("*", "PointLight2D", true, false):
		if l.has_meta("darurat"):
			_darurat.append(l)

func _putar(s: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.finished.connect(p.play)
	add_child(p)
	p.play()
	return p

func _process(delta: float) -> void:
	_t += delta
	# lampu darurat merah berdenyut (alarm)
	for i in _darurat.size():
		_darurat[i].energy = 0.55 + 0.55 * absf(sin(_t * 2.2 + i * 0.4))
	# luar ruangan (Dek Tambat-9): cahaya fajar menggantikan gelap fasilitas
	if _gelap and _pemain:
		var luar := clampf((_pemain.global_position.x + 70.0 - awal_dek_x) / 160.0, 0.0, 1.0)
		_gelap.color = _warna_dalam.lerp(Color(1.0, 0.92, 0.88), luar)
	if guncangan_jauh and _pemain and not _pemain.terkunci:
		_ledakan_t -= delta
		if _ledakan_t <= 0.0:
			_ledakan_t = randf_range(10.0, 16.0)
			ledakan_jauh(-18.0)

## Atur volume lagu prolog secara halus (dipakai adegan).
func lagu_ke(db: float, lama := 3.0) -> void:
	create_tween().tween_property(lagu, "volume_db", db, lama)

## Ledakan jauh: bunyi reruntuhan + guncangan kecil kamera.
func ledakan_jauh(db := -10.0, kuat := 3.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = BUNYI_LEDAKAN.pick_random()
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	if _pemain == null:
		return
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var tw := create_tween()
	for i in 5:
		tw.tween_property(cam, "offset", Vector2(randf_range(-kuat, kuat), randf_range(-kuat, kuat)) * float(Engine.get_meta("getaran", 1.0)), 0.05)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.06)

## Kembalikan Aksa ke titik (kaki) dengan layar hitam singkat. Tanpa HP.
func kembalikan_pemain(titik: Vector2) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, 0)
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 1.0, 0.25)
	await tw.finished
	if not is_instance_valid(_pemain):
		return
	_pemain.global_position = titik + Vector2(-70, -142)
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()
	await (Engine.get_main_loop() as SceneTree).create_timer(0.3).timeout
	if is_instance_valid(r):
		var tw2 := r.create_tween()
		tw2.tween_property(r, "color:a", 0.0, 0.35)
		tw2.tween_callback(lapis.queue_free)
