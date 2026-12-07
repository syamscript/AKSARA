# SANG PENJAGA RIMBA (Bab 2 Adegan 6). TANPA PERTARUNGAN (revisi dosen): pilihan "A · Simpul pada Jeda"
# (Dokumen/skema_a6.png). Penjaga tidak bisa dilukai; serangannya hanya MENDORONG Aksa (tanpa HP).
#   Pola serangan (lapisan luar menyala): SAPUAN akar (gelombang rendah sepanjang lantai -> lompat),
#   HENTAKAN (gelombang tinggi ke dua arah -> hindar [Shift] / lompat ganda), fase 2: AKAR DURI dari lantai di posisi Aksa
#   (tanda cahaya dulu). Setelah serangkaian serangan: JEDA (lapisan redup) -> adegan membuka simpul arena.
#   kumpul_energi(): fase akhir, energi di pusat tubuh; habis = hentakan besar.
# Tubuh = susunan potongan gambar (batu & batang Legacy-Fantasy, rangka MegaBot, simpul Tech Base) + lengan Line2D akar.
# SLOT TIM: `frames_tim` (SpriteFrames: diam, jalan, serang, raung, kena) menggantikan susunan potongan di atas.
#   Dipakai: pohon jahat "Evil Tree" (Jose Moyano, lihat Kredit/CREDITS.md), dipotong oleh alat_bantu/buat_penjaga_bab2.py.
#   Simpul1-3 & Cahaya tetap tampil di atas sprite (mekanik tidak berubah).
extends Node2D

signal jeda_mulai
signal jeda_selesai
signal kena_aksa
signal kumpul_habis

const BUNYI_SAPU := preload("res://SFX/Environment/wood_creak_02.wav")
const BUNYI_HENTAK := preload("res://SFX/Player/land_heavy_02.wav")
const BUNYI_DURI := preload("res://SFX/Environment/rubble_fall_01.wav")
const BUNYI_GERAM := preload("res://SFX/Environment/metal_debris_02.wav")
const BUNYI_GOYAH := preload("res://SFX/Environment/rubble_fall_02.wav")
const TEX_CAHAYA := preload("res://Umum/Cahaya/cahaya_radial.tres")
const KULIT := preload("res://Bab1_GerbangKhatulistiwa/Gambar/kulit_akar.png")
const TEX_SIMPUL_POHON := preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/Gambar/kristal_mutan.png")
# simpul tubuh di atas sprite pohon: tertanam di kulit kayu (mahkota kiri, dahi kanan, batang kiri), koordinat Tubuh
const SIMPUL_POHON := [Vector2(-22, -120), Vector2(28, -96), Vector2(-20, -48)]

@export var lantai_y := 640.0
@export var x_kiri := 640.0              # dinding arena
@export var x_kanan := 1940.0
@export var lama_jeda := 2.6
@export var laju_sapuan := 260.0
@export var laju_hentakan := 340.0
@export var frames_tim: SpriteFrames
@export var skala_tim := 4.5

var fase := 1
var aktif := false
var _gen := 0                            # generasi siklus serangan (siklus lama berhenti saat dimulai ulang)
var di_jeda := false
var _putus := false                      # jeda/serangan diinterupsi adegan
var _t := 0.0
var _menyala := 0.0                      # lapisan luar menyala 0..1
var _gelombang: Array = []
var _pemain: CharacterBody2D
var _kepala_dasar := Vector2.ZERO
var _tenang := false
var _pohon: AnimatedSprite2D

@onready var tubuh: Node2D = $Tubuh
@onready var kepala: Node2D = $Tubuh/Kepala
@onready var lapisan: CanvasItem = $Tubuh/Lapisan
@onready var cahaya: PointLight2D = $Tubuh/Cahaya
@onready var lengan := [$Tubuh/LenganKiri, $Tubuh/LenganKanan]
@onready var simpul_tubuh := [$Tubuh/Simpul1, $Tubuh/Simpul2, $Tubuh/Simpul3]
@onready var mata := [$Tubuh/Kepala/MataKiri, $Tubuh/Kepala/MataKanan]

