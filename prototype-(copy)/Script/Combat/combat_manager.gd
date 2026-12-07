class_name CombatManager
extends Node

const PapanArah = preload("res://Script/Combat/papan_arah.gd")

## State machine typing combat. Tidak menyentuh node lain / animasi.
## Keyboard: mengetik huruf A-Z. Controller: menekan urutan arah D-Pad
## (papan panah gaya Ayo Dance) lewat type_arah().
## Aturan: fase ganjil = BERTAHAN (DEFENSE), fase genap = SERANG (PUNCH/KICK bergantian).
## Tiap fase punya batas waktu; habis waktu = OnWordFailed().

signal turn_started(turn: int, phase: int, target_word: String)
signal typed_changed(typed_index: int)
signal input_error(letter: String, expected: String)
signal hp_changed(player_hp: int, monster_hp: int)
signal combat_ended(player_won: bool)
signal word_resolved(success: bool, phase: int, word: String)  # untuk animasi karakter

enum Phase { DEFEND, ATTACK, TRANSITION, FINISHED }

const PLAYER_MAX_HP := 3
const MONSTER_MAX_HP := 5
const DEFENSE_WORD := "DEFENSE"
const ATTACK_WORDS := ["PUNCH", "KICK"]
const DAFTAR_ARAH := ["kiri", "kanan"]

@export var phase_duration := 3.0  # batas waktu mengetik per fase (detik)
## Pengaturan per pertemuan (default = perilaku awal: DEFENSE / PUNCH-KICK, HP 3 lawan 5).
@export var kata_bertahan := DEFENSE_WORD
@export var kata_serang: Array[String] = ["PUNCH", "KICK"]
@export var hp_pemain_maks := PLAYER_MAX_HP
@export var hp_monster_maks := MONSTER_MAX_HP
## Mode latihan: kesalahan tidak mengurangi HP pemain (pertarungan tidak bisa kalah).
@export var tanpa_kalah := false
## false = huruf dibaca oleh node lain (mis. pengendali Fight Mode) lewat type_character().
@export var baca_keyboard := true
## Bila true, mode controller aktif, dan baca_keyboard juga true, CombatManager
## membuat papan panah sendiri supaya pertarungan bisa dimainkan tanpa keyboard.
## Fight Mode Bab 1 memakai papan buatannya sendiri (baca_keyboard = false), jadi
## papan ini tidak muncul dobel.
@export var papan_controller := true
## Jumlah panah per kata di mode controller. Nilai ini TETAP: 5 panah untuk
## setiap kata, tidak peduli panjang katanya (DEFENSE 7 huruf pun 5 panah).
## Isi 0 = ikut panjang kata.
@export var maks_panah := 5
@export var transition_delay := 1.0  # jeda sebelum fase berikutnya (detik)

var player_hp := PLAYER_MAX_HP
var monster_hp := MONSTER_MAX_HP
var phase: int = Phase.DEFEND
var turn := 0
var target_word := ""
var typed_index := 0

var _attack_count := 0
var _timer: Timer
var _lapisan_papan: CanvasLayer
var _papan_arah
var _info_papan: Label
var _arah_target: Array[String] = []
var _sumbu_netral := true


func _ready() -> void:
	set_process_unhandled_input(baca_keyboard)
	_siapkan_papan_controller()


## Papan panah untuk controller. Dibuat bila CombatManager sendiri yang membaca
## input (baca_keyboard = true); hanya ditampilkan saat mode controller aktif.
## Fight Mode Bab 1 memakai baca_keyboard = false + papan sendiri, jadi tidak dobel.
func _siapkan_papan_controller() -> void:
	if not baca_keyboard or not papan_controller:
		return

	_lapisan_papan = CanvasLayer.new()
	_lapisan_papan.layer = 40
	add_child(_lapisan_papan)

	var akar := Control.new()
	akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lapisan_papan.add_child(akar)

	var info := Label.new()
	info.text = "D-Pad kiri/kanan: tekan panah"
	info.add_theme_font_size_override("font_size", 6)
	info.add_theme_color_override("font_color", Color(0.7, 0.8, 0.85))
	info.position = Vector2(168, 222)
	info.size = Vector2(240, 10)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	akar.add_child(info)

	_papan_arah = PapanArah.new()
	_papan_arah.position = Vector2(168, 234)
	_papan_arah.size = Vector2(240, 26)
	_papan_arah.visible = false
	akar.add_child(_papan_arah)
	info.visible = false
	_info_papan = info

	turn_started.connect(func(_t, _p, _w) -> void:
		_papan_arah.atur(_arah_target, 0)
		_tampilkan_papan(true))
	typed_changed.connect(func(i) -> void: _papan_arah.set_indeks(i))
	input_error.connect(func(_l, _e) -> void: _papan_arah.salah())
	word_resolved.connect(func(_s, _f, _w) -> void: _tampilkan_papan(false))
	combat_ended.connect(func(_w) -> void: _tampilkan_papan(false))

	var pengaturan := get_node_or_null("/root/PengaturanInput")
	if pengaturan != null:
		pengaturan.mode_berubah.connect(func(_m: String) -> void:
			_tampilkan_papan(phase == Phase.DEFEND or phase == Phase.ATTACK))


