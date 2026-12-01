# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# BAB 1 - ADEGAN 2: Reruntuhan KARANTINA  (gameplay, Lorong Gate of Equator)
# Naskah: storyline Bab 1 Adegan 2. Urutan:
#   1. Kontrol diserahkan (sesudah Adegan 1). Koridor remang, neon berkedip, brankar medis berkarat.
#      Rintangan (fungsi naskah "melompat dan menghindar rintangan"; semua TANPA HP):
#      (1) tumpukan brankar 2 tile, (2) lubang 3 tile (jatuh = kembali ke tepi), (4) dua kabel memercik,
#      (5) reruntuhan 3 tile (+ fragmen arsip opsional di atasnya).
#   2. (3) Terminal usang [E]: AKSA / NARA (Resonansi) -> aksara emas menjalar, layar menampilkan log.
#      NARA Log 442 / AKSA / ALYA (melihat brankar kosong, lalu menoleh) / AKSA / ALYA / AKSA /
#      NARA (tertawa kecil) / AKSA (heran) / NARA (terdiam sejenak).
#   3. Pemicu dekat pintu: NARA "Ada pergerakan di ruang dekontaminasi di depan. Hati-hati, Aksa, Alya."
#      (kalimat terakhir NARA di naskah dipindah ke pemicu ini sesuai denah yang disetujui -> SPEK 🟡)
#   4. Tujuan: masuki ruang dekontaminasi. Pintu masih terkunci sampai Adegan 3 dibuat (`adegan3_siap`).
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const AksaraEmas = preload("res://Bab1_GerbangKhatulistiwa/Adegan2_ReruntuhanKarantina/aksara_emas.gd")
const TEX_TERMINAL_AKTIF := preload("res://Bab3_KotaAnanta/GedungHunian/terminal_aktif.png")
const BUNYI_ISI := preload("res://SFX/Interaction/resonance_charge_01.wav")
const BUNYI_NYALA := preload("res://SFX/Interaction/resonance_success.wav")
const BUNYI_KETIK := preload("res://SFX/Interaction/terminal_beep_02.wav")
const LOG_442 := "CATATAN LOG 442\n\"Subjek menunjukkan reaksi agresif terhadap sel energi modern. Mutasi seluler tidak bisa dibalikkan. Karantina level 4 diberlakukan.\""

@export var tujuan_terminal := "Periksa terminal yang masih menyala"      # BUKAN dari naskah (teks HUD)
@export var tujuan_akhir := "Menuju ruang dekontaminasi"                  # BUKAN dari naskah (teks HUD)
@export var x_dekat_terminal := 1900.0
@export var x_brankar_kosong := 2172.0
## Adegan 3 (Ruang Dekontaminasi) belum dibuat: selama false, pintu tetap terkunci.
@export var adegan3_siap := false

@onready var terminal = get_node("../Koridor/Terminal")
@onready var layar: Sprite2D = get_node("../Koridor/Terminal/Layar")
@onready var log_panel: Node2D = get_node("../Koridor/Terminal/Log")
@onready var log_teks: Label = get_node("../Koridor/Terminal/Log/Teks")

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var terminal_selesai := false
var peringatan_selesai := false
var _tujuan_terminal_dipasang := false

func _ready() -> void:
	_akar = get_parent()
	terminal.dipakai.connect(_pakai_terminal)
	terminal.atur_aktif(false)
	get_node("../Koridor/PemicuNara").body_entered.connect(_pemicu_nara)
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")
	var a1 = get_node("../Adegan1")
	while not a1.selesai:
		await _frame()
	terminal.atur_aktif(true)

func _process(_d: float) -> void:
	if _pemain == null or terminal_selesai or _tujuan_terminal_dipasang or not terminal.aktif:
		return
	if _pemain.global_position.x + 70.0 > x_dekat_terminal:
		_tujuan_terminal_dipasang = true
		var hud = get_tree().get_first_node_in_group("tujuan_hud")
		if hud:
			hud.selesai()
			await _tunggu(2.8)
			if not terminal_selesai:
				hud.atur(tujuan_terminal)

