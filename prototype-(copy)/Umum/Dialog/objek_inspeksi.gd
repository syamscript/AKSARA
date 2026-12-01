# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Titik inspeksi opsional di area transit: menampilkan percakapan pendek saat dipakai (E) atau dipindai (Q).
extends "res://Umum/Dialog/objek_interaktif.gd"

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")

@export var baris: Array[String] = []

func _ready() -> void:
	super._ready()
	dipakai.connect(_inspeksi)

func _inspeksi() -> void:
	if baris.size() > 0:
		await Percakapan.putar(self, baris)
