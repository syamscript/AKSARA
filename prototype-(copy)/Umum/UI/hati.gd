# Hati piksel 9x8 untuk nyawa Aksa (digambar dengan kode, tanpa aset).
extends Control

const POLA := [
	".XX...XX.",
	"XXXX.XXXX",
	"XXXXXXXXX",
	"XXXXXXXXX",
	".XXXXXXX.",
	"..XXXXX..",
	"...XXX...",
	"....X....",
]
var penuh := true
var warna := Color(0.95, 0.3, 0.3)

func _init() -> void:
	custom_minimum_size = Vector2(9, 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var isi := warna if penuh else Color(0.22, 0.2, 0.2)
	for y in POLA.size():
		var baris: String = POLA[y]
		for x in baris.length():
			if baris[x] == "X":
				draw_rect(Rect2(x, y, 1, 1), isi)
	if penuh:
		draw_rect(Rect2(2, 1, 1, 1), Color(1, 0.85, 0.85))   # kilau kecil
