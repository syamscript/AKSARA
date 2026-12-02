# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 2: RIMBA NISKALA - Scene 1 "Hulu" (Adegan 1 Ambang Kanopi + Adegan 2 Jejak yang Berubah; Adegan 3 menyusul).
# Alur adegan ada di node Adegan1 / Adegan2. Script ini hanya mengurus hal bersama:
#   batas kamera, musik bab, suasana (dedaunan, dengung mesin jauh, tetesan air, lonceng rendah di kejauhan),
#   dan jurang (jatuh = kembali ke titik aman terdekat, tanpa HP).
# Naskah bagian 3: "Suara dedaunan, dengung mesin jauh, dan gema tetesan air membentuk kesan bahwa hutan sedang bernapas."
# Untuk menguji tanpa sinematik: set `putar_sinematik = false`.
extends Node2D

const BunyiTetesan = preload("res://Bab2_RimbaNiskala/Umum_Bab2/bunyi_tetesan.gd")
const LAGU := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab2_rimba_niskala.ogg")
const AMB_HUTAN := preload("res://SFX/Ambience/amb_overgrown_loop.wav")
const AMB_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const LONCENG := preload("res://SFX/Resonansi/gong_ageng.wav")

@export var putar_sinematik := true
@export var batas_kamera := Rect2i(0, -260, 3990, 964)      # kiri, atas, lebar, tinggi (bawah = 704)
@export var volume_lagu := -14.0
@export var jeda_lonceng := 6.5                            # naskah A2: "bunyi seperti lonceng rendah ... setiap beberapa detik"

var lagu: AudioStreamPlayer
var _hutan: AudioStreamPlayer
var _dengung: AudioStreamPlayer
var _pemain: CharacterBody2D
var _tetes: AudioStreamWAV
var _t_tetes := 2.0
var _t_lonceng := 3.0
var suasana_aktif := false            # dinyalakan Adegan 1 setelah layar hitam pembuka

func _ready() -> void:
	lagu = _putar(LAGU, -60.0)
	_hutan = _putar(AMB_HUTAN, -60.0)
	_dengung = _putar(AMB_DENGUNG, -60.0)
	_tetes = BunyiTetesan.buat()
	_pemain = find_child("Player", true, false) as CharacterBody2D
	if _pemain:
		var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
		if cam:
			atur_batas(cam)
	$Jurang.body_entered.connect(_jatuh)
	$JurangA.body_entered.connect(_jatuh)
	if not putar_sinematik:
		nyalakan_suasana(0.3)

func atur_batas(cam: Camera2D) -> void:
	cam.limit_left = batas_kamera.position.x
	cam.limit_top = batas_kamera.position.y
	cam.limit_right = batas_kamera.end.x
	cam.limit_bottom = batas_kamera.end.y

func _putar(s: AudioStream, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.finished.connect(p.play)
	add_child(p)
	p.play()
	return p

## Suasana hutan masuk perlahan (dipanggil Adegan 1 setelah nada panjang).
func nyalakan_suasana(lama := 4.0) -> void:
	suasana_aktif = true
	create_tween().tween_property(_hutan, "volume_db", -17.0, lama)
	create_tween().tween_property(_dengung, "volume_db", -27.0, lama)

## Atur volume lagu bab secara halus (dipakai adegan).
func lagu_ke(db: float, lama := 3.0) -> void:
	create_tween().tween_property(lagu, "volume_db", db, lama)

func _process(delta: float) -> void:
	if not suasana_aktif:
		return
	# gema tetesan air dari kubah (bunyi dibuat script, nada & volume acak)
	_t_tetes -= delta
	if _t_tetes <= 0.0:
		_t_tetes = randf_range(1.2, 3.6)
		var p := AudioStreamPlayer.new()
		p.stream = _tetes
		p.volume_db = randf_range(-30.0, -21.0)
		p.pitch_scale = randf_range(0.75, 1.35)
		add_child(p)
		p.play()
		p.finished.connect(p.queue_free)
	# lonceng rendah di kejauhan (sumber di arah Lembah Spora)
	_t_lonceng -= delta
	if _t_lonceng <= 0.0:
		_t_lonceng = jeda_lonceng
		var l := get_node_or_null("Simpang/PemicuLonceng") as AudioStreamPlayer2D
		if l:
			l.stream = LONCENG
			l.pitch_scale = 0.62
			l.volume_db = -6.0
			l.play()

# ------------------------------------------------------------------ jurang
func _jatuh(b: Node) -> void:
	var titik := _titik_aman(b.global_position.x)
	if b == _pemain:
		_kembalikan_pemain(titik)
	elif b.is_in_group("alya"):
		b.global_position = titik + Vector2(-40, -28)
		b.velocity = Vector2.ZERO

## Titik aman = penanda terdekat di sebelah kiri tempat jatuh (Adegan 2 bisa menambah titik setelah jembatan terbentuk).
func _titik_aman(x: float) -> Vector2:
	var terbaik: Vector2 = $TitikKembali/K0.global_position
	for m in $TitikKembali.get_children():
		var p: Vector2 = (m as Node2D).global_position
		if p.x <= x + 40.0 and p.x > terbaik.x:
			terbaik = p
	return terbaik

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
	tw.tween_property(r, "color:a", 1.0, 0.2)
	await tw.finished
	if not is_instance_valid(_pemain):
		return
	_pemain.global_position = titik - _kaki_off()
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()
	await (Engine.get_main_loop() as SceneTree).create_timer(0.15).timeout
	if is_instance_valid(r):
		var tw2 := r.create_tween()
		tw2.tween_property(r, "color:a", 0.0, 0.35)
		tw2.tween_callback(lapis.queue_free)

func _kaki_off() -> Vector2:
	var s := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y) - _pemain.global_position
	return Vector2(70, 142)