func _tampilkan_papan(tampil: bool) -> void:
	if _papan_arah == null:
		return
	var pengaturan := get_node_or_null("/root/PengaturanInput")
	var controller: bool = pengaturan != null and pengaturan.apakah_controller()
	_papan_arah.visible = tampil and controller
	if _info_papan != null:
		_info_papan.visible = tampil and controller


## Urutan arah panah giliran aktif (untuk ditampilkan papan panah).
func daftar_arah() -> Array[String]:
	return _arah_target


## Jumlah panah untuk tiap kata. Selalu tetap maks_panah (default 5), tidak
## mengikuti panjang kata; kata 4 huruf pun tetap 5 panah. Isi 0 = ikut panjang kata.
func jumlah_panah() -> int:
	if maks_panah > 0:
		return maks_panah
	return target_word.length()


## Indeks huruf yang sudah "selesai" untuk tampilan kata.
## Di mode controller, jumlah panah bisa lebih sedikit dari jumlah huruf,
## jadi kemajuan dipetakan proporsional supaya sorotan tetap sampai ujung kata.
func indeks_tampilan() -> int:
	var panjang := target_word.length()
	if panjang == 0 or typed_index <= 0:
		return 0
	if typed_index >= target_word.length():
		return panjang
	var pengaturan := get_node_or_null("/root/PengaturanInput")
	var controller: bool = pengaturan != null and pengaturan.apakah_controller()
	if not controller or _arah_target.is_empty():
		return typed_index
	if typed_index >= _arah_target.size():
		return panjang
	return int(round(float(typed_index) / float(_arah_target.size()) * float(panjang)))


func _acak_arah(jumlah: int) -> Array[String]:
	var hasil: Array[String] = []
	for i in jumlah:
		hasil.append(DAFTAR_ARAH[randi() % DAFTAR_ARAH.size()])
	return hasil


## Input controller: pemain menekan arah panah yang ditampilkan berurutan.
func type_arah(arah: String) -> void:
	if phase != Phase.DEFEND and phase != Phase.ATTACK:
		return
	if target_word.is_empty() or typed_index >= _arah_target.size():
		return
	if arah == _arah_target[typed_index]:
		typed_index += 1
		typed_changed.emit(typed_index)
		_print_progress()
		if typed_index == _arah_target.size():
			on_word_success()
	else:
		input_error.emit(arah, _arah_target[typed_index])
		print("[ARAH] Salah: '%s', seharusnya '%s' (target %s)" % [arah, _arah_target[typed_index], target_word])
		on_word_failed()


func _arah_tombol(tombol: int) -> String:
	match tombol:
		JOY_BUTTON_DPAD_UP:
			return "atas"
		JOY_BUTTON_DPAD_DOWN:
			return "bawah"
		JOY_BUTTON_DPAD_LEFT:
			return "kiri"
		JOY_BUTTON_DPAD_RIGHT:
			return "kanan"
	return ""


func start_combat() -> void:
	player_hp = hp_pemain_maks
	monster_hp = hp_monster_maks
	_attack_count = 0
	turn = 0
	_ensure_timer()
	_next_turn()