func _ready() -> void:
	# lantai_y / x_kiri / x_kanan ditulis dalam koordinat wilayah: tambahkan geser WilayahSanctum (peta bersambung)
	var w := get_parent() as Node2D
	while w and not w.name.begins_with("Wilayah") and w.get_parent() is Node2D:
		w = w.get_parent() as Node2D
	if w and w.name.begins_with("Wilayah"):
		lantai_y += w.global_position.y
		x_kiri += w.global_position.x
		x_kanan += w.global_position.x
	_kepala_dasar = kepala.position
	if frames_tim:
		_pasang_pohon()
	for l in lengan:
		l.set_meta("asli", (l as Line2D).points)
	_cari_pemain.call_deferred()

## Sprite tim menggantikan kaki/rangka/badan/lapisan/lengan/kepala lama (node tetap ada, disembunyikan).
func _pasang_pohon() -> void:
	for n in ["KakiKiri", "KakiKanan", "Rangka", "Badan", "Lapisan", "LenganKiri", "LenganKanan", "Kepala"]:
		var c := tubuh.get_node_or_null(n) as CanvasItem
		if c:
			c.visible = false
	_pohon = AnimatedSprite2D.new()
	_pohon.name = "Pohon"
	_pohon.sprite_frames = frames_tim
	_pohon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pohon.scale = Vector2(skala_tim, skala_tim)
	_pohon.offset = Vector2(0, -frames_tim.get_frame_texture("diam", 0).get_height() / 2.0)
	tubuh.add_child(_pohon)
	tubuh.move_child(_pohon, 0)                  # di belakang simpul & cahaya
	# simpul: kristal getah kecil yang tertanam di kulit pohon (bukan panel logam)
	for i in simpul_tubuh.size():
		var sp := simpul_tubuh[i] as Sprite2D
		sp.texture = TEX_SIMPUL_POHON
		sp.scale = Vector2(0.55, 0.55)
		sp.position = SIMPUL_POHON[i]
		sp.rotation = 0.35 if i % 2 == 0 else -0.3
	_pohon.animation_finished.connect(func(): if not _tenang: _anim("diam"))
	_anim("diam")

## Mainkan animasi sprite tim (tanpa sprite tim: tidak melakukan apa-apa).
func _anim(nama: String, arah := 0.0) -> void:
	if _pohon == null or not _pohon.sprite_frames.has_animation(nama):
		return
	if arah != 0.0:
		_pohon.flip_h = arah < 0.0             # efek tebasan di lembar asli mengarah ke kanan
		for i in simpul_tubuh.size():          # simpul ikut cermin bersama sprite
			var p: Vector2 = SIMPUL_POHON[i]
			(simpul_tubuh[i] as Node2D).position = Vector2(-p.x if _pohon.flip_h else p.x, p.y)
	_pohon.play(nama)

func _cari_pemain() -> void:
	var sc := get_tree().current_scene
	_pemain = sc.find_child("Player", true, false) as CharacterBody2D if sc else null

# ------------------------------------------------------------------ API adegan
func muncul(dari_x: float, lama := 2.0) -> void:
	var ke := global_position.x
	global_position.x = dari_x
	modulate.a = 0.0
	_bunyi(BUNYI_GERAM, -4.0)
	_anim("jalan")
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "modulate:a", 1.0, lama * 0.6)
	tw.tween_property(self, "global_position:x", ke, lama).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_anim("diam")

func mulai_serang() -> void:
	if aktif:
		return
	aktif = true
	_gen += 1
	_siklus(_gen)

func hentikan() -> void:
	aktif = false
	_putus = true
	_gen += 1
	_menyala = 0.0

## Simpul arena dipakai: Penjaga goyah sebentar, jeda/serangan saat ini diputus.
func goyah() -> void:
	_putus = true
	_bunyi(BUNYI_GOYAH, -4.0)
	_anim("kena")
	var tw := create_tween()
	tw.tween_property(tubuh, "rotation", -0.12, 0.15)
	tw.tween_property(tubuh, "rotation", 0.1, 0.15)
	tw.tween_property(tubuh, "rotation", 0.0, 0.25)

