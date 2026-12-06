extends CanvasLayer

const SFX_OPEN := preload("res://SFX/UI/pause_open.wav")
const SFX_CLOSE := preload("res://SFX/UI/pause_close.wav")

var sfx: AudioStreamPlayer



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -6.0
	add_child(sfx)
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
		visible = get_tree().paused
		sfx.stream = SFX_OPEN if get_tree().paused else SFX_CLOSE
		sfx.play()
