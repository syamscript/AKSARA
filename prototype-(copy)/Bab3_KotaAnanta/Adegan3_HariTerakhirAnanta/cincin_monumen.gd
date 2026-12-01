# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Lingkaran monumen yang mengelilingi kristal (naskah Adegan 3: "monumen berbentuk lingkaran yang mengelilingi kristal besar").
# BENTUK SEDERHANA YANG DIGAMBAR SCRIPT (busur + titik), bukan aset gambar.
# Tim boleh mengganti node ini dengan sprite lingkaran bermotif aksara (lihat SPEK_ADEGAN3.md).
extends Node2D

@export var jari := Vector2(40, 60)          # elips (lebar, tinggi)
@export var warna_redup := Color(0.54, 0.42, 0.2, 0.75)   # #8a6a33 emas redup (palet relief)
@export var warna_nyala := Color(0.88, 0.72, 0.38, 1.0)   # #e0b860 emas menyala
var nyala := 0.0:            # 0..1
	set(v):
		nyala = v
		queue_redraw()
var simpul_aktif := [false, false, false]   # titik kiri, atas, kanan (tiga jalur)
var _putar := 0.0

func _process(delta: float) -> void:
	_putar += delta * (0.15 + nyala * 0.6)
	queue_redraw()

func _draw() -> void:
	var w := warna_redup.lerp(warna_nyala, nyala)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, jari.y / jari.x))
	# 6 busur dengan celah, berputar pelan
	for i in 6:
		var a := _putar + i * TAU / 6.0
		draw_arc(Vector2.ZERO, jari.x, a, a + TAU / 6.0 - 0.28, 10, w, 2.0)
	draw_arc(Vector2.ZERO, jari.x - 5.0, 0.0, TAU, 32, Color(w, w.a * 0.35), 1.0)
	# tiga titik simpul (kiri, atas, kanan)
	var sudut := [PI, -PI / 2.0, 0.0]
	for i in 3:
		var p: Vector2 = Vector2(cos(sudut[i]), sin(sudut[i])) * jari.x
		var c := warna_nyala if simpul_aktif[i] else warna_redup
		draw_rect(Rect2(p - Vector2(2.5, 2.5), Vector2(5, 5)), c)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
