# Papan panah untuk type-combat controller (gaya Ayo Dance):
# menampilkan urutan arah D-Pad; pemain menekan arah yang sama berurutan.
# Dipakai Fight Mode Bab 1 dan CombatManager (demo/encounter).
extends Control

const WARNA_AKTIF := Color(0.98, 0.82, 0.35)
const WARNA_SELESAI := Color(0.35, 0.85, 0.45)
const WARNA_MENUNGGU := Color(0.55, 0.62, 0.66)
const WARNA_SALAH := Color(1.0, 0.35, 0.31)
const LEBAR := 20.0
const JARAK := 5.0
const TINGGI := 24.0

var _arah: Array = []
var _indeks := 0
var _salah_t := 0.0


func atur(daftar: Array, indeks := 0) -> void:
	_arah = daftar.duplicate()
	_indeks = indeks
	_salah_t = 0.0
	queue_redraw()


func set_indeks(i: int) -> void:
	_indeks = i
	queue_redraw()


## Kilat merah pada panah aktif saat pemain salah menekan arah.
func salah() -> void:
	_salah_t = 0.3
	queue_redraw()


func _process(d: float) -> void:
	if _salah_t > 0.0:
		_salah_t = maxf(_salah_t - d, 0.0)
		queue_redraw()


func _draw() -> void:
	var n := _arah.size()
	if n == 0:
		return
	var total := n * LEBAR + (n - 1) * JARAK
	var x0 := (size.x - total) * 0.5
	var y := (size.y - TINGGI) * 0.5
	for i in n:
		var warna := WARNA_MENUNGGU
		if i < _indeks:
			warna = WARNA_SELESAI
		elif i == _indeks:
			warna = WARNA_SALAH if _salah_t > 0.0 else WARNA_AKTIF
		var kotak := Rect2(Vector2(x0 + i * (LEBAR + JARAK), y), Vector2(LEBAR, TINGGI))
		draw_rect(kotak, Color(0.03, 0.05, 0.08, 0.82), true)
		draw_rect(kotak, Color(warna.r, warna.g, warna.b, 0.55), false, 1.0)
		_gambar_arah(kotak.get_center(), String(_arah[i]), warna)


func _gambar_arah(t: Vector2, arah: String, warna: Color) -> void:
	var r := 6.5
	match arah:
		"atas":
			draw_colored_polygon(PackedVector2Array([
				t + Vector2(0, -r), t + Vector2(-r * 0.82, r * 0.72), t + Vector2(r * 0.82, r * 0.72)
			]), warna)
		"bawah":
			draw_colored_polygon(PackedVector2Array([
				t + Vector2(0, r), t + Vector2(-r * 0.82, -r * 0.72), t + Vector2(r * 0.82, -r * 0.72)
			]), warna)
		"kiri":
			draw_colored_polygon(PackedVector2Array([
				t + Vector2(-r, 0), t + Vector2(r * 0.72, -r * 0.82), t + Vector2(r * 0.72, r * 0.82)
			]), warna)
		"kanan":
			draw_colored_polygon(PackedVector2Array([
				t + Vector2(r, 0), t + Vector2(-r * 0.72, -r * 0.82), t + Vector2(-r * 0.72, r * 0.82)
			]), warna)
