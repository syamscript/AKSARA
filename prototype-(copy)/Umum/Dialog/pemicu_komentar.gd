# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Area sekali pakai: saat Aksa masuk, ALYA / NARA mengucapkan baris-baris berurutan.
# Format tiap baris: "ALYA|teks" atau "NARA|teks"
extends Node2D

@export var baris: Array[String] = []
@export var syarat: NodePath            # opsional: node dengan properti `aktif` yang harus true (mis. terminal)
var _sudah := false

func _ready() -> void:
	$AreaPemicu.body_entered.connect(_masuk)

func _masuk(b: Node) -> void:
	if _sudah or not (b is CharacterBody2D and b.name == "Player"):
		return
	if not syarat.is_empty():
		var n := get_node_or_null(syarat)
		if n and not n.get("aktif"):
			return
	_sudah = true
	for item in baris:
		var p := item.split("|")
		if p[0] == "ALYA":
			var alya = get_tree().get_first_node_in_group("alya")
			if alya:
				await alya.bicara(p[1])
		else:
			var nara = get_tree().get_first_node_in_group("nara")
			if nara:
				nara.bicara(p[1], 2.8)
				while nara.sibuk():
					await (Engine.get_main_loop() as SceneTree).process_frame
