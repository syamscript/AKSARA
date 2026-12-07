# Pembantu bersama script adegan Bab 2 (Adegan 3-7): akses tokoh, dialog, kamera sinematik, tunggu aman,
# bunyi, tujuan HUD, petunjuk layar, posisi kaki Aksa, Alya mendekat, ekspresi pengganti (getar/jongkok).
# Semua await memakai (Engine.get_main_loop() as SceneTree) supaya aman saat pindah scene.
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")

var _akar: Node2D
var _pemain: CharacterBody2D
var _aksa: AnimatedSprite2D
var _alya
var _nara
var _sin
var _kamera: Camera2D
var _p_aktif = null
var _getar := 0.0
var _t_bantu := 0.0

func _siapkan_tokoh() -> void:
	# akar = node level Bab 2 (bab2_level.gd); adegan 4-7 ada di dalam WilayahKolam / WilayahSanctum
	_akar = get_parent()
	while _akar and not _akar.has_method("atur_batas"):
		_akar = _akar.get_parent()
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_aksa = _pemain.get_node("Aksa") as AnimatedSprite2D if _pemain else null
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(delta: float) -> void:
	_t_bantu += delta
	if _alya and is_instance_valid(_alya):
		var spr := _alya.get_node("Sprite") as Node2D
		if _getar > 0.05:
			spr.position.x = sin(_t_bantu * 34.0) * _getar
		elif spr.position.x != 0.0 and not spr.has_meta("asli"):
			spr.position.x = 0.0

# ------------------------------------------------------------------ dialog
func _ucap(baris: Array, sumber := {}) -> void:
	await Percakapan.putar(self, baris, sumber)

# ------------------------------------------------------------------ sinematik & kamera
func _sinematik_mulai(kunci := true) -> void:
	if _sin == null or not is_instance_valid(_sin):
		_sin = Sinematik.new()
		add_child(_sin)
	_sin.bilah(true)
	if kunci and _pemain:
		_pemain.terkunci = true
		_pemain.velocity.x = 0.0

func _sinematik_selesai() -> void:
	if _sin and is_instance_valid(_sin):
		_sin.bilah(false)
	if _pemain:
		_pemain.terkunci = false

## Kamera sinematik terpisah (dibatasi ke `batas`, koordinat dunia). Mulai dari posisi kamera pemain.
func _kamera_mulai(batas := Rect2()) -> void:
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	_kamera = Camera2D.new()
	add_child(_kamera)
	_akar.atur_batas(_kamera)
	if batas.size != Vector2.ZERO:
		_kamera.limit_left = int(batas.position.x)
		_kamera.limit_top = int(batas.position.y)
		_kamera.limit_right = int(batas.end.x)
		_kamera.limit_bottom = int(batas.end.y)
	_kamera.global_position = kam_p.get_screen_center_position()
	_kamera.zoom = kam_p.zoom
	_kamera.make_current()

func _gerak_kamera(ke: Vector2, zoom: float, lama: float) -> void:
	if _kamera == null:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _tunggu(lama)

func _kamera_selesai(lama := 1.0) -> void:
	if _kamera == null:
		return
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	if lama > 0.0:
		var tw := create_tween().set_parallel()
		tw.tween_property(_kamera, "global_position", kam_p.get_screen_center_position(), lama).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_kamera, "zoom", kam_p.zoom, lama).set_trans(Tween.TRANS_SINE)
		await tw.finished
	kam_p.make_current()
	kam_p.reset_smoothing()
	_kamera.queue_free()
	_kamera = null

