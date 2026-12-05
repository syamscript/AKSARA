# Gerak aman untuk adegan yang memindahkan Aksa dengan tween (sinematik, berguling, HINDAR):
# tween mengubah posisi langsung sehingga bisa MENEMBUS dinding. dx_aman() memotong jarak di dinding terdekat.
# Pakai: const GerakAman = preload("res://Umum/Gerak/gerak_aman.gd")
#        var dx := GerakAman.dx_aman(_pemain, x_tujuan - x_sekarang)
extends RefCounted

## Jarak horizontal terjauh (<= dx) yang bisa ditempuh tubuh tanpa menabrak dinding.
## Uji dari 3 px di atas posisi sekarang supaya lantai tidak dianggap penghalang.
static func dx_aman(tubuh: CharacterBody2D, dx: float, jarak_tepi := 2.0) -> float:
	if tubuh == null or absf(dx) < 0.5:
		return dx
	var awal := tubuh.global_transform.translated(Vector2(0, -3))
	var hasil := KinematicCollision2D.new()
	if tubuh.test_move(awal, Vector2(dx, 0), hasil, 0.08):
		var jalan := hasil.get_travel().x
		if absf(jalan) <= jarak_tepi:
			return 0.0
		return jalan - signf(dx) * jarak_tepi
	return dx
