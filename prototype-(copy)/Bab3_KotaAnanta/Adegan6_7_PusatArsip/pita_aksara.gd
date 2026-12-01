# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# "Aksara emas yang berputar di permukaan" pilar pusat arsip.
# SEMENTARA: garis & titik emas yang bergeser (BENTUK SEDERHANA digambar script, BUKAN huruf aksara).
# SLOT TIM: isi `tekstur_tim` dengan pita aksara emas (PNG transparan, tinggi = tinggi baris) -> ditampilkan berulang & bergeser.
extends Node2D

@export var lebar := 70.0
@export var tinggi := 250.0
@export var jarak_baris := 22.0
@export var kecepatan := 14.0
@export var tekstur_tim: Texture2D
@export var warna := Color(0.95, 0.75, 0.35, 0.9)
var terang := 0.5:
	set(v):
		terang = v
		queue_redraw()
var _geser := 0.0

func _process(delta: float) -> void:
	_geser += delta * kecepatan * (0.6 + terang)
	queue_redraw()

func _draw() -> void:
	var w := Color(warna, warna.a * (0.35 + 0.65 * terang))
	var baris := int(tinggi / jarak_baris)
	for b in baris:
		var y := b * jarak_baris
		var arah := 1.0 if b % 2 == 0 else -1.0
		if tekstur_tim:
			var tw := float(tekstur_tim.get_width())
			var x0 := fposmod(_geser * arah, tw) - tw
			var x := x0
			while x < lebar:
				draw_texture(tekstur_tim, Vector2(x - lebar / 2.0, y), Color(1, 1, 1, w.a))
				x += tw
			continue
		# pola sementara: ruas pendek + titik, bergeser seperti pita yang berputar mengelilingi pilar
		var x := fposmod(_geser * arah + b * 9.0, 18.0) - 18.0
		while x < lebar:
			var px := x - lebar / 2.0
			if px > -lebar / 2.0 and px < lebar / 2.0 - 6.0:
				draw_line(Vector2(px, y), Vector2(px + 6.0, y), w, 2.0)
				draw_rect(Rect2(px + 9.0, y - 1.0, 2.0, 2.0), w)
			x += 18.0
