# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Papan informasi holografis di jalan distrik yang "menyala sesekali" (Arah Suasana Bab 3).
# Sebagian besar waktu redup, lalu menyala beberapa detik dengan kedipan, kemudian padam lagi.
# Gambar papan memakai papan_holo_1-4 dari Adegan 1 (simbol kota masih bingkai "[ ]", tugas tim).
extends Node2D

const TEX := [
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan1_GerbangKota/Gambar/papan_holo_4.png"),
]
const BUNYI := [preload("res://SFX/Environment/neon_flicker_01.wav"), preload("res://SFX/Environment/neon_flicker_02.wav")]

@export var padam_min := 3.0
@export var padam_maks := 8.0
@export var nyala_min := 1.5
@export var nyala_maks := 4.0
@export var tunda_awal := 0.0

@onready var papan: Sprite2D = $Papan
@onready var cahaya: PointLight2D = $Cahaya
var _suara: AudioStreamPlayer2D
var _nyala := false
var _t := 0.0

func _ready() -> void:
	_suara = AudioStreamPlayer2D.new()
	_suara.volume_db = -14.0
	_suara.max_distance = 600.0
	add_child(_suara)
	_padam()
	_siklus()

func _process(delta: float) -> void:
	_t += delta
	if _nyala:
		papan.texture = TEX[int(_t * 6.0) % 2]
		papan.modulate = Color(1, 1, 1, 0.9 + 0.1 * sin(_t * 30.0))

func _padam() -> void:
	_nyala = false
	papan.texture = TEX[2]
	papan.modulate = Color(0.22, 0.28, 0.32, 0.85)
	cahaya.energy = 0.0

func _siklus() -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(tunda_awal + randf_range(padam_min, padam_maks)).timeout
	while is_inside_tree():
		# kedip saat menyala
		_suara.stream = BUNYI[randi() % 2]
		_suara.play()
		for i in 5:
			papan.texture = TEX[2 + i % 2]
			papan.modulate = Color(1, 1, 1, 0.9) if i % 2 == 0 else Color(0.4, 0.5, 0.55)
			cahaya.energy = 0.5 if i % 2 == 0 else 0.1
			await (Engine.get_main_loop() as SceneTree).create_timer(randf_range(0.05, 0.12)).timeout
		_nyala = true
		cahaya.energy = 0.55
		await (Engine.get_main_loop() as SceneTree).create_timer(randf_range(nyala_min, nyala_maks)).timeout
		# kedip saat padam
		_nyala = false
		for i in 4:
			papan.texture = TEX[3]
			papan.modulate = Color(0.7, 0.8, 0.85) if i % 2 == 0 else Color(0.22, 0.28, 0.32)
			cahaya.energy = 0.25 if i % 2 == 0 else 0.0
			await (Engine.get_main_loop() as SceneTree).create_timer(0.08).timeout
		_padam()
		await (Engine.get_main_loop() as SceneTree).create_timer(randf_range(padam_min, padam_maks)).timeout
