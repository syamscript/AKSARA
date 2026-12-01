# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 3 - ADEGAN 2: KOTA TANPA PENGHUNI  (gameplay, Distrik Hunian, eksplorasi + pemindai)
# Naskah: storyline Bab 3 Adegan 2. Urutan di jalan utama distrik (x 3470 - 4352):
#   1. Pengeras suara kota: pengumuman SISTEM KOTA patah-patah -> Alya / Aksa / Nara.
#   2. Rumah keluarga: pindai (Q) -> Echo Anak & Echo Ibu, rekaman berulang 3x lalu hilang -> Alya / Aksa.
#   3. Bingkai foto digital retak (E, opsional) -> layar tidak menyala -> Nara / Aksa.
#   4. Gerbang merah di ujung jalan (pintu gedung hunian) -> panel (E) -> simbol emas, gerbang terbuka
#      -> Alya / Aksa / Nara. Tujuan: "Temukan Arsip Distrik".
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Pilihan = preload("res://Umum/Dialog/pilihan.gd")
const Relasi = preload("res://Umum/Relasi/relasi.gd")
const GLITCH := [preload("res://SFX/UI/glitch_01.wav"), preload("res://SFX/UI/glitch_02.wav")]
const BUNYI_SENTUH := preload("res://SFX/Interaction/interact_01.wav")
const BUNYI_GAGAL := preload("res://SFX/Interaction/terminal_beep_02.wav")
const BUNYI_EMAS := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const TEX_SUARA := [
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/pengeras_suara_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/pengeras_suara_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/pengeras_suara_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/pengeras_suara_4.png"),
]
const TEX_PANEL_EMAS := preload("res://Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/Gambar/panel_emas.png")

@export var tujuan_akhir := "Temukan Arsip Distrik"

@onready var pengeras: Sprite2D = $PengerasSuara
@onready var rumah = $Rumah
@onready var echo_anak: AnimatedSprite2D = $Rumah/EchoAnak
@onready var echo_ibu: AnimatedSprite2D = $Rumah/EchoIbu
@onready var bingkai = $Bingkai
@onready var panel = $Gerbang/Panel
@onready var pintu: Sprite2D = $Gerbang/Pintu
@onready var lampu_gerbang: PointLight2D = $Gerbang/Lampu
@onready var badan_gerbang: CollisionShape2D = $Gerbang/Badan/Bentuk

var _tahap := 0            # 0 awal, 1 pengumuman selesai, 2 echo selesai, 3 gerbang terbuka
var _sibuk := false
var _suara: AudioStreamPlayer
var _t := 0.0
var _bicara_pengeras := false
var _gerbang_disapa := false

func _ready() -> void:
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -8.0
	add_child(_suara)
	echo_anak.visible = false
	echo_ibu.visible = false
	rumah.atur_aktif(false)
	bingkai.atur_aktif(false)
	panel.atur_aktif(false)
	$PemicuPengumuman.body_entered.connect(_masuk_pengumuman)
	$Gerbang/PemicuDekat.body_entered.connect(_dekat_gerbang)
	rumah.dipakai.connect(_putar_echo)
	bingkai.dipakai.connect(_sentuh_bingkai)
	panel.dipakai.connect(_buka_gerbang)

func _process(delta: float) -> void:
	_t += delta
	# pengeras suara: LED berkedip saat berbicara
	if _bicara_pengeras:
		pengeras.texture = TEX_SUARA[int(_t * 10.0) % 4]
		pengeras.modulate = Color(1, 1, 1) * (0.8 + 0.4 * absf(sin(_t * 17.0)))
	else:
		pengeras.texture = TEX_SUARA[0]
		pengeras.modulate = Color(0.4, 0.45, 0.48)
	# gerbang terkunci: lampu merah berdenyut
	if _tahap < 3:
		lampu_gerbang.energy = 0.6 + 0.35 * absf(sin(_t * 3.0))

func _pemain(b: Node) -> bool:
	return b is CharacterBody2D and b.name == "Player"