## Berpindah menjaga sisi tertentu (setelah menutup simpul).
func jaga_ke(x: float, lama := 1.2) -> void:
	_anim("jalan")
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", clampf(x, x_kiri + 120.0, x_kanan - 120.0), lama).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_anim("diam")

## Fase akhir: mengumpulkan energi di pusat tubuh selama `lama` detik (adegan menampilkan bar). Bisa diputus.
func kumpul_energi(lama: float) -> void:
	_putus = false
	var t := 0.0
	var sapu := 2.4
	while t < lama and not _putus and aktif:
		var dt := get_process_delta_time()
		t += dt
		sapu -= dt
		_menyala = 0.4 + 0.6 * (t / lama)
		if _pohon and not _pohon.is_playing():
			_anim("raung")
		for s in simpul_tubuh:
			(s as CanvasItem).modulate = Color(1, 1, 1).lerp(Color(2.4, 2.0, 0.8), t / lama)
		if sapu <= 0.0:
			sapu = 3.2
			_sapuan(signf(_x_aksa() - global_position.x), 200.0)
		await (Engine.get_main_loop() as SceneTree).process_frame
	if not _putus and aktif:
		# energi lepas: hentakan besar ke dua arah
		_bunyi(BUNYI_HENTAK, 0.0)
		_buat_gelombang(-1.0, laju_hentakan * 1.2, 92.0, true)
		_buat_gelombang(1.0, laju_hentakan * 1.2, 92.0, true)
		kumpul_habis.emit()

## Selesai: aliran energi stabil, gerakan berhenti, berlutut; simpul tubuh biru-hijau tenang.
func berlutut() -> void:
	aktif = false
	_putus = true
	_tenang = true
	_menyala = 0.0
	if _pohon:
		_pohon.play("diam")
		_pohon.speed_scale = 0.35               # tenang: napas pelan
	for g in _gelombang:
		if is_instance_valid(g):
			g.queue_free()
	_gelombang.clear()
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	if _pohon:
		# sprite pohon: tetap menapak, merunduk (memendek & condong) tanpa masuk ke tanah
		tw.tween_property(tubuh, "scale", Vector2(1.04, 0.88), 1.4)
		tw.tween_property(tubuh, "rotation", 0.05, 1.4)
	else:
		tw.tween_property(tubuh, "position:y", 46.0, 1.4)
		tw.tween_property(tubuh, "rotation", 0.06, 1.4)
	tw.tween_property(kepala, "position", _kepala_dasar + Vector2(10, 26), 1.4)
	for s in simpul_tubuh:
		tw.tween_property(s, "modulate", Color(0.6, 1.5, 1.4), 1.6)
	for m in mata:
		tw.tween_property(m, "modulate", Color(0.5, 1.4, 1.2), 1.6)
	tw.tween_property(cahaya, "color", Color(0.4, 1.0, 0.85), 1.6)
	if _pohon:
		tw.tween_property(_pohon, "modulate", Color(0.8, 1.05, 1.0), 1.6)
	await tw.finished

func angkat_kepala(lama := 1.0) -> void:
	await create_tween().tween_property(kepala, "position", _kepala_dasar + Vector2(4, 8), lama).set_trans(Tween.TRANS_SINE).finished

func tunduk(lama := 1.0) -> void:
	await create_tween().tween_property(kepala, "position", _kepala_dasar + Vector2(12, 32), lama).set_trans(Tween.TRANS_SINE).finished

# ------------------------------------------------------------------ siklus serangan
func _tunggu(detik: float, gen := -1) -> bool:
	var t := 0.0
	while t < detik:
		if _putus or not aktif or (gen >= 0 and gen != _gen):
			return false
		await (Engine.get_main_loop() as SceneTree).process_frame
		t += get_process_delta_time()
	return true

