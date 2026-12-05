extends SceneTree

## Headless self-check:
## godot --headless --path . --script res://Script/Combat/tests/combat_manager_test.gd

const CM = preload("res://Script/Combat/combat_manager.gd")

var _failures := 0
var _ended := false
var _won := false


func _initialize() -> void:
	_test_turn_sequence_and_win()
	_test_player_loss()
	_test_attack_miss()
	_test_typed_index()
	_test_timeout()
	_test_transition_delay()
	_test_word_resolved_signal()
	if _failures == 0:
		print("ALL TESTS PASSED")
		quit(0)
	else:
		print("%d TEST(S) FAILED" % _failures)
		quit(1)


func _test_turn_sequence_and_win() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.start_combat()

	var expected_words := ["DEFENSE", "PUNCH", "DEFENSE", "KICK", "DEFENSE", "PUNCH"]
	for i in expected_words.size():
		_check(mgr.turn == i + 1, "turn %d started" % (i + 1))
		_check(
			mgr.phase == (CM.Phase.DEFEND if i % 2 == 0 else CM.Phase.ATTACK),
			"turn %d has correct phase" % (i + 1),
		)
		_check(
			mgr.target_word == expected_words[i],
			"turn %d word is %s (got %s)" % [i + 1, expected_words[i], mgr.target_word],
		)
		_type(mgr, mgr.target_word)

	# Turn 7-10: monster mati setelah serangan kelima (turn 10).
	for i in 4:
		_type(mgr, mgr.target_word)

	_check(mgr.turn == 10, "turn count is 10 (got %d)" % mgr.turn)
	_check(mgr.monster_hp == 0, "monster HP is 0 (got %d)" % mgr.monster_hp)
	_check(mgr.player_hp == CM.PLAYER_MAX_HP, "player HP untouched (got %d)" % mgr.player_hp)
	_check(mgr.phase == CM.Phase.FINISHED, "combat finished")
	_check(_ended and _won, "combat ends with player win")
	mgr.free()


func _test_player_loss() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.start_combat()

	# Gagal di semua fase bertahan, sukses di fase serang.
	while mgr.phase != CM.Phase.FINISHED:
		if mgr.phase == CM.Phase.DEFEND:
			mgr.type_character("X")
		else:
			_type(mgr, mgr.target_word)

	_check(mgr.player_hp == 0, "player HP is 0 (got %d)" % mgr.player_hp)
	_check(mgr.monster_hp == 3, "monster took only 2 hits (got HP %d)" % mgr.monster_hp)
	_check(_ended and not _won, "combat ends with player loss")
	mgr.free()


func _test_attack_miss() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.start_combat()

	_type(mgr, "DEFENSE")
	mgr.type_character("X")

	_check(mgr.player_hp == CM.PLAYER_MAX_HP - 1, "missed attack triggers counterattack (player -1)")
	_check(mgr.monster_hp == CM.MONSTER_MAX_HP, "missed attack does not hurt monster")
	_check(mgr.turn == 3, "miss still advances turn (got %d)" % mgr.turn)
	mgr.free()


func _test_typed_index() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.start_combat()

	mgr.type_character("d")
	mgr.type_character("e")
	mgr.type_character("f")

	_check(mgr.typed_index == 3, "typed_index tracks 3 letters (got %d)" % mgr.typed_index)
	_check(mgr.target_word[3] == "E", "next expected letter is E")
	_check(mgr.player_hp == CM.PLAYER_MAX_HP, "3 correct letters do not resolve the turn")

	mgr.type_character("x")

	_check(mgr.typed_index == 0, "typed_index resets after typo")
	_check(mgr.player_hp == CM.PLAYER_MAX_HP - 1, "typo in DEFEND phase costs 1 player HP")
	_check(mgr.turn == 2, "typo ends the turn (got turn %d)" % mgr.turn)
	mgr.free()


func _test_timeout() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.start_combat()

	# Simulasi Timer mencapai 0 sebelum kata selesai.
	mgr._on_turn_timeout()

	_check(mgr.player_hp == CM.PLAYER_MAX_HP - 1, "timeout in DEFEND costs player HP")
	_check(mgr.turn == 2, "timeout advances turn (got %d)" % mgr.turn)
	_check(mgr.phase == CM.Phase.ATTACK, "turn after timeout is ATTACK")
	mgr.free()


func _test_transition_delay() -> void:
	_reset()
	var mgr = _new_manager()
	mgr.transition_delay = 5.0
	mgr.start_combat()

	_type(mgr, "DEFENSE")

	_check(mgr.phase == CM.Phase.TRANSITION, "phase is TRANSITION after resolving (got %d)" % mgr.phase)
	_check(mgr.turn == 1, "next turn waits during transition (got turn %d)" % mgr.turn)

	# Input saat transisi diabaikan.
	var index_before = mgr.typed_index
	mgr.type_character("P")
	_check(mgr.typed_index == index_before, "input ignored during transition")

	# Simulasi Timer transisi habis.
	mgr._on_turn_timeout()

	_check(mgr.turn == 2, "transition timeout starts next turn (got turn %d)" % mgr.turn)
	_check(mgr.phase == CM.Phase.ATTACK, "next turn phase is ATTACK")
	mgr.free()


func _test_word_resolved_signal() -> void:
	_reset()
	var mgr = _new_manager()
	var events := []
	mgr.word_resolved.connect(
		func(ok: bool, ph: int, w: String) -> void: events.append([ok, ph, w])
	)
	mgr.start_combat()
	_type(mgr, "DEFENSE")
	_check(
		events.size() == 1 and events[0][0] and events[0][1] == CM.Phase.DEFEND and events[0][2] == "DEFENSE",
		"word_resolved emits defend success for animation",
	)
	mgr.type_character("X")
	_check(events.size() == 2 and not events[1][0], "word_resolved emits failure for animation")
	mgr.free()


func _new_manager():
	var mgr = CM.new()
	mgr.transition_delay = 0.0  # test synchronously, tanpa menunggu frame Timer
	mgr.combat_ended.connect(_on_combat_ended)
	return mgr


func _on_combat_ended(player_won: bool) -> void:
	_ended = true
	_won = player_won


func _reset() -> void:
	_ended = false
	_won = false


func _type(mgr, word: String) -> void:
	for c in word:
		mgr.type_character(c)


func _check(condition: bool, message: String) -> void:
	if condition:
		print("  ok: " + message)
	else:
		_failures += 1
		printerr("  FAIL: " + message)
