# Autoload: menyimpan mode kontrol, memasang tombol controller ke InputMap,
# dan menyediakan teks prompt yang mengikuti mode aktif.
extends Node

const FILE_PENGATURAN := "user://pengaturan_input.cfg"

signal mode_berubah(mode: String)
signal koneksi_berubah(ada_controller: bool)

# Mode disimpan sebagai String agar mudah dibaca di file .cfg.
# Nilai yang valid: "keyboard" atau "controller".
var mode: String = "keyboard"

# Tombol keyboard bawaan untuk action yang belum ada di project.godot.
const AKSI_KEYBOARD := {
	"interaksi": KEY_E,
	"baca": KEY_R,
	"pindai": KEY_Q,
	"jurnal": KEY_J,
	"resonansi": KEY_K,
	"pause": KEY_ESCAPE,
	"kiri": KEY_A,
	"kanan": KEY_D,
	"lompat": KEY_SPACE,
	"lari": KEY_SHIFT,
}

# Peta tombol controller.
# "axis" memakai JOY_AXIS_..., "tombol" memakai JOY_BUTTON_...
const PETA_JOYPAD := {
	"kiri": [
		{"tipe": "axis", "sumbu": JOY_AXIS_LEFT_X, "nilai": -1.0},
		{"tipe": "tombol", "tombol": JOY_BUTTON_DPAD_LEFT},
	],
	"kanan": [
		{"tipe": "axis", "sumbu": JOY_AXIS_LEFT_X, "nilai": 1.0},
		{"tipe": "tombol", "tombol": JOY_BUTTON_DPAD_RIGHT},
	],
	"lompat": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_A},
	],
	"lari": [
		{"tipe": "axis", "sumbu": JOY_AXIS_TRIGGER_RIGHT, "nilai": 1.0},
	],
	"dash": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_B},
	],
	"interaksi": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_X},
	],
	"baca": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_LEFT_SHOULDER},
	],
	"pindai": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_Y},
	],
	"jurnal": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_RIGHT_SHOULDER},
	],
	"resonansi": [
		{"tipe": "axis", "sumbu": JOY_AXIS_TRIGGER_LEFT, "nilai": 1.0},
	],
	"pause": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_START},
	],
}

const LABEL_KEYBOARD := {
	"gerak": "A / D",
	"lompat": "Spasi",
	"lanjut": "Spasi / Enter",
	"lari": "Shift",
	"dash": "Shift",
	"interaksi": "E",
	"baca": "R",
	"pindai": "Q",
	"jurnal": "J",
	"resonansi": "K / Klik Kiri",
	"pause": "Esc",
	"pilih": "W / S",
	"batal": "Esc",
}

const LABEL_CONTROLLER := {
	"gerak": "Stik / D-Pad",
	"lompat": "A",
	"lanjut": "A",
	"lari": "RT",
	"dash": "B",
	"interaksi": "X",
	"baca": "LB",
	"pindai": "Y",
	"jurnal": "RB",
	"resonansi": "LT",
	"pause": "Start",
	"pilih": "D-Pad",
	"batal": "B",
}

func _ready() -> void:
	_muat()
	_pastikan_aksi()
	_pastikan_ui_joypad()
	# Default keyboard+mouse; otomatis pindah ke controller bila stik tersambung.
	set_mode("controller" if ada_controller() else "keyboard")
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

# ---------------------------------------------------------------- mode

func apakah_controller() -> bool:
	return mode == "controller"

func nama_mode() -> String:
	return "CONTROLLER (STIK)" if mode == "controller" else "KEYBOARD + MOUSE"

func set_mode(m: String) -> void:
	var baru := "controller" if m == "controller" else "keyboard"
	if baru == mode:
		_terapkan()
		return
	mode = baru
	_simpan()
	_terapkan()
	mode_berubah.emit(mode)

func ada_controller() -> bool:
	return not Input.get_connected_joypads().is_empty()

func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	# Stik dicolok -> controller; dicabut -> kembali keyboard+mouse.
	set_mode("controller" if ada_controller() else "keyboard")
	koneksi_berubah.emit(ada_controller())

# ---------------------------------------------------------------- simpan / muat

func _muat() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FILE_PENGATURAN) != OK:
		return
	var tersimpan := String(cfg.get_value("input", "mode", "keyboard"))
	mode = "controller" if tersimpan == "controller" else "keyboard"

func _simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("input", "mode", mode)
	cfg.save(FILE_PENGATURAN)

# ---------------------------------------------------------------- InputMap

