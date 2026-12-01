# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Simpul energi puzzle Resonansi (Bab 1 Adegan 5). Diatur oleh adegan5_pintu_rimba.gd.
#   atur(nyala, siap): siap = simpul berikutnya di jalur aliran -> berdenyut & menunggu [E].
# Anak node: Gambar (Sprite2D), Cahaya (PointLight2D), Area (Area2D), Prompt (Sprite2D).
extends Node2D

signal disentuh(simpul)

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")

@export var nomor := 1
@export var tekstur_mati: Texture2D
@export var tekstur_nyala: Texture2D

var nyala := false
var siap := false
var _dekat := false
var _t := 0.0

@onready var gambar: Sprite2D = $Gambar
@onready var cahaya: PointLight2D = $Cahaya
@onready var prompt: CanvasItem = $Prompt

func _ready() -> void:
	Aksi.pastikan()
	var area := $Area as Area2D
	area.body_entered.connect(func(b: Node) -> void: _atur_dekat(b, true))
	area.body_exited.connect(func(b: Node) -> void: _atur_dekat(b, false))
	atur(false, false)

func _atur_dekat(b: Node, dekat: bool) -> void:
	if Aksi.pemain(b):
		_dekat = dekat
		prompt.visible = _dekat and siap

func atur(nyala_baru: bool, siap_baru: bool) -> void:
	nyala = nyala_baru
	siap = siap_baru
	gambar.texture = tekstur_nyala if (nyala or siap) else tekstur_mati
	prompt.visible = _dekat and siap

func _process(delta: float) -> void:
	_t += delta
	var target := 0.0
	if nyala:
		target = 1.1 + 0.15 * sin(_t * 3.0)
		gambar.modulate = Color(1.3, 1.5, 1.3)
	elif siap:
		var d := 0.5 + 0.5 * sin(_t * 7.0)      # berdenyut: menunggu disentuh
		target = 0.3 + 0.6 * d
		gambar.modulate = Color(0.7, 0.8, 0.7).lerp(Color(1.2, 1.4, 1.2), d)
	else:
		gambar.modulate = Color(0.75, 0.75, 0.78)
	cahaya.energy = lerpf(cahaya.energy, target, 0.15)

func _unhandled_input(e: InputEvent) -> void:
	if siap and _dekat and e.is_action_pressed("interaksi") and not e.is_echo() and not Aksi.terkunci(self):
		get_viewport().set_input_as_handled()
		disentuh.emit(self)

## Dipakai alat uji: menyentuh simpul tanpa input.
func sentuh() -> void:
	if siap:
		disentuh.emit(self)
