# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# KATUP AKAR PUTIH (Bab 2 Adegan 5). Naskah: "Jangan injak akar yang warnanya putih. Lihat denyutnya? ... seperti katup."
# "Akar tersebut melepaskan tekanan secara berkala. Tunggu hingga cahayanya padam sebelum melintas."
# Siklus: MENYALA `lama_nyala` dt (semburan tekanan: Aksa yang menyentuh terdorong mundur, tanpa HP) lalu PADAM `lama_padam` dt.
# Anak: Akar (Line2D + Kulit + Pendar), Area (Area2D), Cahaya (PointLight2D), Semburan (CPUParticles2D).
extends Node2D

@export var lama_nyala := 1.4
@export var lama_padam := 1.6
@export var fase := 0.0
@export var arah_dorong := -1.0          # dorong ke kiri (kembali ke arah datang)

var menyala := false
var _t := 0.0
var _dalam: Array = []

@onready var area: Area2D = $Area
@onready var cahaya: PointLight2D = $Cahaya
@onready var semburan: GPUParticles2D = $Semburan
@onready var pendar: CanvasItem = get_node_or_null("Akar/Pendar")
@onready var suara: AudioStreamPlayer2D = $Suara

func _ready() -> void:
	_t = fase
	area.body_entered.connect(func(b: Node) -> void: if b.name == "Player": _dalam.append(b))
	area.body_exited.connect(func(b: Node) -> void: _dalam.erase(b))

func _physics_process(delta: float) -> void:
	_t += delta
	var siklus := lama_nyala + lama_padam
	var k := fmod(_t, siklus)
	var baru := k < lama_nyala
	if baru != menyala:
		menyala = baru
		semburan.emitting = menyala
		if menyala and suara:
			suara.play()
	var d := 0.5 + 0.5 * sin(_t * 12.0)
	if menyala:
		cahaya.energy = 1.0 + 0.4 * d
		modulate = Color(1.3, 1.3, 1.3)
		if pendar:
			pendar.modulate.a = 0.8 + 0.2 * d
		for b in _dalam:
			if is_instance_valid(b) and b.has_method("dorong_mundur") and b.get("_dorong_sisa") <= 0.0:
				b.dorong_mundur(global_position.x - arah_dorong * 40.0, 300.0)
	else:
		# menjelang menyala: denyut pelan (peringatan)
		var sisa := siklus - k
		var dekat := sisa < 0.5
		cahaya.energy = 0.15 + (0.3 * d if dekat else 0.0)
		modulate = Color(0.75, 0.78, 0.8)
		if pendar:
			pendar.modulate.a = 0.1 + (0.3 * d if dekat else 0.0)
