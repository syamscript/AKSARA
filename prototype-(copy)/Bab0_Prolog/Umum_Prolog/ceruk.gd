# Ceruk dinding untuk BERSEMBUNYI (pengganti "[S] Jongkok" di naskah Adegan 4; jongkok belum ada di Script/player.gd).
# Dekat ceruk -> prompt E. Tekan E: Aksa masuk ceruk (gelap, tidak bisa bergerak) dan tidak terlihat mutan.
# Tekan E lagi / A / D untuk keluar. Anak node: Area (Area2D), Prompt (Sprite2D).
extends Node2D

signal masuk
signal keluar

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const BUNYI := preload("res://SFX/Player/cloth_move_02.wav")

@export var aktif := true

var tersembunyi := false
var _dekat := false
var _pemain: CharacterBody2D
var _x_asal := 0.0

func _ready() -> void:
	add_to_group("ceruk")
	add_to_group("petunjuk_aksi")
	Aksi.pastikan()
	var area := get_node("Area") as Area2D
	area.body_entered.connect(func(b: Node) -> void: _atur_dekat(b, true))
	area.body_exited.connect(func(b: Node) -> void: _atur_dekat(b, false))
	_perbarui()

func _atur_dekat(b: Node, dekat: bool) -> void:
	if Aksi.pemain(b):
		_pemain = b as CharacterBody2D
		_dekat = dekat
		_perbarui()

func _perbarui() -> void:
	(get_node("Prompt") as CanvasItem).visible = false

## Apakah Aksa sedang bersembunyi di salah satu ceruk?
static func ada_yang_bersembunyi(tree: SceneTree) -> bool:
	for c in tree.get_nodes_in_group("ceruk"):
		if c.tersembunyi:
			return true
	return false

func sedang_dekat() -> bool:
	return aktif and _dekat

func _unhandled_input(e: InputEvent) -> void:
	if not aktif or _pemain == null:
		return
	if tersembunyi:
		if e.is_action_pressed("interaksi") or e.is_action_pressed("kiri") or e.is_action_pressed("kanan"):
			keluar_ceruk()
			get_viewport().set_input_as_handled()
	elif _dekat and e.is_action_pressed("interaksi") and not _pemain.terkunci:
		masuk_ceruk()
		get_viewport().set_input_as_handled()

func masuk_ceruk() -> void:
	tersembunyi = true
	_x_asal = _pemain.global_position.x
	_pemain.terkunci = true
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node("Aksa") as CanvasItem
	aksa.z_index = -1                       # di relung (dinding belakang): mutan koridor harus lewat di depannya
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", global_position.x - 70.0, 0.15)
	tw.parallel().tween_property(aksa, "modulate", Color(0.35, 0.35, 0.42), 0.15)
	_bunyi()
	_perbarui()
	masuk.emit()

func keluar_ceruk() -> void:
	if not tersembunyi:
		return
	tersembunyi = false
	_pemain.terkunci = false
	var aksa := _pemain.get_node("Aksa") as CanvasItem
	aksa.z_index = 0
	create_tween().tween_property(aksa, "modulate", Color.WHITE, 0.15)
	_bunyi()
	_perbarui()
	keluar.emit()

func _bunyi() -> void:
	var p := AudioStreamPlayer.new()
	p.stream = BUNYI
	p.volume_db = -10.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
