# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
extends Node2D

var menyala := false

func nyalakan() -> void:
	if menyala:
		return
	menyala = true
	$Mati.visible = false
	$Aktif.visible = true
	var c := PointLight2D.new()
	c.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	c.color = Color(0.35, 0.95, 0.9)
	c.texture_scale = 1.6
	c.position = Vector2(0, -80)
	c.energy = 0.0
	add_child(c)
	create_tween().tween_property(c, "energy", 0.6, 0.4)