# ------------------------------------------------------------------ 1. PENGUMUMAN KOTA
func _masuk_pengumuman(b: Node) -> void:
	if _tahap != 0 or _sibuk or not _pemain(b):
		return
	_sibuk = true
	_bicara_pengeras = true
	_gangguan()
	await Percakapan.putar(self, [
		"SISTEM KOTA|Selamat... datang... warga Ananta. Kualitas udara... status... stabil. Selamat... menjalani hari.",
	], {"SISTEM KOTA": pengeras})
	_bicara_pengeras = false
	await Percakapan.putar(self, [
		"ALYA|Rasanya aneh. Seolah-olah semua orang baru saja keluar sebentar.",
		"AKSA|Tapi mereka tidak pernah kembali.",
		"NARA|Aktivitas biologis tidak terdeteksi. Namun, beberapa perangkat masih menyimpan rekaman aktivitas warga.",
	])
	_tahap = 1
	rumah.atur_aktif(true)
	_sibuk = false

## Bunyi gangguan acak selama pengumuman (suara patah-patah)
func _gangguan() -> void:
	while _bicara_pengeras:
		await (Engine.get_main_loop() as SceneTree).create_timer(randf_range(0.5, 1.3)).timeout
		if not _bicara_pengeras:
			return
		_suara.stream = GLITCH[randi() % 2]
		_suara.pitch_scale = randf_range(0.8, 1.2)
		_suara.play()
		pengeras.visible = false
		await (Engine.get_main_loop() as SceneTree).create_timer(0.06).timeout
		pengeras.visible = true

# ------------------------------------------------------------------ 2. REKAMAN KELUARGA (ECHO)
func _putar_echo() -> void:
	_sibuk = true
	var nara = get_tree().get_first_node_in_group("nara")
	if nara:
		nara.pindah_ke(rumah.global_position + Vector2(-20, -150))
	await (Engine.get_main_loop() as SceneTree).create_timer(0.6).timeout
	for ulang in 3:
		var singkat := ulang > 0
		# anak berlari dari kiri ke depan pintu
		echo_anak.position = Vector2(-120, -32)
		echo_anak.flip_h = false
		echo_anak.play("lari")
		await _muncul(echo_anak, 0.25)
		var tw := create_tween()
		tw.tween_property(echo_anak, "position:x", -36.0, 1.1 if not singkat else 0.8)
		await tw.finished
		echo_anak.play("diam")
		await Percakapan.putar(self, ["ECHO ANAK|Ibu! Lihat, aku berhasil menyalakan lampunya!"], {"ECHO ANAK": echo_anak})
		await _muncul(echo_ibu, 0.3)
		echo_ibu.play("panggil")
		await Percakapan.putar(self, ["ECHO IBU|Jangan terlalu dekat dengan panel itu. Nanti kau membuat ayahmu khawatir lagi."], {"ECHO IBU": echo_ibu})
		# gambar terputus
		await _terputus()
		await (Engine.get_main_loop() as SceneTree).create_timer(0.5 if not singkat else 0.3).timeout
	if nara:
		nara.pindah_ke(null)
	await Percakapan.putar(self, [
		"ALYA|Mereka terlihat... biasa saja.",
		"AKSA|Memangnya kau berharap apa?",
		"ALYA|Entahlah. Setelah melihat semua mutan dan reruntuhan, aku lupa bahwa orang-orang yang tinggal di sini dulu mungkin hanya memikirkan hal sederhana. Pulang, makan malam, bertemu keluarga.",
		"AKSA|Hal-hal yang tidak pernah tercatat dalam arsip penelitian.",
	])
	var pemain: Node2D = get_tree().current_scene.find_child("Player", true, false) as Node2D if get_tree().current_scene else null
	if pemain and "terkunci" in pemain:
		pemain.terkunci = true
	var idx: int = await Pilihan.tampil(self, [
		"Tanya Nara soal catatan warga",
		"Curiga Nara tahu lebih banyak",
		"Tenangkan Alya",
	])
	if pemain and "terkunci" in pemain:
		pemain.terkunci = false
	var kode: String = ["A", "B", "C"][idx]
	Relasi.catat_pilihan("bab3_echo_keluarga", kode)
	match kode:
		"A":
			await Percakapan.putar(self, [
				"AKSA|Nara, apa arsip kota pernah mencatat nama-nama mereka?",
				"NARA|Data kependudukan berada di sektor pusat. Aku akan mencarinya saat kita tiba di sana.",
			])
		"B":
			await Percakapan.putar(self, [
				"AKSA|Kau selalu menyebut semuanya sebagai 'data biologis'. Memangnya kau tidak merasa ada yang aneh?",
				"NARA|...Aku mencatat fakta yang tersisa, Aksa. Bukan untuk menyembunyikannya darimu.",
			])
		"C":
			await Percakapan.putar(self, [
				"AKSA|Setidaknya mereka masih punya rumah yang tenang sebelum semuanya terjadi, Alya.",
				"ALYA|Ya... semoga saja mereka sempat saling menjaga.",
			])
	_tahap = 2
	bingkai.atur_aktif(true)
	panel.atur_aktif(true)
	_sibuk = false

