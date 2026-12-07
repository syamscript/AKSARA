extends Node

@onready var manager: CombatManager = $CombatManager

@onready var _word_label: RichTextLabel = $UI/TargetWord
@onready var _time_bar: ProgressBar = $UI/TimeBar
@onready var _player_hp_label: Label = $UI/PlayerHP
@onready var _monster_hp_label: Label = $UI/MonsterHP
@onready var _result_label: Label = $UI/Result
@onready var _restart_button: Button = $UI/Restart

var _show_error := false


func _ready() -> void:
	manager.turn_started.connect(_on_turn_started)
	manager.typed_changed.connect(_on_typed_changed)
	manager.input_error.connect(_on_input_error)
	manager.hp_changed.connect(_on_hp_changed)
	manager.combat_ended.connect(_on_combat_ended)
	_restart_button.pressed.connect(_on_restart_pressed)
	_result_label.visible = false
	_on_hp_changed(manager.player_hp, manager.monster_hp)
	manager.start_combat()


func _process(_delta: float) -> void:
	_time_bar.value = manager.get_time_ratio() * 100.0


func _unhandled_input(event: InputEvent) -> void:
	# Huruf sudah ditangani CombatManager; di sini hanya ESC.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_tree().quit()


func _on_turn_started(_turn: int, _phase: int, _target_word: String) -> void:
	_show_error = false
	_render_word()


func _on_typed_changed(_typed_index: int) -> void:
	_render_word()


func _render_word() -> void:
	if manager.phase == CombatManager.Phase.FINISHED:
		_word_label.text = ""
		return
	var word := manager.target_word
	if _show_error:
		_word_label.text = "[center][color=#ff4040]%s[/color][/center]" % word
		return
	var i := manager.indeks_tampilan()
	_word_label.text = "[center][color=#4ade80]%s[/color][color=#ffffff]%s[/color][/center]" % [
		word.substr(0, i), word.substr(i)
	]


func _on_input_error(_letter: String, _expected: String) -> void:
	_show_error = true
	_render_word()
	await get_tree().create_timer(0.2).timeout
	_show_error = false
	_render_word()


func _on_hp_changed(player_hp: int, monster_hp: int) -> void:
	_player_hp_label.text = "HP Pemain: %d/%d" % [player_hp, CombatManager.PLAYER_MAX_HP]
	_monster_hp_label.text = "HP Monster: %d/%d" % [monster_hp, CombatManager.MONSTER_MAX_HP]


func _on_combat_ended(player_won: bool) -> void:
	_word_label.text = ""
	_result_label.visible = true
	_result_label.text = "MENANG!" if player_won else "KALAH!"
	_result_label.add_theme_color_override(
		"font_color", Color(0.3, 1.0, 0.4) if player_won else Color(1.0, 0.35, 0.35)
	)


func _on_restart_pressed() -> void:
	_result_label.visible = false
	_show_error = false
	manager.start_combat()
