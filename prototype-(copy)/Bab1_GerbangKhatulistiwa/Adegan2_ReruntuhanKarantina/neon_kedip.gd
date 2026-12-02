# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Lampu neon plafon yang berkedip mati-nyala tidak beraturan (naskah Bab 1 Adegan 2:
# "lampu neon yang berkedip mati-nyala"). Anak: Tabung (Sprite2D), Cahaya (PointLight2D).
extends Node2D

const BUNYI := [preload("res://SFX/Environment/neon_flicker_01.wav"), preload("res://SFX/Environment/neon_flicker_02.wav")]

@export var mati_total := false          # tabung rusak: hanya sesekali menyala sekejap
@export var energi := 0.75
@export var bunyi := true

@onready var tabung: CanvasItem = $Tabung
@onready var cahaya: PointLight2D = $Cahaya

var _nyala := true
var _sisa := 0.0
var _suara: AudioStreamPlayer2D

func _ready() -> void:
	energi = cahaya.energy
	_suara = AudioStreamPlayer2D.new()
	_suara.volume_db = -16.0
	_suara.max_distance = 420.0
	add_child(_suara)
	_sisa = randf_range(0.2, 3.0)
	_atur(not mati_total)

func _process(delta: float) -> void:
	_sisa -= delta
	if _sisa > 0.0:
		return
	if mati_total:
		# sesekali menyala sekejap lalu padam lagi
		_atur(not _nyala)
		_sisa = randf_range(0.04, 0.1) if _nyala else randf_range(2.5, 6.0)
	else:
		_atur(not _nyala)
		if _nyala:
			_sisa = randf_range(1.2, 4.5)
		else:
			_sisa = randf_range(0.05, 0.18) if randf() < 0.75 else randf_range(0.4, 1.0)
	if bunyi and randf() < 0.35:
		_suara.stream = BUNYI[randi() % 2]
		_suara.play()

func _atur(ya: bool) -> void:
	_nyala = ya
	cahaya.energy = energi if ya else 0.0
	tabung.modulate = Color(1.3, 1.35, 1.4) if ya else Color(0.35, 0.37, 0.4)
