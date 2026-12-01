# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
extends Node2D

var menyala := false

func nyalakan() -> void:
	if menyala:
		return
	menyala = true
	$Mati.visible = false
	$Nyala.visible = true
	var c := PointLight2D.new()
	c.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	c.color = Color(1.0, 0.86, 0.6)
	c.texture_scale = 2.2
	c.position = Vector2(0, 30)
	c.energy = 0.0
	add_child(c)
	create_tween().tween_property(c, "energy", 0.7, 0.25)