# ------------------------------------------------------------------ TERMINAL (Log 442)
func _pakai_terminal() -> void:
	_pemain.terkunci = true
	_hadap_pemain(terminal.global_position.x)
	await Percakapan.putar(self, [
		"AKSA|Terminal ini masih memiliki daya.",
		"NARA|Coba sentuh panelnya, Aksa. Gunakan Resonansimu untuk mem-bypass sirkuit matinya.",
	])
	# Aksa menempelkan tangan; aksara emas menjalar; layar terminal menyala menampilkan log eksperimen
	await _resonansi_terminal()
	# Nara pindah ke kiri bawah supaya gelembungnya tidak menutupi layar log
	if _nara:
		_nara.pindah_ke(terminal.global_position + Vector2(-175, -60))
	await Percakapan.putar(self, [
		"NARA|Catatan Log 442. \"Subjek menunjukkan reaksi agresif terhadap sel energi modern. Mutasi seluler tidak bisa dibalikkan. Karantina level 4 diberlakukan.\"",
		"AKSA|Mereka bereksperimen dengan energi yang menopang Saranjana?",
	])
	if _nara:
		_nara.pindah_ke(null)
	# ALYA (melihat-lihat brankar kosong)
	if _alya:
		await _alya.pergi_ke(x_brankar_kosong, 3.0)
		_alya.hadap_paksa = 1.0
		await _tunggu(0.6)
	await Percakapan.putar(self, ["ALYA|Membayangkan hidup terkunci di sini sambil diuji coba..."])
	# (menoleh ke Aksa)
	if _alya:
		_alya.hadap_paksa = -1.0 if _pemain.global_position.x + 70.0 < _alya.global_position.x else 1.0
		await _tunggu(0.4)
	await Percakapan.putar(self, [
		"ALYA|Ugh, maaf maaf. Aku tidak bermaksud menyinggung kehidupanmu di Sektor 07.",
		"AKSA|Tidak masalah. Setidaknya di Sektor 07 aku masih bisa memakan bubur sintetis rasa ayam yang kau selundupkan.",
		"ALYA|Hei! Bubur itu karya besar kulinarku! Kalau kau tidak suka, harusnya kau bilang dari awal.",
		"AKSA|Aku bilang aku memakannya, bukan menikmatinya.",
	])
	# NARA (tertawa kecil secara holografis)
	_tawa_nara()
	await Percakapan.putar(self, [
		"NARA|Makanan sintetis tidak akan pernah bisa menggantikan sup hangat buatan rumah. Suatu saat nanti, mungkin kau akan mencicipi makanan yang sebenarnya, Aksa.",
		"AKSA|AI sepertimu tahu soal rasa makanan?",
	])
	# NARA (terdiam sejenak)
	if _nara:
		_nara.berkedip(0.5)
	await _tunggu(1.4)
	await Percakapan.putar(self, ["NARA|Tentu saja, semua data kehidupan manusia sudah ada didalam memoriku jauh sebelum ini."])
	if _alya:
		_alya.lepas_arahan()
	_pemain.terkunci = false
	terminal_selesai = true
	create_tween().tween_property(log_panel, "modulate:a", 0.0, 1.5).set_delay(2.0)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
		await _tunggu(2.8)
		hud.atur(tujuan_akhir)

func _resonansi_terminal() -> void:
	var tangan: Vector2 = _nara.posisi_gelang() if _nara else _pemain.global_position
	if _nara:
		_nara.kilat_gelang(3.0)
	_bunyi(BUNYI_ISI, -6.0)
	var e = AksaraEmas.new()
	_akar.add_child(e)
	await e.jalankan(tangan, layar.global_position, 46.0)
	layar.texture = TEX_TERMINAL_AKTIF
	_bunyi(BUNYI_NYALA, -6.0)
	var cahaya := get_node("../Koridor/CahayaCeruk") as PointLight2D
	create_tween().tween_property(cahaya, "energy", 0.9, 0.6)
	# log eksperimen diketik di layar holografis di atas terminal
	log_teks.text = LOG_442
	log_teks.visible_characters = 0
	log_panel.modulate.a = 0.0
	log_panel.visible = true
	create_tween().tween_property(log_panel, "modulate:a", 1.0, 0.4)
	var n := LOG_442.length()
	var i := 0
	while i < n:
		i = mini(i + 3, n)
		log_teks.visible_characters = i
		if i % 12 == 0:
			_bunyi(BUNYI_KETIK, -20.0)
		await _frame()
	await _tunggu(0.6)

func _tawa_nara() -> void:
	if _nara == null:
		return
	# "tertawa kecil secara holografis": Nara memantul kecil dua kali & menyala sesaat
	_nara.menyala_penuh(0.8)
	var b := _nara.get_node("Badan") as Node2D
	var tw := create_tween()
	for k in 2:
		tw.tween_property(b, "position:y", -3.0, 0.09)
		tw.tween_property(b, "position:y", 0.0, 0.09)

# ------------------------------------------------------------------ PERINGATAN NARA (dekat pintu)
func _pemicu_nara(b: Node) -> void:
	if b != _pemain or not terminal_selesai or peringatan_selesai:
		return
	peringatan_selesai = true
	if _nara:
		_nara.berkedip(0.3)
	await Percakapan.putar(self, ["NARA|Ada pergerakan di ruang dekontaminasi di depan. Hati-hati, Aksa, Alya."])
	if adegan3_siap:
		pass        # Adegan 3 menyambung dari sini (buka pintu, masuk ruang bundar)

# ------------------------------------------------------------------ pembantu
func _hadap_pemain(x: float) -> void:
	var kanan: bool = x > _pemain.global_position.x + 70.0
	_pemain.facing = "walk_R" if kanan else "walk_L"

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik).timeout
