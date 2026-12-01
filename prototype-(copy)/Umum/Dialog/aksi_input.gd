# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Menambahkan aksi input sesuai GDD bila belum ada di Project Settings:
#   "interaksi" = E (Interaksi / Resonansi), "baca" = R (Membaca Petunjuk), "pindai" = Q (Pemindai Nara)
extends RefCounted

static func pastikan() -> void:
	_tambah("interaksi", KEY_E)
	_tambah("baca", KEY_R)
	_tambah("pindai", KEY_Q)
	_tambah("jurnal", KEY_J)

static func _tambah(nama: String, tombol: Key) -> void:
	if InputMap.has_action(nama):
		return
	InputMap.add_action(nama)
	var ev := InputEventKey.new()
	ev.physical_keycode = tombol
	InputMap.action_add_event(nama, ev)

static func pemain(body: Node) -> bool:
	return body is CharacterBody2D and body.name == "Player"

static func terkunci(_node: Node = null) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.current_scene == null:
		return false
	var p := tree.current_scene.find_child("Player", true, false) as Node
	if p == null:
		return false
	return (not p.is_physics_processing()) or bool(p.get("terkunci"))
