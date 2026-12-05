extends SceneTree

## Headless self-check pertemuan tempur:
## godot --headless --path . --script res://Script/Combat/tests/combat_encounter_test.gd

const ENC = preload("res://Script/Combat/combat_encounter.tscn")

var _failures := 0
var _fake_player := """
extends CharacterBody2D
var terkunci := false
var facing := "walk_R"
var aksi := []
func mainkan_aksi(nama: String, _lama := 0.3, _maju := true) -> void:
	aksi.append(nama)
func kedip_merah(_lama := 0.35) -> void:
	aksi.append("hurt")
func tumbang() -> void:
	aksi.append("tumbang")
func bangkit() -> void:
	aksi.append("bangkit")
"""


func _initialize() -> void:
	_run()


func _run() -> void:
	await _tes_menang()
	await _tes_kalah_dan_retry()
	if _failures == 0:
		print("ALL ENCOUNTER TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % _failures)
		quit(1)


func _buat() -> Array:
	var enc = ENC.instantiate()
	enc.global_position = Vector2(300, 160)  # dekat tengah layar: UI tempur tidak terjepit tepi
	root.add_child(enc)
	var player := CharacterBody2D.new()
	var skrip := GDScript.new()
	skrip.source_code = _fake_player
	skrip.reload()
	player.set_script(skrip)
	player.add_to_group("player")
	enc.add_child(player)
	player.global_position = Vector2(280, 160)
	await process_frame
	enc._manager.transition_delay = 0.0
	return [enc, player]


func _tes_menang() -> void:
	var paket: Array = await _buat()
	var enc: Node2D = paket[0]
	var player: CharacterBody2D = paket[1]

	enc._tersentuh(player)
	_check(player.get("terkunci"), "pemain terkunci saat pemicu tersentuh")
	_check(not enc.get_node("UI").visible, "UI belum tampil saat monster muncul")

	await create_timer(0.9).timeout
	_check(enc._manager.turn == 1, "Fight Mode mulai di turn 1 (dapat %d)" % enc._manager.turn)
	_check(enc._manager.target_word == "DEFENSE", "turn 1 = DEFENSE")
	_check(enc.get_node("UI").visible, "UI tampil setelah monster siap")
	_check(enc._monster != null and is_instance_valid(enc._monster), "monster muncul")
	_check(
		absf(enc._monster.global_position.x - enc.global_position.x - 120.0) < 1.0,
		"monster di depan pemain",
	)

	# Kata mengikuti kepala pemain saat layar bergeser.
	var x_awal: float = enc._word_label.position.x
	player.global_position.x += 100.0
	await process_frame
	await process_frame
	_check(enc._word_label.position.x > x_awal, "kata target mengikuti kepala pemain")
	player.global_position.x -= 100.0

	# Satu typo dulu: monster menyerang, pemain hurt.
	enc._manager.type_character("X")
	var aksi_pemain: Array = player.get("aksi")
	_check(aksi_pemain.has("hurt"), "typo -> animasi hurt pemain")
	_check(enc._manager.player_hp == 2, "typo mengurangi HP pemain")

	# Selesaikan pertarungan dengan mengetik semua kata.
	var guard := 0
	while enc._manager.phase != 3 and guard < 100:
		var word: String = enc._manager.target_word
		for c in word:
			enc._manager.type_character(c)
		guard += 1
	_check(enc._manager.phase == 3, "pertarungan selesai")
	_check(enc._manager.monster_hp == 0, "HP monster 0")
	_check(aksi_pemain.has("block"), "DEFEND sukses -> animasi bertahan")
	_check(aksi_pemain.has("punch") and aksi_pemain.has("kick"), "serangan sesuai kata (punch/kick)")
	_check(not enc._player_hp_label.visible, "HP pemain disembunyikan setelah Fight Mode")

	await create_timer(1.7).timeout
	_check(not player.get("terkunci"), "pemain dilepas setelah menang")
	_check(not enc.get_node("UI").visible, "UI disembunyikan setelah menang")

	enc.queue_free()


func _tes_kalah_dan_retry() -> void:
	var paket: Array = await _buat()
	var enc: Node2D = paket[0]
	var player: CharacterBody2D = paket[1]

	enc._tersentuh(player)
	await create_timer(0.9).timeout

	# Gagal semua fase bertahan, sukses saat menyerang -> pemain kalah.
	var guard := 0
	while enc._manager.phase != 3 and guard < 100:
		if enc._manager.phase == 0:
			enc._manager.type_character("X")
		else:
			for c in enc._manager.target_word:
				enc._manager.type_character(c)
		guard += 1

	var aksi_pemain: Array = player.get("aksi")
	_check(enc._manager.phase == 3, "kalah: pertarungan selesai")
	_check(enc._manager.player_hp == 0, "kalah: HP pemain 0")
	_check(aksi_pemain.has("tumbang"), "kalah -> animasi pemain tumbang")
	_check(enc._overlay.visible, "kalah -> layar Game Over tampil")
	_check(enc._result_label.text == "GAME OVER", "kalah -> teks GAME OVER")
	_check(enc._retry_button.visible, "kalah -> tombol Retry Fight tampil")
	_check(not enc._word_label.visible and not enc._time_bar.visible, "kalah -> UI tempur disembunyikan")
	_check(player.get("terkunci"), "kalah -> pemain tetap terkunci")

	enc._on_retry()
	_check(not enc._overlay.visible, "retry -> layar Game Over disembunyikan")
	_check(aksi_pemain.has("bangkit"), "retry -> pemain bangkit lagi")
	_check(enc._manager.player_hp == 3 and enc._manager.monster_hp == 5, "retry -> HP direset 3/5")
	_check(enc._manager.turn == 1 and enc._manager.target_word == "DEFENSE", "retry -> mulai dari Turn 1")
	_check(enc._player_hp_label.visible and enc._word_label.visible, "retry -> UI tempur tampil lagi")
	_check(player.get("terkunci"), "retry -> tetap terkunci sampai menang")

	enc.queue_free()
	await process_frame


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		_failures += 1
		printerr("  FAIL: " + message)
