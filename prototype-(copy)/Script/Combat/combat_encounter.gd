extends Node2D

## Pertemuan tempur sekali pakai di akhir Bab 1.
## Pemain menyentuh Trigger -> kontrol eksplorasi dikunci, monster muncul (animasi bangkit),
## lalu CombatManager memulai Fight Mode. Menang = pemain dilepas lagi; kalah = tombol Ulangi.

const MONSTER_SCRIPT := preload("res://Script/Combat/golem.gd")
const JEDA_MENANG := 1.2

@export var jarak_monster := 120.0   # jarak monster dari titik pemicu (px)
@export var lama_muncul := 0.8      # jeda sebelum monster bangkit (0.5-1 detik)

@onready var _manager: CombatManager = $CombatManager
@onready var _ui: CanvasLayer = $UI
@onready var _word_label: RichTextLabel = $UI/TargetWord
@onready var _time_bar: ProgressBar = $UI/TimeBar
@onready var _player_hp_label: Label = $UI/PlayerHP
@onready var _monster_hp_label: Label = $UI/MonsterHP
@onready var _overlay: ColorRect = $UI/Overlay
@onready var _result_label: Label = $UI/Result
@onready var _retry_button: Button = $UI/Retry

var _sekali := false
var _pemain: CharacterBody2D
var _monster: Node2D
var _show_error := false


func _ready() -> void:
	$Trigger.body_entered.connect(_tersentuh)
	_manager.turn_started.connect(_on_turn_started)
	_manager.typed_changed.connect(_on_typed_changed)
	_manager.input_error.connect(_on_input_error)
	_manager.hp_changed.connect(_on_hp_changed)
	_manager.combat_ended.connect(_on_combat_ended)
	_manager.word_resolved.connect(_on_word_resolved)
	_retry_button.pressed.connect(_on_retry)
	_overlay.visible = false
	_result_label.visible = false
	_retry_button.visible = false
	_ui.visible = false


func _process(_delta: float) -> void:
	# Aman walau UI masih tersembunyi / manager belum mulai.
	_time_bar.value = _manager.get_time_ratio() * 100.0
	if _ui.visible and is_instance_valid(_pemain):
		_ikuti_kepala()


## Puncak kepala Aksa dalam koordinat dunia. Origin Player ada di dekat puncak sprite
## (sprite & collider di-offset lokal ~190px lalu node diskala 0.6), jadi batas atas
## sprite yang dipakai, bukan global_position + offset tetap.
func _kepala_dunia() -> Vector2:
	var sprite := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if sprite == null:
		return _pemain.global_position + Vector2(0.0, -60.0)
	var bingkai := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var tinggi := 64.0 if bingkai == null else float(bingkai.get_height())
	var skala := sprite.get_global_transform().get_scale().y
	return sprite.global_position - Vector2(0.0, tinggi * skala * 0.5 + 8.0)


## Kata target + bar waktu mengikuti kepala pemain (World Space -> layar), dijepit di layar.
func _ikuti_kepala() -> void:
	var kepala := get_viewport().get_canvas_transform() * _kepala_dunia()
	var tampak := get_viewport().get_visible_rect().size
	var lebar := _word_label.size.x
	var tinggi := _word_label.size.y + _time_bar.size.y + 4.0
	# jepit agar seluruh teks + bar tetap di dalam layar walau kepala mendekati tepi
	var x := clampf(kepala.x - lebar * 0.5, 8.0, tampak.x - lebar - 8.0)
	var y := clampf(kepala.y - tinggi, 8.0, tampak.y - tinggi - 8.0)
	_word_label.position = Vector2(x, y)
	_time_bar.position = Vector2(x + (lebar - _time_bar.size.x) * 0.5, y + _word_label.size.y + 4.0)


# ------------------------------------------------------------------ pemicu
func _tersentuh(b: Node) -> void:
	if _sekali or not b.is_in_group("player"):
		return
	_sekali = true
	$Trigger.set_deferred("monitoring", false)
	_pemain = b as CharacterBody2D
	_pemain.set("terkunci", true)
	_pemain.velocity = Vector2.ZERO
	# Monster muncul di sisi jauh pemicu; Aksa menghadap ke arah datangnya.
	var arah := 1.0 if _pemain.global_position.x <= global_position.x else -1.0
	_pemain.set("facing", "walk_R" if arah > 0.0 else "walk_L")
	var sprite := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if sprite:
		sprite.play("idle")

	_monster = Node2D.new()
	_monster.set_script(MONSTER_SCRIPT)
	_monster.set("mulai_tidur", true)      # tak terlihat sampai bangkit()
	_monster.set("lantai_y", global_position.y)
	_monster.set("_arah", -arah)           # hadap ke pemain
	_monster.position = Vector2(arah * jarak_monster, 0.0)
	add_child(_monster)

	await get_tree().create_timer(lama_muncul).timeout
	if not is_instance_valid(_monster):
		return
	_monster.call("bangkit", 0.5)
	_word_label.visible = true
	_time_bar.visible = true
	_ui.visible = true
	_manager.start_combat()


