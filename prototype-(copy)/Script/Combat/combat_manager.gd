class_name CombatManager
extends Node

## State machine typing combat. Tidak menyentuh node lain / animasi.
## Input keyboard dibaca langsung oleh node ini (huruf A-Z, case-insensitive).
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
@export var transition_delay := 1.0  # jeda sebelum fase berikutnya (detik)

var player_hp := PLAYER_MAX_HP
var monster_hp := MONSTER_MAX_HP
var phase: int = Phase.DEFEND
var turn := 0
var target_word := ""
var typed_index := 0

var _attack_count := 0
var _timer: Timer


func _ready() -> void:
	set_process_unhandled_input(baca_keyboard)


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
	if event is InputEventKey and event.pressed and not event.echo and event.unicode > 0:
		type_character(String.chr(event.unicode))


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
	var done := target_word.substr(0, typed_index)
	var rest := target_word.substr(typed_index)
	print("[KETIK] %s [%s|%s] %d/%d" % [
		target_word, done, rest, typed_index, target_word.length()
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