# Membuat action yang belum ada, lengkap dengan tombol keyboard.
func _pastikan_aksi() -> void:
	for nama in AKSI_KEYBOARD:
		if InputMap.has_action(nama):
			continue
		InputMap.add_action(nama)
		var ev := InputEventKey.new()
		ev.physical_keycode = AKSI_KEYBOARD[nama]
		InputMap.action_add_event(nama, ev)

	# Gelombang Resonansi juga bisa klik kiri.
	if InputMap.has_action("resonansi"):
		var ada_mouse := false
		for ev in InputMap.action_get_events("resonansi"):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
				ada_mouse = true
				break
		if not ada_mouse:
			var m := InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			InputMap.action_add_event("resonansi", m)

# Godot tidak memasang tombol gamepad untuk ui_accept/ui_cancel di proyek ini,
# jadi tambahkan A (konfirmasi) dan B (batal) secara manual agar controller bisa
# menekan tombol dialog, menu, dan papan huruf Fight Mode. Selalu dipasang tanpa
# tergantung mode, supaya controller tetap bisa memilih "Controller" di awal.
func _pastikan_ui_joypad() -> void:
	var peta := {
		"ui_accept": JOY_BUTTON_A,
		"ui_cancel": JOY_BUTTON_B,
	}
	for nama in peta:
		if not InputMap.has_action(nama):
			InputMap.add_action(nama)
		var btn: int = int(peta[nama])
		var sudah := false
		for ev in InputMap.action_get_events(nama):
			if ev is InputEventJoypadButton and ev.button_index == btn:
				sudah = true
				break
		if not sudah:
			var tombol := InputEventJoypadButton.new()
			tombol.button_index = btn
			tombol.device = -1
			InputMap.action_add_event(nama, tombol)

# Memasang / melepas event joypad sesuai mode.
func _terapkan() -> void:
	for nama in PETA_JOYPAD:
		if not InputMap.has_action(nama):
			InputMap.add_action(nama)

		# Hapus hanya event joypad; tombol keyboard tetap dipertahankan.
		var acara := InputMap.action_get_events(nama).duplicate()
		for ev in acara:
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				InputMap.action_erase_event(nama, ev)

		if mode == "controller":
			for cfg in PETA_JOYPAD[nama]:
				InputMap.action_add_event(nama, _buat_event(cfg))

		InputMap.action_set_deadzone(nama, 0.25)

func _buat_event(cfg: Dictionary) -> InputEvent:
	if String(cfg.get("tipe", "")) == "axis":
		var ev := InputEventJoypadMotion.new()
		ev.axis = int(cfg.get("sumbu", JOY_AXIS_LEFT_X)) as JoyAxis
		ev.axis_value = float(cfg.get("nilai", 1.0))
		ev.device = -1
		return ev

	var tombol := InputEventJoypadButton.new()
	tombol.button_index = int(cfg.get("tombol", JOY_BUTTON_A)) as JoyButton
	tombol.device = -1
	return tombol

# ---------------------------------------------------------------- teks prompt

func teks(aksi: String) -> String:
	var tabel := LABEL_CONTROLLER if mode == "controller" else LABEL_KEYBOARD
	return "[%s]" % String(tabel.get(aksi, aksi))

func prompt(aksi: String, label: String) -> String:
	return "%s %s" % [teks(aksi), label]

func daftar_kontrol() -> Array:
	if mode == "controller":
		return [
			["Stik / D-Pad", "Bergerak"],
			["A", "Lompat (lagi di udara: ganda)"],
			["RT", "Lari / Sprint"],
			["B", "Menghindar / Dash"],
			["X", "Interaksi"],
			["LB", "Baca"],
			["Y", "Pindai Nara"],
			["RB", "Jurnal arsip"],
			["LT", "Gelombang Resonansi (Bab 2)"],
			["D-Pad kiri/kanan", "Fight Mode: tekan panah"],
			["Start", "Jeda"],
			["D-Pad + A", "Pilih dialog / menu"],
		]
	return [
		["A / D", "Bergerak"],
		["Spasi / W", "Lompat (lagi di udara: ganda)"],
		["A/D dua kali, tahan Shift", "Lari"],
		["Ketuk Shift", "Menghindar"],
		["E", "Interaksi"],
		["R", "Petunjuk"],
		["Q", "Pemindai Nara"],
		["J", "Jurnal arsip"],
		["K / Klik kiri", "Gelombang Resonansi (Bab 2)"],
		["Esc", "Jeda"],
	]
