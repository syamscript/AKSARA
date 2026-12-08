# Objek interaktif serba guna untuk adegan:
#   - tombol = "interaksi" (E): pemain di dalam anak node "Area" lalu menekan E -> sinyal `dipakai`
#   - tombol = "pindai"  (Q): gelombang pindai Nara mengenai objek ini -> sinyal `dipakai`
# Anak node "Prompt" (Sprite2D) ditampilkan saat pemain dekat dan objek `aktif`.
# Nara memakai meta "titik_nara" dan "petunjuk" (lihat Umum/Nara/nara.gd).
extends Node2D

signal dipakai
signal terpindai

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")

@export_enum("interaksi", "pindai", "baca") var tombol := "interaksi"
@export var aktif := true                 # objek bisa dimatikan sampai adegan siap
@export var sekali := true
@export var titik_nara := Vector2(0, -80)
@export var petunjuk: Array[String] = []

var selesai := false
var _dekat := false

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", titik_nara)
	if petunjuk.size() > 0:
		set_meta("petunjuk", petunjuk)
	Aksi.pastikan()
	var area := get_node_or_null("Area") as Area2D
	if area:
		area.body_entered.connect(func(b: Node) -> void: _atur_dekat(b, true))
		area.body_exited.connect(func(b: Node) -> void: _atur_dekat(b, false))
	_perbarui_prompt()

func _atur_dekat(b: Node, dekat: bool) -> void:
	if Aksi.pemain(b):
		_dekat = dekat
		_perbarui_prompt()

func _perbarui_prompt() -> void:
	# Ikon tombol di lingkungan disembunyikan secara visual, tetapi status
	# visible tetap dipakai tutorial untuk mendeteksi pemain sedang dekat.
	var p := get_node_or_null("Prompt") as CanvasItem
	if p:
		p.visible = _dekat and aktif and not (sekali and selesai)
		p.modulate.a = 0.0


## Dipakai tutorial untuk tahu apakah pemain sedang dekat objek ini.
func sedang_dekat() -> bool:
	return _dekat and aktif and not (sekali and selesai)

func atur_aktif(ya: bool) -> void:
	aktif = ya
	_perbarui_prompt()

func _unhandled_input(e: InputEvent) -> void:
	if Aksi.terkunci(self):
		return
	if (tombol == "interaksi" or tombol == "baca") and _dekat and e.is_action_pressed(tombol):
		_pakai()

## Dipanggil Nara saat gelombang pindai mengenai objek ini.
func dipindai() -> void:
	terpindai.emit()
	if tombol == "pindai":
		_pakai()

func reset() -> void:
	selesai = false
	_perbarui_prompt()

func _pakai() -> void:
	if not aktif or (sekali and selesai):
		return
	selesai = true
	_perbarui_prompt()
	dipakai.emit()

func sudah_selesai() -> bool:
	return selesai or not aktif