## Kamera pemain mundur (zoom lebih kecil) selama puzzle/arena supaya panel & area terlihat utuh.
## lebar = true: zoom ZOOM_AREA; false: kembali ke zoom asli kamera pemain. lama 0 = langsung.
const ZOOM_AREA := 1.2
func _zoom_area(lebar: bool, lama := 0.8) -> void:
	var kam := _pemain.get_node_or_null("Camera2D") as Camera2D if _pemain else null
	if kam == null:
		return
	if not kam.has_meta("zoom_asli"):
		kam.set_meta("zoom_asli", kam.zoom)
	var asli: Vector2 = kam.get_meta("zoom_asli")
	var ke := Vector2(minf(ZOOM_AREA, asli.x), minf(ZOOM_AREA, asli.y)) if lebar else asli
	# kamera rombongan Alya ikut memakai zoom ini sebagai dasar (tidak menarik kembali ke zoom asli)
	if lebar:
		kam.set_meta("zoom_dasar", ke)
	elif kam.has_meta("zoom_dasar"):
		kam.remove_meta("zoom_dasar")
	if kam.has_meta("tween_zoom"):
		var lama_tw = kam.get_meta("tween_zoom")
		if lama_tw is Tween and (lama_tw as Tween).is_valid():
			(lama_tw as Tween).kill()
	if lama <= 0.0:
		kam.zoom = ke
		return
	var tw := kam.create_tween()
	tw.tween_property(kam, "zoom", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	kam.set_meta("tween_zoom", tw)

## Geser wilayah adegan ini di peta bersambung (0,0 untuk Hulu). Angka koordinat di script adegan = koordinat wilayah.
func _o() -> Vector2:
	var p := get_parent() as Node2D
	return p.global_position if p and p != _akar else Vector2.ZERO

# ------------------------------------------------------------------ Aksa
func _kaki() -> Vector2:
	var s := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return _pemain.global_position + Vector2(70, 142)

func _taruh_aksa(x_kaki: float, y_kaki := 640.0) -> void:
	var off := _kaki() - _pemain.global_position
	_pemain.global_position = Vector2(x_kaki, y_kaki) - off
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()

## Aksa berjalan (sinematik) sampai kaki di x tertentu.
func _jalan_aksa(x_kaki: float, lama: float) -> void:
	var off := _kaki() - _pemain.global_position
	var tujuan_x := x_kaki - off.x
	var kanan := tujuan_x > _pemain.global_position.x
	_aksa.flip_h = not kanan
	_aksa.play("walk")                                  # flip_h diatur di atas
	_pemain.velocity = Vector2(40.0 if kanan else -40.0, 0)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", tujuan_x, lama)
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	_aksa.play("idle")

func _hadap_aksa(kanan: bool) -> void:
	if _aksa:
		_aksa.flip_h = not kanan
		_aksa.play("idle")
	if _pemain and "facing" in _pemain:
		_pemain.facing = "kanan" if kanan else "kiri"

## Alya didekatkan ke Aksa (bila tertinggal jauh: menyusul).
func _kumpulkan_alya(jarak := 160.0) -> void:
	if _alya == null:
		return
	_alya.jaga_di(null)
	var t := 0.0
	while t < 3.0 and _alya.global_position.distance_to(_kaki()) > jarak:
		await (Engine.get_main_loop() as SceneTree).process_frame
		t += get_process_delta_time()
	if _alya.global_position.distance_to(_kaki()) > jarak and _alya.has_method("_susul"):
		_alya._susul()
		await _tunggu(0.8)

## Ekspresi pengganti: sprite dipendekkan dengan kaki tetap di lantai (jongkok/berlutut/terhuyung).
func _jongkok(spr: Node2D, _kaki_lokal: float, rasio: float, _lama: float) -> void:
	if not spr.has_meta("asli"):
		spr.set_meta("asli", [spr.scale, spr.position.y])
	var asli: Array = spr.get_meta("asli")
	# ukuran sprite tidak lagi dipendekkan (tampak gepeng); animasi "jongkok" tim dipakai bila ada
	spr.scale = asli[0]
	spr.position.y = float(asli[1])
	var anim := spr as AnimatedSprite2D
	if anim and anim.sprite_frames:
		if rasio < 1.0 and anim.sprite_frames.has_animation("jongkok"):
			anim.play("jongkok")
		elif rasio >= 1.0 and anim.animation == "jongkok":
			anim.play("idle" if anim.sprite_frames.has_animation("idle") else "diam")

func _jongkok_aksa(rasio: float, lama: float) -> void:
	if _aksa:
		_jongkok(_aksa, (_kaki().y - _pemain.global_position.y) / _pemain.scale.y, rasio, lama)

func _condong(spr: Node2D, sudut: float, lama := 0.4, tahan := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(spr, "rotation", sudut, lama).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(tahan)
	tw.tween_property(spr, "rotation", 0.0, lama).set_trans(Tween.TRANS_SINE)

# ------------------------------------------------------------------ HUD, bunyi, waktu
func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _tujuan_selesai() -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()

func _petunjuk(teks: String, kedip := true, lama := 0.0) -> void:
	_tutup_petunjuk()
	var p = PetunjukLayar.tampil(self, teks, kedip)
	_p_aktif = p
	if lama > 0.0:
		await _tunggu(lama)
		if is_instance_valid(p):
			p.tutup()

func _tutup_petunjuk() -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()

func _spanduk(teks: String, lama := 2.4) -> void:
	await PetunjukLayar.spanduk(self, teks, lama)

func _bunyi(s: AudioStream, db: float, nada := 1.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = nada
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	return p

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false, false, true).timeout

func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame

## Layar memutih (Fragmen Memori). ke = 0..1 (alfa putih).
var _putih: ColorRect
func _layar_putih(ke: float, lama: float) -> void:
	if _putih == null or not is_instance_valid(_putih):
		var lapis := CanvasLayer.new()
		lapis.layer = 45
		_putih = ColorRect.new()
		_putih.color = Color(0.92, 0.97, 1.0, 0.0)
		_putih.size = Vector2(576, 324)
		_putih.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lapis.add_child(_putih)
		add_child(lapis)
	var tw := create_tween()
	tw.tween_property(_putih, "color:a", ke, lama)
	await tw.finished

## Layar pudar lalu pindah scene (aman: memakai SceneTree, bukan get_tree()).
func _pindah_scene(jalur: String, lama := 0.8) -> void:
	if _sin == null or not is_instance_valid(_sin):
		_sin = Sinematik.new()
		add_child(_sin)
	await _sin.pudar(false, lama)
	(Engine.get_main_loop() as SceneTree).change_scene_to_file(jalur)