func _muncul(s: CanvasItem, lama: float) -> void:
	s.modulate.a = 0.0
	s.visible = true
	await create_tween().tween_property(s, "modulate:a", 1.0, lama).finished

func _terputus() -> void:
	_suara.stream = GLITCH[randi() % 2]
	_suara.play()
	for i in 6:
		var v := i % 2 == 0
		echo_anak.visible = v
		echo_ibu.visible = v
		echo_anak.position.x += randf_range(-4, 4)
		await (Engine.get_main_loop() as SceneTree).create_timer(0.05).timeout
	echo_anak.visible = false
	echo_ibu.visible = false

# ------------------------------------------------------------------ 3. BINGKAI FOTO DIGITAL
func _sentuh_bingkai() -> void:
	_suara.stream = BUNYI_SENTUH
	_suara.play()
	var foto := bingkai.get_node("Foto") as CanvasItem
	await (Engine.get_main_loop() as SceneTree).create_timer(0.3).timeout
	_suara.stream = BUNYI_GAGAL
	_suara.pitch_scale = 0.7
	_suara.play()
	await create_tween().tween_property(foto, "modulate", Color(1.25, 1.25, 1.3), 0.08).finished   # nyaris menyala...
	await create_tween().tween_property(foto, "modulate", Color.WHITE, 0.3).finished               # ...tetapi tidak
	_suara.pitch_scale = 1.0
	await Percakapan.putar(self, [
		"NARA|Ada sesuatu yang ingin kau katakan, Aksa?",
		"AKSA|Tidak. Aku hanya berpikir... sebuah kota bisa menyimpan begitu banyak hal, tetapi tidak satu pun bisa mengembalikan orang-orangnya.",
	])

# ------------------------------------------------------------------ 4. GERBANG DISTRIK
func _dekat_gerbang(b: Node) -> void:
	if not _pemain(b) or _gerbang_disapa or _tahap < 2:
		return
	_gerbang_disapa = true
	await Percakapan.putar(self, ["NARA|Gerbang ini membutuhkan otorisasi lama. Aksa, coba dekatkan tanganmu ke panel."])

func _buka_gerbang() -> void:
	_sibuk = true
	var nara = get_tree().get_first_node_in_group("nara")
	if nara:
		nara.kilat_gelang(2.2)
	_suara.stream = BUNYI_EMAS
	_suara.play()
	var layar := panel.get_node("Layar") as Sprite2D
	layar.texture = TEX_PANEL_EMAS
	var tw := create_tween()
	tw.tween_property(layar, "modulate", Color(1.8, 1.6, 1.0), 0.2)
	tw.tween_property(layar, "modulate", Color.WHITE, 0.8)
	lampu_gerbang.color = Color(1.0, 0.8, 0.4)
	await (Engine.get_main_loop() as SceneTree).create_timer(0.9).timeout
	_tahap = 3
	_suara.stream = BUNYI_PINTU
	_suara.play()
	var tw_p := create_tween().set_parallel()
	tw_p.tween_property(pintu, "position:y", pintu.position.y - 128.0, 1.4).set_trans(Tween.TRANS_QUAD)
	tw_p.tween_property(pintu, "modulate:a", 0.0, 1.4).set_ease(Tween.EASE_IN)
	await tw_p.finished
	badan_gerbang.set_deferred("disabled", true)
	create_tween().tween_property(lampu_gerbang, "energy", 0.25, 1.5)
	await Percakapan.putar(self, [
		"ALYA|Itu tadi bahkan tidak meminta kata sandi.",
		"AKSA|Mungkin kota ini ramah kepada tamu.",
		"NARA|Bukan. Sistem tidak menganggapmu sebagai tamu.",
		"AKSA|Lalu sebagai apa?",
		"NARA|Aku belum tahu. Kita harus berhati-hati.",
	])
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
		await (Engine.get_main_loop() as SceneTree).create_timer(2.8).timeout
		hud.atur(tujuan_akhir)
	_sibuk = false