# ------------------------------------------------------------------ UI (sama dengan demo)
func _on_turn_started(_turn: int, _phase: int, _target_word: String) -> void:
	_show_error = false
	_render_word()


func _on_typed_changed(_typed_index: int) -> void:
	_render_word()


# ------------------------------------------------------------------ animasi karakter
func _on_word_resolved(success: bool, phase: int, word: String) -> void:
	if phase == CombatManager.Phase.DEFEND:
		if success:
			_aksi_pemain("block", 0.35, false)
			_serang_monster()
		else:
			_serang_monster()
			_kena_pemain()
	elif success:
		_aksi_pemain("punch" if word == "PUNCH" else "kick")
		_kena_monster()
	else:
		_serang_monster()
		_kena_pemain()


func _aksi_pemain(nama: String, lama := 0.3, maju := true) -> void:
	if is_instance_valid(_pemain) and _pemain.has_method("mainkan_aksi"):
		_pemain.call("mainkan_aksi", nama, lama, maju)


func _serang_monster() -> void:
	if is_instance_valid(_monster) and _monster.has_method("serang_visual"):
		_monster.call("serang_visual")


func _kena_monster() -> void:
	if is_instance_valid(_monster) and _monster.has_method("kena"):
		_monster.call("kena")


func _kena_pemain() -> void:
	if is_instance_valid(_pemain) and _pemain.has_method("kedip_merah"):
		_pemain.call("kedip_merah")


func _render_word() -> void:
	if _manager.phase == CombatManager.Phase.FINISHED:
		_word_label.text = ""
		return
	var word := _manager.target_word
	if _show_error:
		_word_label.text = "[center][color=#ff4040]%s[/color][/center]" % word
		return
	_word_label.text = "[center][color=#4ade80]%s[/color][color=#ffffff]%s[/color][/center]" % [
		word.substr(0, _manager.typed_index), word.substr(_manager.typed_index)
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
	_word_label.visible = false
	_time_bar.visible = false
	_player_hp_label.visible = false
	_monster_hp_label.visible = false
	_result_label.visible = true
	_result_label.text = "MENANG!" if player_won else "GAME OVER"
	_result_label.add_theme_color_override(
		"font_color", Color(0.3, 1.0, 0.4) if player_won else Color(1.0, 0.35, 0.35)
	)
	if not player_won:
		if is_instance_valid(_pemain) and _pemain.has_method("tumbang"):
			_pemain.call("tumbang")
		_overlay.visible = true
		_retry_button.visible = true
		_retry_button.grab_focus()
		return
	# Menang: monster memudar, pemain dilepas untuk melanjutkan perjalanan.
	await get_tree().create_timer(JEDA_MENANG).timeout
	_ui.visible = false
	_lepas_pemain.call_deferred()
	_hapus_monster()


func _lepas_pemain() -> void:
	if is_instance_valid(_pemain):
		_pemain.set("terkunci", false)


func _hapus_monster() -> void:
	if not is_instance_valid(_monster):
		return
	if _monster.has_method("tumbang"):
		_monster.call("tumbang")
		await get_tree().create_timer(0.9).timeout
	else:
		var tw := create_tween()
		tw.tween_property(_monster, "modulate:a", 0.0, 0.4)
		await tw.finished
	if is_instance_valid(_monster):
		_monster.queue_free()


func _on_retry() -> void:
	_overlay.visible = false
	_result_label.visible = false
	_retry_button.visible = false
	_word_label.visible = true
	_time_bar.visible = true
	_player_hp_label.visible = true
	_monster_hp_label.visible = true
	_show_error = false
	if is_instance_valid(_pemain) and _pemain.has_method("bangkit"):
		_pemain.call("bangkit")
	_manager.start_combat()
	_on_hp_changed(_manager.player_hp, _manager.monster_hp)
