# BAB 1: GATE OF EQUATOR - level fasilitas karantina (Adegan 1 Titik Jatuh + Adegan 2 Reruntuhan Karantina).
# Alur adegan ada di node Adegan1 / Adegan2. Script ini hanya mengurus hal bersama:
#   batas kamera, musik bab, dengung ruangan, dan jurang (jatuh = kembali ke tepi, tanpa HP).
# Untuk menguji tanpa sinematik: set `putar_sinematik = false`.
extends Node2D

const LAGU := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab1_permukaan_karantina.ogg")
const AMB_ANGIN := preload("res://SFX/Ambience/amb_wind_ruins_loop.wav")
const LAGU_TEGANG := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/combat.ogg")   # saat mutan muncul (Adegan 3-4)
const AMB_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")

@export var putar_sinematik := true
@export var batas_kamera := Rect2i(0, -2600, 8448, 3304)    # kiri, atas, lebar, tinggi (bawah = 704)
@export var awal_koridor_x := 1150.0                        # sesudah ini: angin mengecil, dengung membesar
@export var titik_lift: Node2D          # kaki Aksa sesudah keluar lift (akhir Adegan 1)
@export var titik_jurnal: Node2D        # kaki Aksa di platform fragmen arsip


var lagu: AudioStreamPlayer
var _angin: AudioStreamPlayer
var _dengung: AudioStreamPlayer
var _pemain: CharacterBody2D

func _ready() -> void:
	lagu = _putar(LAGU, -40.0)
	_angin = _putar(AMB_ANGIN, -14.0)
	_dengung = _putar(AMB_DENGUNG, -30.0)
	_pemain = find_child("Player", true, false) as CharacterBody2D
	if _pemain:
		var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
		if cam:
			cam.limit_left = batas_kamera.position.x
			cam.limit_top = batas_kamera.position.y
			cam.limit_right = batas_kamera.end.x
			cam.limit_bottom = batas_kamera.end.y
	$Koridor/Jurang.body_entered.connect(_jatuh)

func _putar(s: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.finished.connect(p.play)
	add_child(p)
	p.play()
	return p

func _process(_d: float) -> void:
	if _pemain == null:
		return
	# di dalam koridor: angin reruntuhan mengecil, dengung fasilitas membesar
	var dalam := clampf((_pemain.global_position.x - awal_koridor_x) / 300.0, 0.0, 1.0)
	_angin.volume_db = lerpf(-14.0, -34.0, dalam)
	_dengung.volume_db = lerpf(-30.0, -17.0, dalam)

## Atur volume lagu bab secara halus (dipakai adegan).
func lagu_ke(db: float, lama := 3.0) -> void:
	create_tween().tween_property(lagu, "volume_db", db, lama)

var _tegang: AudioStreamPlayer
var _db_lagu := -12.0
## Musik tegang (combat.ogg) saat mutan muncul; false = kembali ke lagu Bab 1.
func musik_tegang(ya: bool, lama := 1.5) -> void:
	if ya:
		if _tegang:
			return
		_db_lagu = lagu.volume_db
		_tegang = _putar(LAGU_TEGANG, -40.0)
		create_tween().tween_property(_tegang, "volume_db", -11.0, lama)
		create_tween().tween_property(lagu, "volume_db", -50.0, lama)
	else:
		if not _tegang:
			return
		var t := _tegang
		_tegang = null
		var tw := create_tween()
		tw.tween_property(t, "volume_db", -50.0, lama * 2.0)
		tw.tween_callback(t.queue_free)
		create_tween().tween_property(lagu, "volume_db", _db_lagu, lama * 2.0)

# ------------------------------------------------------------------ jurang (Adegan 2 rintangan 2)
var _sedang_tumbang := false

func _jatuh(b: Node) -> void:
	var titik: Vector2 = $Koridor/TitikKembali.global_position
	if b == _pemain:
		if _sedang_tumbang:
			return
		_sedang_tumbang = true
		_pemain.terkunci = true
		_pemain.velocity = Vector2.ZERO
		if _pemain.has_method("tumbang"):
			_pemain.tumbang()
		await (Engine.get_main_loop() as SceneTree).create_timer(0.6).timeout
		if not is_instance_valid(_pemain):
			_sedang_tumbang = false
			return
		
		await kembali_ke_lift()
		_pemain.terkunci = false
		_sedang_tumbang = false
	elif b.is_in_group("alya"):
		b.global_position = titik + Vector2(-50, -30)
		b.velocity = Vector2.ZERO

func _kembalikan_pemain(titik: Vector2) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, 0)
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 1.0, 0.5)
	await tw.finished
	if not is_instance_valid(_pemain):
		return
	
	# origin Aksa +-142 px di atas kaki
	_pemain.global_position = titik + Vector2(-70, -142)
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()
	if _pemain.has_method("bangkit"):
		_pemain.bangkit()
	await (Engine.get_main_loop() as SceneTree).create_timer(0.15).timeout
	if is_instance_valid(r):
		var tw2 := r.create_tween()
		tw2.tween_property(r, "color:a", 0.0, 0.35)
		tw2.tween_callback(lapis.queue_free)
	var nara = get_tree().get_first_node_in_group("nara")
	if nara and not nara.sibuk():
		nara.bicara("Lubangnya terlalu lebar. Coba lompat dua kali, Aksa.", 2.4)   # BUKAN dari naskah

# ------------------------------------------------------------------ checkpoint tumbang
func kembali_ke_lift() -> void:
	await _ke_checkpoint(titik_lift)

func kembali_ke_jurnal() -> void:
	await _ke_checkpoint(titik_jurnal)

func _ke_checkpoint(titik: Node2D) -> void:
	if titik == null:
		await _kembalikan_pemain($Koridor/TitikKembali.global_position)
		return
	var alya = get_tree().get_first_node_in_group("alya")
	if alya:
		alya.global_position = titik.global_position + Vector2(-50, -30)
		alya.velocity = Vector2.ZERO
	await _kembalikan_pemain(titik.global_position)
