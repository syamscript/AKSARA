# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# AKAR PENYAPU (Bab 2 Adegan 5, naskah: "menghindari akar yang bergerak"). Akar menggantung dari plafon,
# berayun bolak-balik menyapu lantai. Ujungnya mendorong Aksa mundur (tanpa HP); bisa dilompati atau dihindari (Shift).
# Origin = titik gantung. Anak: Akar (Line2D lurus ke bawah sepanjang `panjang`), Ujung (Area2D di ujung).
extends Node2D

@export var sudut := 1.0                 # radian, simpangan maksimum
@export var periode := 2.4
@export var fase := 0.0

var _t := 0.0

@onready var ujung: Area2D = $Ujung

func _ready() -> void:
	_t = fase
	ujung.body_entered.connect(_kena)

func _physics_process(delta: float) -> void:
	_t += delta
	rotation = sin(_t * TAU / periode) * sudut

func _kena(b: Node) -> void:
	if b.name != "Player" or not b.has_method("dorong_mundur"):
		return
	if b.get("menghindar"):
		return
	b.dorong_mundur(ujung.global_position.x, 260.0)
