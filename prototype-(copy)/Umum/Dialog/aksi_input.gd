# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Menambahkan aksi input sesuai GDD bila belum ada di Project Settings:
#   "interaksi" = E (Interaksi / Resonansi), "baca" = R (Membaca Petunjuk), "pindai" = Q (Pemindai Nara)
extends RefCounted

static func pastikan() -> void:
	_tambah("interaksi", KEY_E)
	_tambah("baca", KEY_R)
	_tambah("pindai", KEY_Q)

static func _tambah(nama: String, tombol: Key) -> void:
	if InputMap.has_action(nama):
		return
	InputMap.add_action(nama)
	var ev := InputEventKey.new()
	ev.physical_keycode = tombol
	InputMap.action_add_event(nama, ev)

static func pemain(body: Node) -> bool:
	return body is CharacterBody2D and body.name == "Player"