func _siklus(gen: int) -> void:
	while aktif and gen == _gen:
		_putus = false
		di_jeda = false
		_menyala = 1.0
		var pola: Array = ["sapuan", "hentakan", "sapuan"] if fase == 1 else ["sapuan", "duri", "hentakan", "duri", "sapuan"]
		for p in pola:
			if not aktif or _putus or gen != _gen:
				break
			match p:
				"sapuan":
					_sapuan(signf(_x_aksa() - global_position.x), laju_sapuan)
					await _tunggu(1.3, gen)
				"hentakan":
					_hentakan()
					await _tunggu(1.4, gen)
				"duri":
					await _duri()
					await _tunggu(0.6, gen)
		if not aktif or gen != _gen:
			break
		# JEDA: lapisan luar redup, simpul arena boleh dipakai
		_putus = false
		di_jeda = true
		_menyala = 0.0
		jeda_mulai.emit()
		await _tunggu(lama_jeda, gen)
		di_jeda = false
		if gen != _gen:
			break
		jeda_selesai.emit()
		if not aktif:
			break
		await _tunggu(0.4, gen)

func _sapuan(arah: float, laju: float) -> void:
	if arah == 0.0:
		arah = 1.0
	_bunyi(BUNYI_SAPU, -4.0)
	_ayun_lengan(arah)
	_anim("serang", arah)
	_buat_gelombang(arah, laju, 26.0, false)

