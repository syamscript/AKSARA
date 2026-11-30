# Dibuat dengan bantuan AI (sesi sebelumnya) untuk AKSARA - script lama, silakan direvisi/diganti tim.
extends Node2D
## Root of the Abandoned City Ruins chapter level.
## Gives other nodes (player camera, game manager) the level bounds and spawn point.

const TILE := 32

@export var level_size_tiles: Vector2i = Vector2i(300, 46)

# Ambience per area. Batas area dibaca dari marker di node "Areas".
const AMB_WIND := preload("res://SFX/Ambience/amb_wind_ruins_loop.wav")
const AMB_OVERGROWN := preload("res://SFX/Ambience/amb_overgrown_loop.wav")
const AMB_UNDERGROUND := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const AREA_AMBIENCE := {
	"Area1_AbandonedHighway": AMB_WIND,
	"Area2_CollapsedDowntown": AMB_WIND,
	"Area3_CommercialDistrict": AMB_WIND,
	"Area4_OvergrownCity": AMB_OVERGROWN,
	"Area5_UndergroundEntrance": AMB_UNDERGROUND,
}
const AMB_VOLUME_DB := -12.0
const AMB_SILENT_DB := -40.0
const AMB_FADE_TIME := 2.0

var _amb_players := {}  # AudioStream -> AudioStreamPlayer
var _amb_current: AudioStream


func _process(delta: float) -> void:
	_update_ambience(delta)


func _update_ambience(delta: float) -> void:
	# Ikuti pemain; di scene preview (tanpa pemain) ikuti kamera.
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if target == null:
		target = get_viewport().get_camera_2d()
	var areas := get_node_or_null("Areas")
	if target == null or areas == null:
		return

	var x := to_local(target.global_position).x
	for area in areas.get_children():
		if x >= area.position.x and x < area.get_meta("x_end_px", 0):
			_amb_current = AREA_AMBIENCE.get(String(area.name), _amb_current)

	if _amb_current and not _amb_players.has(_amb_current):
		var audio := AudioStreamPlayer.new()
		audio.stream = _amb_current
		audio.volume_db = AMB_SILENT_DB
		audio.finished.connect(audio.play)  # ulangi terus
		add_child(audio)
		_amb_players[_amb_current] = audio

	# Crossfade: area aktif membesar, yang lain mengecil lalu berhenti.
	var step := (AMB_VOLUME_DB - AMB_SILENT_DB) / AMB_FADE_TIME * delta
	for stream in _amb_players:
		var audio: AudioStreamPlayer = _amb_players[stream]
		var active: bool = stream == _amb_current
		if active and not audio.playing:
			audio.play()
		audio.volume_db = move_toward(audio.volume_db, AMB_VOLUME_DB if active else AMB_SILENT_DB, step)
		if not active and audio.volume_db <= AMB_SILENT_DB:
			audio.stop()


func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	player.global_position = get_spawn_position()
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam:
		apply_camera_limits(cam)

## Level rectangle in pixels, for Camera2D limits.
func get_bounds() -> Rect2i:
	return Rect2i(Vector2i.ZERO, level_size_tiles * TILE)


func get_spawn_position() -> Vector2:
	var m := get_node_or_null("Markers/PlayerSpawn") as Marker2D
	return m.global_position if m else Vector2(128, 900)


## Call this from the player (or game manager) to clamp a Camera2D to the level.
func apply_camera_limits(cam: Camera2D) -> void:
	var b := get_bounds()
	cam.limit_left = b.position.x
	cam.limit_top = b.position.y
	cam.limit_right = b.end.x
	cam.limit_bottom = b.end.y
