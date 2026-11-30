# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 3 - ADEGAN 5: SIMPUL YANG TERPUTUS  (Menara Distribusi Energi, scene terpisah)
# Naskah: storyline Bab 3 Adegan 5. Masuk dari pintu blast di ujung Adegan 4.
# Urutan:
#   1. Masuk menara: ALYA / AKSA / ALYA / NARA.
#   2. Simpul 1 (E): aliran terlalu penuh -> ALYA "Turunkan alirannya sedikit!" -> E menurunkan aliran sampai hijau
#      -> AKSA "Begini?" -> ALYA "Ya! Sekarang arahkan ke jalur kanan. Jangan sentuh konduktor yang berkedip merah."
#   3. Percabangan (E): energi diarahkan ke jalur kanan; dua konduktor di L1 kanan mulai berkedip merah.
#      Menyentuh konduktor saat merah = tersengat, kembali ke pijakan (proyek tanpa pertarungan: tidak ada nyawa).
#   4. Simpul 2 (E): platform bergerak naik-turun ke L2. AKSA "Tinggal satu."
#   5. Tiba di L2: ALYA / NARA / AKSA / ALYA (arus kembali ke pusat menara, pemeriksaan identitas).
#   6. Panel terakhir (E): gelang/simbol emas menyala, menara bergetar, semua jalur menyala. SISTEM KOTA.
#   7. Jendela: menara lain menyala, pintu besar di ujung kota terbuka perlahan. NARA / AKSA / NARA / ALYA.
#   8. Pintu keluar terbuka. Tujuan "Masuki Pusat Arsip Kota Ananta".
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const TEX_TERMINAL_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/terminal_aktif.png")
const TEX_KUSEN_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/pintu_kusen_aktif.png")
const NADA := [
	preload("res://SFX/Resonansi/resonance_note_1.wav"),
	preload("res://SFX/Resonansi/resonance_note_3.wav"),
	preload("res://SFX/Resonansi/resonance_note_5.wav"),
]
const BUNYI_PENUH := preload("res://SFX/UI/error_01.wav")
const BUNYI_TURUN := preload("res://SFX/Interaction/terminal_beep_01.wav")
const BUNYI_SAKLAR := preload("res://SFX/Environment/metal_clang_01.wav")
const BUNYI_SENGAT := preload("res://SFX/Environment/electric_zap_01.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_GONG := preload("res://SFX/Resonansi/gong_ageng.wav")
const BUNYI_DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")

@export var tujuan_awal := "Buka akses Menara Distribusi"
@export var tujuan_akhir := "Masuki Pusat Arsip Kota Ananta"
## Scene Adegan 6 (Terminal Pusat). Kosong = pintu keluar belum membawa ke mana pun.
@export_file("*.tscn") var scene_berikut := ""
@export var aliran_awal := 5
@export var aliran_target := 3
@export var putar_sinematik := true

@onready var simpul1 = $Simpul1
@onready var percabangan = $Percabangan
@onready var simpul2 = $Simpul2
@onready var panel = $PanelTerakhir
@onready var indikator: Node2D = $Simpul1/Indikator
@onready var jalur_utama: Line2D = $Jalur/Utama
@onready var jalur_kiri: Line2D = $Jalur/Kiri
@onready var jalur_kanan: Line2D = $Jalur/Kanan
@onready var jalur_pusat: Line2D = $Jalur/Pusat
@onready var konduktor := [$Konduktor1, $Konduktor2]
@onready var platform: AnimatableBody2D = $PlatformGerak
@onready var cincin := [$Inti/Cincin1, $Inti/Cincin2, $Inti/Cincin3, $Inti/Cincin4]
@onready var cahaya_inti: PointLight2D = $Inti/Cahaya
@onready var menara_jauh: Sprite2D = $Jendela/MenaraJauh
@onready var cahaya_jauh: PointLight2D = $Jendela/CahayaJauh
@onready var gerbang_arsip: Node2D = $Jendela/GerbangArsip
@onready var lampu_kota: Node2D = $Jendela/LampuKota
@onready var pintu_keluar: Node2D = $PintuKeluar

var _aliran := 5
var _tahap := 0     # 0 awal, 1 simpul1, 2 percabangan, 3 simpul2, 4 L2, 5 panel, 6 selesai
var _merah := false
var _t := 0.0
var _suara: AudioStreamPlayer
var _pemain: CharacterBody2D
var _nara
var _alya
var _kamera: Camera2D
var _sin
var _tersengat := false

func _ready() -> void:
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	var amb := AudioStreamPlayer.new()
	amb.stream = BUNYI_DENGUNG
	amb.volume_db = -20.0
	amb.finished.connect(amb.play)
	add_child(amb)
	amb.play()
	_aliran = aliran_awal
	for o in [percabangan, simpul2, panel]:
		o.atur_aktif(false)
	simpul1.sekali = false
	simpul1.dipakai.connect(_pakai_simpul1)
	percabangan.dipakai.connect(_pakai_percabangan)
	simpul2.dipakai.connect(_pakai_simpul2)
	panel.dipakai.connect(_pakai_panel)
	$PemicuL2.body_entered.connect(_tiba_l2)
	$PintuKeluar/Area.body_entered.connect(_keluar)
	for k in konduktor:
		(k.get_node("Area") as Area2D).body_entered.connect(_sentuh_konduktor)
	_gambar_indikator()
	_pemain = find_child("Player", true, false) as CharacterBody2D
	_nara = get_tree().get_first_node_in_group("nara")
	_alya = get_tree().get_first_node_in_group("alya")
	if _pemain:
		var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
		if cam:
			cam.limit_left = 0
			cam.limit_top = 0
			cam.limit_right = 1024
			cam.limit_bottom = 704
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(tujuan_awal)
	_pembukaan()

func _process(delta: float) -> void:
	_t += delta
	# konduktor berkedip merah setelah energi diarahkan ke kanan
	if _tahap >= 2 and percabangan.selesai and _tahap < 4:
		var siklus := fmod(_t, 2.2)
		_merah = siklus < 1.2
		for k in konduktor:
			var s := k.get_node("Gambar") as CanvasItem
			s.modulate = Color(1.8, 0.35, 0.3) if _merah and fmod(_t, 0.2) < 0.13 else (Color(1.4, 0.5, 0.45) if _merah else Color(0.55, 0.6, 0.65))
			(k.get_node("Cahaya") as PointLight2D).energy = 0.8 if _merah else 0.0
		if _merah and not _tersengat:
			for k in konduktor:
				for b in (k.get_node("Area") as Area2D).get_overlapping_bodies():
					_sentuh_konduktor(b)
	# denyut cahaya di jalur yang aktif
	for l in [jalur_utama, jalur_kanan, jalur_pusat]:
		if l.get_meta("aktif", false):
			l.default_color.a = 0.75 + 0.25 * sin(_t * 5.0 + l.get_index())

# ------------------------------------------------------------------ 1. PEMBUKAAN
func _pembukaan() -> void:
	if putar_sinematik:
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.langsung_hitam()
		await (Engine.get_main_loop() as SceneTree).process_frame
		await _sin.pudar(true, 1.0)
		_sin.queue_free()
	await _tunggu(0.4)
	await Percakapan.putar(self, [
		"ALYA|Kalau kita menghidupkan menara ini, pintu menuju pusat arsip seharusnya terbuka.",
		"AKSA|Dan kalau kita salah?",
		"ALYA|Kita akan tahu dengan cara yang mungkin tidak menyenangkan.",
		"NARA|Alya benar mengenai jalurnya. Namun, distribusi daya tidak stabil. Aksa harus mengalihkan energi ke tiga simpul secara berurutan.",
	])
	_tahap = 1

# ------------------------------------------------------------------ 2. SIMPUL 1: TURUNKAN ALIRAN
func _pakai_simpul1() -> void:
	if _tahap != 1 or simpul1.has_meta("sibuk"):
		return
	simpul1.set_meta("sibuk", true)
	if _nara:
		_nara.kilat_gelang(1.5)
	if not simpul1.has_meta("dicoba"):
		# Resonansi pertama: aliran terlalu penuh
		simpul1.set_meta("dicoba", true)
		_suara.stream = BUNYI_PENUH
		_suara.play()
		var tw := create_tween().set_loops(3)
		tw.tween_property(indikator, "modulate", Color(1.6, 0.6, 0.5), 0.12)
		tw.tween_property(indikator, "modulate", Color.WHITE, 0.12)
		await Percakapan.putar(self, ["ALYA|Simpul pertama terlalu penuh. Turunkan alirannya sedikit!"])
		simpul1.remove_meta("sibuk")
		return
	# setiap E menurunkan aliran satu tingkat
	_aliran = maxi(_aliran - 1, 1)
	_suara.stream = BUNYI_TURUN
	_suara.play()
	_gambar_indikator()
	if _aliran == aliran_target:
		simpul1.atur_aktif(false)
		_suara.stream = NADA[0]
		_suara.play()
		(simpul1.get_node("Layar") as Sprite2D).texture = TEX_TERMINAL_AKTIF
		_nyalakan_jalur(jalur_utama)
		jalur_kiri.default_color = Color(1.0, 0.85, 0.45, 0.6)   # energi mengalir ke kiri (salah arah)
		await Percakapan.putar(self, [
			"AKSA|Begini?",
			"ALYA|Ya! Sekarang arahkan ke jalur kanan. Jangan sentuh konduktor yang berkedip merah.",
		])
		percabangan.atur_aktif(true)
		_tahap = 2
	simpul1.remove_meta("sibuk")

func _gambar_indikator() -> void:
	# 5 ruas: hijau = target, merah = terlalu penuh
	for i in indikator.get_child_count():
		var r := indikator.get_child(i) as ColorRect
		var nyala := i < _aliran
		var c := Color(0.3, 0.95, 0.5) if _aliran == aliran_target else (Color(1.0, 0.35, 0.3) if _aliran > aliran_target else Color(1.0, 0.8, 0.3))
		r.color = c if nyala else Color(0.15, 0.18, 0.2, 0.8)

# ------------------------------------------------------------------ 3. PERCABANGAN KE KANAN
func _pakai_percabangan() -> void:
	_suara.stream = BUNYI_SAKLAR
	_suara.play()
	var tuas := percabangan.get_node("Tuas") as Node2D
	create_tween().tween_property(tuas, "rotation", 0.6, 0.25).set_trans(Tween.TRANS_BACK)
	jalur_kiri.default_color = Color(0.4, 0.35, 0.25, 0.35)
	_nyalakan_jalur(jalur_kanan)
	simpul2.atur_aktif(true)
	_tahap = 2

func _sentuh_konduktor(b: Node) -> void:
	if not Aksi.pemain(b) or not _merah or _tersengat or _tahap < 2 or _tahap >= 4:
		return
	_tersengat = true
	_suara.stream = BUNYI_SENGAT
	_suara.play()
	var lapis := _layar_warna(Color(1.0, 0.95, 0.7, 0.0))
	var r := lapis.get_child(0) as ColorRect
	await create_tween().tween_property(r, "color:a", 0.7, 0.06).finished
	_tempatkan_pemain(Vector2(848, 544))   # kembali ke pijakan
	await create_tween().tween_property(r, "color:a", 0.0, 0.35).finished
	lapis.queue_free()
	await _tunggu(0.4)
	_tersengat = false

# ------------------------------------------------------------------ 4. SIMPUL 2 + PLATFORM BERGERAK
func _pakai_simpul2() -> void:
	_tahap = 3
	if _nara:
		_nara.kilat_gelang(1.8)
	_suara.stream = NADA[1]
	_suara.play()
	(simpul2.get_node("Layar") as Sprite2D).texture = TEX_TERMINAL_AKTIF
	_nyalakan_jalur(jalur_pusat)
	for i in 2:
		create_tween().tween_property(cincin[i], "nyala", 0.6, 0.6)
	# [Setelah simpul kedua aktif, platform bergerak dan membuka jalur ke panel terakhir.]
	var y_atas := 288.0
	var y_bawah := platform.position.y
	var tw := create_tween().set_loops()
	tw.tween_interval(1.2)
	tw.tween_property(platform, "position:y", y_atas, 2.2).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(1.4)
	tw.tween_property(platform, "position:y", y_bawah, 2.2).set_trans(Tween.TRANS_SINE)
	await _tunggu(0.6)
	await Percakapan.putar(self, ["AKSA|Tinggal satu."])

# ------------------------------------------------------------------ 5. TIBA DI L2: ARUS KEMBALI KE PUSAT
func _tiba_l2(b: Node) -> void:
	if not Aksi.pemain(b) or _tahap != 3:
		return
	_tahap = 4
	for k in konduktor:
		(k.get_node("Gambar") as CanvasItem).modulate = Color(0.55, 0.6, 0.65)
		(k.get_node("Cahaya") as PointLight2D).energy = 0.0
	await Percakapan.putar(self, [
		"ALYA|Tunggu. Ada sesuatu yang tidak cocok. Arusnya tidak menuju pintu, tetapi kembali ke pusat menara.",
	])
	# arus berbalik ke inti
	for c in cincin:
		create_tween().tween_property(c, "nyala", 0.8, 0.8)
	create_tween().tween_property(cahaya_inti, "energy", 0.7, 0.8)
	await Percakapan.putar(self, [
		"NARA|Sistem ini menggunakan energi balik untuk memeriksa identitas pengguna.",
		"AKSA|Lagi-lagi identitas.",
		"ALYA|Sepertinya kota ini sangat ingin tahu siapa dirimu.",
	])
	panel.atur_aktif(true)

# ------------------------------------------------------------------ 6-8. PANEL TERAKHIR, SINKRONISASI
func _pakai_panel() -> void:
	_tahap = 5
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	_kunci_pemain(true)
	# [Aksa menyentuh panel. Simbol emas pada lengannya menyala lebih terang.]
	_suara.stream = NADA[2]
	_suara.play()
	if _nara:
		_nara.kilat_gelang(3.0)
	var emas := PointLight2D.new()
	emas.texture = preload("res://Umum/Cahaya/cahaya_radial.tres")
	emas.color = Color(1.0, 0.8, 0.35)
	emas.energy = 0.0
	emas.texture_scale = 0.8
	_pemain.add_child(emas)
	emas.position = Vector2(10, -20)
	await create_tween().tween_property(emas, "energy", 2.2, 0.5).finished
	(panel.get_node("Layar") as Sprite2D).texture = TEX_TERMINAL_AKTIF
	# [Menara bergetar, lalu seluruh jalur energi menyala.]
	_suara.stream = BUNYI_GONG
	_suara.play()
	await _getar(0.9, 3.0)
	for l in [jalur_utama, jalur_kiri, jalur_kanan, jalur_pusat]:
		_nyalakan_jalur(l)
	for c in cincin:
		create_tween().tween_property(c, "nyala", 1.0, 0.5)
	create_tween().tween_property(cahaya_inti, "energy", 1.4, 0.6)
	_suara.stream = BUNYI_SELESAI
	_suara.play()
	create_tween().tween_property(emas, "energy", 0.0, 1.2)
	await _tunggu(0.6)
	await Percakapan.putar(self, ["SISTEM KOTA|Sinkronisasi diterima. Akses pusat... dipulihkan."], {"SISTEM KOTA": panel})
	# [Di kejauhan, sebuah menara lain menyala. Pintu besar di ujung kota terbuka perlahan.]
	if putar_sinematik:
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.bilah(true)
		if hud:
			hud.sembunyikan(true)
		_buat_kamera()
		await _gerak_kamera(Vector2(820, 168), 1.7, 1.6)
	# menara lain menyala (pilar kristal + sinar), lalu lampu kota menyala bergelombang dari menara
	create_tween().tween_property(menara_jauh, "modulate", Color(0.7, 1.4, 1.5), 0.8)
	create_tween().tween_property(cahaya_jauh, "energy", 1.2, 0.8)
	create_tween().tween_property($Jendela/SinarMenara, "modulate:a", 0.45, 1.0)
	var x_menara := menara_jauh.position.x
	for l in lampu_kota.get_children():
		var jarak_l: float = absf((l as ColorRect).position.x - x_menara)
		create_tween().tween_property(l, "color:a", randf_range(0.6, 1.0), 0.25).set_delay(0.4 + jarak_l * 0.008)
	await _tunggu(1.6)
	# pintu besar (gerbang Pusat Arsip) di ujung kota terbuka perlahan
	create_tween().tween_property(gerbang_arsip.get_node("Cahaya"), "energy", 1.3, 1.5)
	create_tween().tween_property(gerbang_arsip.get_node("Sinar"), "modulate:a", 0.5, 2.5).set_delay(0.8)
	await PintuGeser.buka(gerbang_arsip.get_node("Daun"), 3.0).finished
	await _tunggu(0.6)
	if putar_sinematik:
		var kam_p := _pemain.get_node("Camera2D") as Camera2D
		await _gerak_kamera(kam_p.get_screen_center_position(), kam_p.zoom.x, 1.4)
		kam_p.make_current()
		_kamera.queue_free()
		_sin.bilah(false)
		if hud:
			hud.sembunyikan(false)
	_kunci_pemain(false)
	await Percakapan.putar(self, [
		"NARA|Jalur menuju pusat arsip kini terbuka. Kita harus segera pergi.",
		"AKSA|Kau terdengar terburu-buru.",
		"NARA|Aktivasi ini mengirimkan sinyal ke jaringan yang lebih luas. Kita tidak tahu apa yang akan merespons.",
		"ALYA|Kalau begitu, kita jangan berlama-lama.",
	])
	_buka_pintu_keluar()
	if hud:
		hud.atur(tujuan_akhir)
	_tahap = 6

func _buka_pintu_keluar() -> void:
	(pintu_keluar.get_node("Kusen") as Sprite2D).texture = TEX_KUSEN_AKTIF
	var daun := pintu_keluar.get_node("Daun") as Sprite2D
	_suara.stream = BUNYI_PINTU
	_suara.play()
	PintuGeser.buka(daun, 1.2)
	(pintu_keluar.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)

func _keluar(b: Node) -> void:
	if not Aksi.pemain(b) or _tahap != 6:
		return
	_tahap = 7
	if scene_berikut == "":
		print("Adegan 5: pintu keluar dilewati (Adegan 6 belum ada)")
		return
	var s = Sinematik.new()
	add_child(s)
	await s.pudar(false, 0.8)
	get_tree().change_scene_to_file(scene_berikut)

# ------------------------------------------------------------------ pembantu
func _nyalakan_jalur(l: Line2D) -> void:
	l.set_meta("aktif", true)
	l.default_color = Color(1.0, 0.85, 0.45, 1.0)
	l.width = 3.0
	create_tween().tween_property(l, "width", 2.0, 0.6)

func _getar(lama: float, kuat: float) -> void:
	var kam := get_viewport().get_camera_2d()
	var n := int(lama / 0.04)
	for i in n:
		if kam:
			kam.offset = Vector2(randf_range(-kuat, kuat), randf_range(-kuat, kuat))
		await _tunggu(0.04)
	if kam:
		kam.offset = Vector2.ZERO

func _kunci_pemain(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa and kunci:
		aksa.play("idle")
	if _nara:
		_nara.tunda_petunjuk = 9999.0 if kunci else 20.0

func _kaki() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

func _tempatkan_pemain(kaki_baru: Vector2) -> void:
	_pemain.global_position += kaki_baru - _kaki()
	_pemain.velocity = Vector2.ZERO
	var kam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if kam:
		kam.reset_smoothing()

func _layar_warna(c: Color) -> CanvasLayer:
	var lapis := CanvasLayer.new()
	lapis.layer = 50
	var r := ColorRect.new()
	r.color = c
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	return lapis

func _buat_kamera() -> void:
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	_kamera = Camera2D.new()
	_kamera.limit_left = kam_p.limit_left
	_kamera.limit_right = kam_p.limit_right
	_kamera.limit_top = kam_p.limit_top
	_kamera.limit_bottom = kam_p.limit_bottom
	add_child(_kamera)
	_kamera.global_position = kam_p.get_screen_center_position()
	_kamera.zoom = kam_p.zoom
	_kamera.make_current()

func _gerak_kamera(ke: Vector2, zoom: float, lama: float) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik).timeout
