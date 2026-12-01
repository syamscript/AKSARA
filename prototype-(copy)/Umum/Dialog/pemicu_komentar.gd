# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Area sekali pakai: saat Aksa masuk, ALYA / NARA mengucapkan baris-baris berurutan.
# Format tiap baris: "ALYA|teks" atau "NARA|teks"
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")

@export var baris: Array[String] = []
@export var syarat: NodePath            # opsional: node dengan properti `aktif` yang harus true (mis. terminal)
var _sudah := false

func _ready() -> void:
	$AreaPemicu.body_entered.connect(_masuk)

func _masuk(b: Node) -> void:
	if _sudah or not Aksi.pemain(b):
		return
	if not syarat.is_empty():
		var n := get_node_or_null(syarat)
		if n and not n.get("aktif"):
			return
	_sudah = true
	await Percakapan.putar(self, baris)
