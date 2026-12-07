# BAB 2: RIMBA NISKALA - script level bab2_rimba.tscn (satu peta bersambung: Hulu, WilayahKolam, WilayahSanctum).
# Mengurus hal bersama: batas kamera, musik bab, suasana (dedaunan, dengung mesin jauh, tetesan air, lonceng opsional),
# Gelombang Resonansi di gelang Aksa (pengganti Sword Saber, keputusan tim), dan jurang (jatuh = kembali ke titik aman terdekat, tanpa HP).
# Naskah bagian 3: "Suara dedaunan, dengung mesin jauh, dan gema tetesan air membentuk kesan bahwa hutan sedang bernapas."
# Jurang = setiap Area2D di grup "jurang_bab2"; titik aman = anak node "TitikKembali" (Marker2D).
# Untuk menguji tanpa sinematik pembuka: set `putar_sinematik = false`.
extends Node2D

const BunyiTetesan = preload("res://Bab2_RimbaNiskala/Umum_Bab2/bunyi_tetesan.gd")
const GelombangResonansi = preload("res://Bab2_RimbaNiskala/Umum_Bab2/gelombang_resonansi.gd")
const AMB_HUTAN := preload("res://SFX/Ambience/amb_overgrown_loop.wav")
const AMB_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const LONCENG := preload("res://SFX/Resonansi/gong_ageng.wav")

@export var putar_sinematik := true
@export var batas_kamera := Rect2i(0, -260, 3990, 964)      # kiri, atas, lebar, tinggi
@export var lagu_bab: AudioStream = preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab2_rimba_niskala.ogg")
@export var volume_lagu := -14.0
@export var volume_hutan := -17.0
@export var volume_dengung := -27.0
@export var lonceng: NodePath                               # AudioStreamPlayer2D lonceng rendah (opsional)
@export var jeda_lonceng := 6.5
@export var suasana_awal := false                           # true = suasana langsung terdengar (scene lanjutan)
@export var peta_bersambung := false                        # true = Adegan 4-7 ada di peta yang sama (tanpa pindah scene)

var lagu: AudioStreamPlayer
var _hutan: AudioStreamPlayer
var _dengung: AudioStreamPlayer
var _pemain: CharacterBody2D
var _tetes: AudioStreamWAV
var _t_tetes := 2.0
var _t_lonceng := 3.0
var suasana_aktif := false
var lonceng_aktif := true
var saber                                                   # Gelombang Resonansi (nama variabel dipertahankan)

func _ready() -> void:
	lagu = _putar(lagu_bab, -60.0)
	_hutan = _putar(AMB_HUTAN, -60.0)
	_dengung = _putar(AMB_DENGUNG, -60.0)
	_tetes = BunyiTetesan.buat()
	_pemain = find_child("Player", true, false) as CharacterBody2D
	if _pemain:
		var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
		if cam:
			atur_batas(cam)
		# Gelombang Resonansi: gelang Aksa redup sampai dipakai (keputusan tim: pedang tidak dipakai di Bab 2)
		GelombangResonansi.pastikan_aksi()
		saber = GelombangResonansi.new()
		_pemain.add_child(saber)
		saber.visible = true
		saber.aktif = true
	for j in get_tree().get_nodes_in_group("jurang_bab2"):
		if is_ancestor_of(j):
			(j as Area2D).body_entered.connect(_jatuh)
	if suasana_awal or not putar_sinematik:
		nyalakan_suasana(0.5)
		lagu_ke(volume_lagu, 1.0)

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
	if s:
		p.play()
	return p

## Suasana hutan masuk perlahan.
func nyalakan_suasana(lama := 4.0) -> void:
	suasana_aktif = true
	create_tween().tween_property(_hutan, "volume_db", volume_hutan, lama)
	create_tween().tween_property(_dengung, "volume_db", volume_dengung, lama)

## Suasana dikecilkan / dibesarkan (mis. "tiba-tiba sunyi"). faktor 0 = sunyi, 1 = normal.
func suasana_ke(faktor: float, lama := 1.0) -> void:
	var f := clampf(faktor, 0.0, 1.0)
	suasana_aktif = f > 0.05
	create_tween().tween_property(_hutan, "volume_db", lerpf(-60.0, volume_hutan, f), lama)
	create_tween().tween_property(_dengung, "volume_db", lerpf(-60.0, volume_dengung, f), lama)

## Atur volume lagu bab secara halus.
func lagu_ke(db: float, lama := 3.0) -> void:
	create_tween().tween_property(lagu, "volume_db", db, lama)

## Ganti lagu (mis. musik bos) dengan silang-pudar.
func ganti_lagu(s: AudioStream, db: float, lama := 2.0) -> void:
	var lama_p := lagu
	var tw := create_tween()
	tw.tween_property(lama_p, "volume_db", -60.0, lama)
	tw.tween_callback(lama_p.queue_free)
	lagu = _putar(s, -60.0)
	lagu_ke(db, lama)

func _process(delta: float) -> void:
	if not suasana_aktif:
		return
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
	if lonceng_aktif and not lonceng.is_empty():
		_t_lonceng -= delta
		if _t_lonceng <= 0.0:
			_t_lonceng = jeda_lonceng
			var l := get_node_or_null(lonceng) as AudioStreamPlayer2D
			if l:
				l.stream = LONCENG
				l.pitch_scale = 0.62
				l.volume_db = -6.0
				l.play()

# ------------------------------------------------------------------ jurang
func _jatuh(b: Node) -> void:
	var titik := titik_aman(b.global_position.x, b.global_position.y)
	if b == _pemain:
		_kembalikan_pemain(titik)
	elif b.is_in_group("alya"):
		b.global_position = titik + Vector2(-40, -28)
		b.velocity = Vector2.ZERO

## Titik aman = penanda terdekat di sebelah kiri tempat jatuh, di ketinggian wilayah yang sama.
## Penanda = anak setiap node "TitikKembali" (hulu, WilayahKolam, WilayahSanctum).
func titik_aman(x: float, y := 0.0) -> Vector2:
	var semua: Array[Vector2] = []
	for tk in find_children("TitikKembali", "", true, false):
		for m in tk.get_children():
			if m is Node2D:
				semua.append((m as Node2D).global_position)
	if semua.is_empty():
		return Vector2(x, 0)
	var calon := semua.filter(func(p: Vector2) -> bool: return absf(p.y - y) < 500.0)
	if calon.is_empty():
		calon = semua
	var terbaik: Vector2 = calon[0]
	for p in calon:
		if (p.x <= x + 40.0 and (terbaik.x > x + 40.0 or p.x > terbaik.x)) or (terbaik.x > x + 40.0 and p.x < terbaik.x):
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
	_pemain.global_position = titik - kaki_off()
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()
	await (Engine.get_main_loop() as SceneTree).create_timer(0.15).timeout
	if is_instance_valid(r):
		var tw2 := r.create_tween()
		tw2.tween_property(r, "color:a", 0.0, 0.35)
		tw2.tween_callback(lapis.queue_free)

## Selisih kaki Aksa dari origin Player.
func kaki_off() -> Vector2:
	var s := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y) - _pemain.global_position
	return Vector2(70, 142)