## Sisa waktu fase aktif (0.0..1.0) untuk progress bar.
func get_time_ratio() -> float:
	if _timer == null or _timer.is_stopped() or phase_duration <= 0.0:
		return 0.0
	if phase != Phase.DEFEND and phase != Phase.ATTACK:
		return 0.0
	return clampf(_timer.time_left / phase_duration, 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	# Mode controller: papan panah aktif -> hanya D-Pad / stik yang mengetik.
	var pengaturan := get_node_or_null("/root/PengaturanInput")
	if _papan_arah != null and pengaturan != null and pengaturan.apakah_controller():
		var arah := ""
		if event is InputEventJoypadButton and event.pressed:
			arah = _arah_tombol(event.button_index)
		elif event is InputEventJoypadMotion:
			arah = _arah_sumbu(event)
		if arah != "":
			get_viewport().set_input_as_handled()
			type_arah(arah)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.unicode > 0:
		type_character(String.chr(event.unicode))


## Ubah gerakan stik kiri menjadi satu arah per dorongan (butuh netral dulu
## sebelum arah berikutnya, agar tidak mengetik berulang saat stik ditahan).
func _arah_sumbu(event: InputEventJoypadMotion) -> String:
	if event.axis != JOY_AXIS_LEFT_X and event.axis != JOY_AXIS_LEFT_Y:
		return ""
	if absf(event.axis_value) < 0.35:
		_sumbu_netral = true
		return ""
	if not _sumbu_netral:
		return ""
	_sumbu_netral = false
	if event.axis == JOY_AXIS_LEFT_X:
		return "kanan" if event.axis_value > 0.0 else "kiri"
	return "bawah" if event.axis_value > 0.0 else "atas"


func type_character(ch: String) -> void:
	# Abaikan input saat jeda transisi, saat selesai, atau non-huruf.
	var letter := ch.to_upper()
	if phase != Phase.DEFEND and phase != Phase.ATTACK:
		return
	if target_word.is_empty() or letter.length() != 1 or letter < "A" or letter > "Z":
		return

	var expected := target_word[typed_index]
	if letter == expected:
		typed_index += 1
		typed_changed.emit(typed_index)
		_print_progress()
		if typed_index == target_word.length():
			on_word_success()
	else:
		input_error.emit(letter, expected)
		print("[KETIK] Salah: '%s', seharusnya '%s' (target %s)" % [letter, expected, target_word])
		on_word_failed()


func on_word_success() -> void:
	print("[KETIK] OnWordSuccess: %s selesai" % target_word)
	_resolve_turn(true)


func on_word_failed() -> void:
	print("[KETIK] OnWordFailed: %s gagal" % target_word)
	_resolve_turn(false)


func _print_progress() -> void:
	var i := indeks_tampilan()
	var done := target_word.substr(0, i)
	var rest := target_word.substr(i)
	print("[KETIK] %s [%s|%s] %d/%d" % [
		target_word, done, rest, i, target_word.length()
	])


func _next_turn() -> void:
	turn += 1
	if turn % 2 == 1:
		phase = Phase.DEFEND
		target_word = kata_bertahan
	else:
		phase = Phase.ATTACK
		target_word = kata_serang[_attack_count % kata_serang.size()]
		_attack_count += 1
	typed_index = 0
	_arah_target = _acak_arah(jumlah_panah())
	_sumbu_netral = true
	typed_changed.emit(typed_index)
	_start_timer(phase_duration)
	turn_started.emit(turn, phase, target_word)


func _on_turn_timeout() -> void:
	if phase == Phase.TRANSITION:
		_next_turn()
	elif phase == Phase.DEFEND or phase == Phase.ATTACK:
		print("[WAKTU] %.1f detik habis, kata belum selesai." % phase_duration)
		on_word_failed()


## Dipanggil pengendali (mis. Perfect Dodge): kurangi HP monster di luar giliran serang.
func lukai_monster(jumlah := 1) -> void:
	monster_hp = maxi(monster_hp - jumlah, 0)
	hp_changed.emit(player_hp, monster_hp)
	if monster_hp <= 0 and phase != Phase.FINISHED:
		if _timer:
			_timer.stop()
		phase = Phase.FINISHED
		combat_ended.emit(true)


## Hentikan pertarungan tanpa hasil (mis. adegan dilewati).
func hentikan() -> void:
	if _timer:
		_timer.stop()
	phase = Phase.FINISHED


## tanpa_kalah (latihan): nyawa tetap berkurang supaya terlihat, tetapi berhenti di 1 (tidak bisa kalah).
func _kurangi_hp_pemain() -> void:
	player_hp = maxi(1, player_hp - 1) if tanpa_kalah else player_hp - 1


func _resolve_turn(success: bool) -> void:
	if _timer == null or (phase != Phase.DEFEND and phase != Phase.ATTACK):
		return
	_timer.stop()
	word_resolved.emit(success, phase, target_word)
	if phase == Phase.DEFEND:
		if not success:
			_kurangi_hp_pemain()
	elif success:
		monster_hp -= 1
	else:
		_kurangi_hp_pemain()  # serangan balik saat serangan meleset
	hp_changed.emit(player_hp, monster_hp)

	if player_hp <= 0 or monster_hp <= 0:
		phase = Phase.FINISHED
		combat_ended.emit(monster_hp <= 0)
	elif transition_delay > 0.0:
		phase = Phase.TRANSITION
		_start_timer(transition_delay)
	else:
		_next_turn()


func _start_timer(seconds: float) -> void:
	# Timer hanya jalan di dalam scene tree; test memanggil handler secara langsung.
	if _timer != null and _timer.is_inside_tree():
		_timer.start(seconds)


func _ensure_timer() -> void:
	if _timer != null:
		return
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(_on_turn_timeout)
	add_child(_timer)
