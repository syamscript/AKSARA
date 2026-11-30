# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends PointLight2D
## Old technology that still sputters: random flicker on a cyan light.

@export var base_energy: float = 0.55
@export var flicker_chance: float = 0.04

var _t := 0.0


func _ready() -> void:
	base_energy = energy


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = randf_range(0.05, 0.2)
	energy = base_energy * (0.15 if randf() < flicker_chance else randf_range(0.85, 1.05))
