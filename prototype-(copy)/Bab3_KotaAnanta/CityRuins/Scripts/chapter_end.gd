# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends Area2D
## End of the chapter (Underground Entrance). Connect `chapter_finished`
## to your GameManager / scene transition.

signal chapter_finished

var _done := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _done or not (body is CharacterBody2D):
		return
	_done = true
	chapter_finished.emit()
	print("[CityRuins] chapter finished")