func _hentakan() -> void:
	_bunyi(BUNYI_HENTAK, -2.0)
	_anim("raung")
	var tw := create_tween()
	if _pohon:
		# sprite pohon: akar tetap menapak tanah; hentakan = tubuh memendek lalu kembali (titik pangkal di kaki)
		tw.tween_property(tubuh, "scale", Vector2(1.05, 0.92), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(tubuh, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	else:
		tw.tween_property(tubuh, "position:y", -14.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(tubuh, "position:y", 0.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_buat_gelombang(-1.0, laju_hentakan, 50.0, true)
	_buat_gelombang(1.0, laju_hentakan, 50.0, true)

## Akar duri dari lantai di posisi Aksa: tanda cahaya 0,8 dt, lalu duri muncul 0,5 dt.
func _duri() -> void:
	_anim("raung")
	var x := _x_aksa()
	var tanda := Sprite2D.new()
	tanda.texture = TEX_CAHAYA
	tanda.scale = Vector2(0.35, 0.12)
	tanda.modulate = Color(1, 0.75, 0.4, 0.9)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	tanda.material = m
	tanda.top_level = true
	tanda.global_position = Vector2(x, lantai_y - 2.0)
	tanda.z_index = 15
	add_child(tanda)
	if not await _tunggu(0.8):
		tanda.queue_free()
		return
	_bunyi(BUNYI_DURI, -4.0)
	var duri := Node2D.new()
	duri.top_level = true
	duri.global_position = Vector2(x, lantai_y)
	duri.z_index = 15
	for i in 3:
		var l := _akar_line([Vector2((i - 1) * 9, 4), Vector2((i - 1) * 6, -30), Vector2((i - 1) * 3, -64)], 12.0)
		duri.add_child(l)
	duri.scale = Vector2(1, 0.1)
	add_child(duri)
	var tw := create_tween()
	tw.tween_property(duri, "scale:y", 1.0, 0.12)
	await tw.finished
	_cek_kena(x, 70.0, 24.0, false)
	await (Engine.get_main_loop() as SceneTree).create_timer(0.4).timeout
	if is_instance_valid(duri):
		var tw2 := duri.create_tween()
		tw2.tween_property(duri, "scale:y", 0.0, 0.2)
		tw2.tween_callback(duri.queue_free)
	if is_instance_valid(tanda):
		tanda.queue_free()

func _buat_gelombang(arah: float, laju: float, tinggi: float, tinggi_gaya: bool) -> void:
	var g := Node2D.new()
	g.top_level = true
	g.global_position = Vector2(global_position.x + arah * 50.0, lantai_y)
	g.z_index = 15
	var titik: Array[Vector2] = []
	for k in 7:
		var u := k / 6.0
		titik.append(Vector2((u - 0.5) * 34.0 * -arah, -sin(u * PI) * tinggi))
	g.add_child(_akar_line(titik, 14.0 if tinggi_gaya else 10.0))
	var p := Sprite2D.new()
	p.texture = TEX_CAHAYA
	p.scale = Vector2(0.4, 0.25) * (1.4 if tinggi_gaya else 1.0)
	p.position = Vector2(0, -tinggi * 0.5)
	p.modulate = Color(0.5, 1.0, 0.7, 0.6) if not tinggi_gaya else Color(1.0, 0.8, 0.45, 0.7)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = m
	g.add_child(p)
	g.set_meta("arah", arah)
	g.set_meta("laju", laju)
	g.set_meta("tinggi", tinggi)
	g.set_meta("kena", false)
	add_child(g)
	_gelombang.append(g)

func _akar_line(titik: Array, lebar: float) -> Line2D:
	var l := Line2D.new()
	l.points = PackedVector2Array(titik)
	l.width = lebar
	l.texture = KULIT
	l.texture_mode = Line2D.LINE_TEXTURE_TILE
	l.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	l.default_color = Color(0.55, 0.62, 0.48)
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	return l

func _physics_process(delta: float) -> void:
	_t += delta
	# lengan bergoyang, lapisan luar menyala saat menyerang
	if not _tenang:
		for i in lengan.size():
			var asli: PackedVector2Array = lengan[i].get_meta("asli")
			var pts := PackedVector2Array()
			for k in asli.size():
				pts.append(asli[k] + Vector2(sin(_t * 2.0 + k + i * 2.0) * 3.0 * k / asli.size(), 0))
			lengan[i].points = pts
	var nyala := _menyala * (0.75 + 0.25 * sin(_t * 10.0))
	lapisan.modulate.a = lerpf(lapisan.modulate.a, 0.55 * nyala, 0.2)
	if _pohon and not _tenang:
		# sprite tim: lapisan luar menyala = kulit pohon memanas jingga
		_pohon.modulate = Color.WHITE.lerp(Color(1.45, 1.1, 0.7), 0.6 * nyala)
	if not _tenang:
		cahaya.energy = 0.35 + 0.8 * nyala
		cahaya.color = Color(1.0, 0.8, 0.45) if _menyala > 0.1 else Color(0.5, 0.9, 0.8)
	# gelombang bergerak; kena Aksa = terdorong (tanpa HP)
	for g in _gelombang.duplicate():
		if not is_instance_valid(g):
			_gelombang.erase(g)
			continue
		var arah: float = g.get_meta("arah")
		g.global_position.x += arah * float(g.get_meta("laju")) * delta
		if not g.get_meta("kena"):
			if _cek_kena(g.global_position.x, float(g.get_meta("tinggi")), 16.0, true):
				g.set_meta("kena", true)
		if g.global_position.x < x_kiri or g.global_position.x > x_kanan:
			_gelombang.erase(g)
			g.queue_free()
	# menyentuh tubuh Penjaga saat lapisan menyala = terdorong
	if _menyala > 0.5 and not _tenang and _pemain:
		if absf(_x_aksa() - global_position.x) < 36.0 and _kaki_y() > lantai_y - 200.0:
			_dorong(global_position.x)

func _x_aksa() -> float:
	if _pemain == null:
		return global_position.x
	return (_pemain.get_node("CollisionShape2D") as CollisionShape2D).global_position.x

func _kaki_y() -> float:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position.y + (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y

## Aksa kena bila sejajar (lebar `lebar`) dan kakinya di bawah puncak (`tinggi` di atas lantai). Hindar = lolos.
func _cek_kena(x: float, tinggi: float, lebar: float, gelombang: bool) -> bool:
	if _pemain == null or _tenang:
		return false
	if absf(_x_aksa() - x) > lebar:
		return false
	if _kaki_y() < lantai_y - tinggi:
		return false
	if gelombang and _pemain.get("menghindar"):
		return false
	_dorong(x)
	return true

func _dorong(dari_x: float) -> void:
	if _pemain.get("_dorong_sisa") != null and float(_pemain.get("_dorong_sisa")) > 0.0:
		return
	if _pemain.has_method("dorong_mundur"):
		_pemain.dorong_mundur(dari_x, 300.0)
	kena_aksa.emit()

func _ayun_lengan(arah: float) -> void:
	var l: Line2D = lengan[0 if arah < 0.0 else 1]
	var tw := create_tween()
	tw.tween_property(l, "rotation", 0.5 * arah, 0.15)
	tw.tween_property(l, "rotation", 0.0, 0.35)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = s
	p.volume_db = db
	p.max_distance = 1400.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
