# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Kabel putus yang memercik (rintangan Adegan 2, pengganti "menghindar rintangan" di naskah).
# Siklus: menyala `lama_nyala` detik, padam `lama_padam` detik. Lewat saat padam.
# Tersentuh saat menyala: Aksa terdorong mundur + layar berkedip. TIDAK ADA HP (proyek tanpa pertarungan).
# Menghindar (ketuk Shift) tepat saat melintas = lolos tanpa terdorong.
# Anak: Tali (Line2D), Percikan (AnimatedSprite2D), Cahaya (PointLight2D), Area (Area2D).
extends Node2D

const BUNYI_ZAP := [preload("res://SFX/Environment/electric_zap_01.wav"), preload("res://SFX/Environment/electric_zap_02.wav")]

@export var lama_nyala := 1.5
@export var lama_padam := 1.0
@export var fase := 0.0                  # geser siklus supaya dua kabel tidak serempak

@onready var percikan: AnimatedSprite2D = $Percikan
@onready var cahaya: PointLight2D = $Cahaya
@onready var area: Area2D = $Area

var menyala := false
var _t := 0.0
var _jeda_kena := 0.0
var _suara: AudioStreamPlayer2D
var _dengung: AudioStreamPlayer2D

func _ready() -> void:
	add_to_group("rintangan")
	_t = fase
	_suara = AudioStreamPlayer2D.new()
	_suara.volume_db = -8.0
	_suara.max_distance = 500.0
	add_child(_suara)
	_dengung = AudioStreamPlayer2D.new()
	_dengung.stream = preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
	_dengung.volume_db = -22.0
	_dengung.pitch_scale = 1.8
	_dengung.max_distance = 300.0
	_dengung.position = percikan.position
	add_child(_dengung)

func _process(delta: float) -> void:
	_t += delta
	_jeda_kena = maxf(_jeda_kena - delta, 0.0)
	var siklus := fmod(_t, lama_nyala + lama_padam)
	var baru := siklus < lama_nyala
	if baru != menyala:
		menyala = baru
		if menyala:
			_suara.stream = BUNYI_ZAP[randi() % 2]
			_suara.play()
			_dengung.play()
		else:
			_dengung.stop()
	# peringatan 0,3 detik sebelum menyala: percikan kecil
	var hampir := not menyala and siklus > lama_nyala + lama_padam - 0.3
	percikan.visible = menyala or hampir
	percikan.scale = Vector2.ONE * (1.4 if menyala else 0.6)
	cahaya.energy = (0.9 + 0.3 * sin(_t * 40.0)) if menyala else (0.25 if hampir else 0.0)
	if menyala and _jeda_kena <= 0.0:
		for b in area.get_overlapping_bodies():
			_kena(b)

func _kena(b: Node) -> void:
	if not b.has_method("dorong_mundur"):
		return
	if b.get("menghindar"):
		return
	_jeda_kena = 0.6
	b.dorong_mundur(global_position.x)
	_suara.stream = BUNYI_ZAP[randi() % 2]
	_suara.play()
	_kilat_layar()

func _kilat_layar() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = Color(1, 0.95, 0.7, 0.45)
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	get_tree().current_scene.add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.25)
	tw.tween_callback(lapis.queue_free)
