# BAB 2 - ADEGAN 2: JEJAK YANG BERUBAH  (gameplay, Jalur Bioluminesen) - eksplorasi & puzzle Resonansi
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 2. Urutan:
#   1. Menyusuri akar besar yang membentuk jembatan alami; sebagian jalur runtuh; lonceng rendah berkala (level).
#   2. Persimpangan: jalur yang tadi terbuka (terowongan di kiri) tertutup akar; jalur lain tumbuh dari dinding
#      menjadi tangga ke platform atas. ALYA / AKSA / ALYA / NARA.
#   3. Prompt [E] Interaksi di panel akar (pangkal): Resonansi -> aliran energi mengikuti jalur bercahaya ke dua simpul.
#      Simpul 1: lintasan akar yang bergerak berhenti & memanjang. Simpul 2: akar menahan posisi & membentuk jembatan.
#   4. AKSA / NARA / ALYA / AKSA; Alya menoleh, berjalan mendekat; ALYA.
#   5. Terminal tua berlumut, prompt [E] Arsip: Resonansi menghidupkan layar. NARA (catatan 018) / AKSA / NARA / ALYA.
#      Nara diam lebih lama; baris rusak "AKTIVITAS PENJAGA — STATUS: TIDAK STABIL" berkedip, layar padam. AKSA / NARA.
#   6. Tujuan "Temukan sumber aktivitas di Lembah Spora".
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const BUNYI_AKAR := [preload("res://SFX/Environment/wood_creak_01.wav"), preload("res://SFX/Environment/wood_creak_02.wav")]
const BUNYI_ISI := preload("res://SFX/Interaction/resonance_charge_01.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_TERMINAL := preload("res://SFX/Interaction/terminal_beep_01.wav")
const BUNYI_RUSAK := preload("res://SFX/UI/glitch_01.wav")
const BUNYI_ARSIP := preload("res://SFX/Interaction/archive_pickup.wav")
const BUNYI_NADA := [preload("res://SFX/Resonansi/resonance_note_2.wav"), preload("res://SFX/Resonansi/resonance_note_5.wav")]
const TEKS_TERMINAL := "ARSIP PEMELIHARAAN · CATATAN 018\nPertumbuhan jalur akar berhasil disinkronkan dengan kebutuhan habitat. Sistem akan menyesuaikan jalur berdasarkan perubahan populasi dan suplai energi."
const TEKS_RUSAK := "AKTIVITAS PENJAGA — STATUS: TIDAK STABIL"

@export var tujuan_simpul := "Alirkan Resonansi ke dua simpul (%d/2)"      # BUKAN dari naskah (teks HUD)
@export var tujuan_menara := "Capai Menara Pemeliharaan"                   # dari naskah (lanjutan Adegan 1)
@export var tujuan_lembah := "Temukan sumber aktivitas di Lembah Spora"    # dari naskah

var simpang_mulai := false
var puzzle_aktif := false
var puzzle_selesai := false
var terminal_selesai := false
var selesai := false
var berikut := 0

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var _sin
var _jalur: Array[Vector2] = []      # titik lokal Aliran: panel -> simpul 1 -> simpul 2 -> ujung jembatan
var _ruas := [1, 3, 5]               # indeks akhir ruas tiap tahap (panel..simpul1, ..simpul2, ..jembatan)
var _t := 0.0
var _p_aktif = null

@onready var simpang: Node2D = get_node("../Simpang")
@onready var panel = get_node("../Simpang/Panel")
@onready var simpul := [get_node("../Simpang/Simpul1"), get_node("../Simpang/Simpul2")]
@onready var lintasan = get_node("../Simpang/Lintasan")
@onready var jembatan = get_node("../Simpang/Jembatan")
@onready var aliran: Line2D = get_node("../Simpang/Aliran")
@onready var denyut: Node2D = get_node("../Simpang/Denyut")
@onready var terminal = get_node("../Simpang/Terminal")

func _ready() -> void:
	_akar = get_parent()
	get_node("../Simpang/PemicuSimpang").body_entered.connect(_masuk_simpang)
	panel.dipakai.connect(_mulai_puzzle)
	terminal.dipakai.connect(_baca_terminal)
	for s in simpul:
		s.disentuh.connect(_simpul_disentuh)
	lintasan.bergerak = true                  # lintasan sudah "bergerak" sejak awal (jalur berubah)
	var g := func(p: Vector2) -> Vector2: return aliran.to_local(p)
	_jalur = [g.call(panel.global_position + Vector2(0, -42)), g.call(Vector2(1990, 600)), g.call(Vector2(2030, 470)),
		g.call(simpul[0].global_position), g.call(Vector2(2430, 456)), g.call(simpul[1].global_position),
		g.call(Vector2(2910, 460)), g.call(Vector2(3060, 440))]
	_ruas = [3, 5, 7]
	aliran.points = PackedVector2Array()
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(delta: float) -> void:
	_t += delta
	if puzzle_aktif and berikut < 2:
		# denyut energi merambat di ruas berikutnya (menunjukkan arah aliran)
		var awal: int = 0 if berikut == 0 else _ruas[berikut - 1]
		var akhir: int = _ruas[berikut]
		var k := fmod(_t * 0.7, 1.0) * (akhir - awal)
		var i := mini(int(k), akhir - awal - 1)
		denyut.position = aliran.position + _jalur[awal + i].lerp(_jalur[awal + i + 1], k - i)

# ------------------------------------------------------------------ 2. PERSIMPANGAN
func _masuk_simpang(b: Node) -> void:
	if b != _pemain or simpang_mulai:
		return
	var a1 = get_node_or_null("../Adegan1")
	if a1 and not a1.selesai:
		return
	simpang_mulai = true
	_pemain.terkunci = true
	_pemain.velocity.x = 0.0
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	await _tunggu(0.5)
	# jalur di sebelah kiri (terowongan) perlahan tertutup akar
	var ter := simpang.get_node("Terowongan")
	_bunyi(BUNYI_AKAR[0], -6.0)
	ter.get_node("AkarTutup").tumbuh_ke(1.0, 2.4)
	create_tween().tween_property(ter.get_node("CahayaDalam"), "energy", 0.05, 2.4)
	await _tunggu(1.4)
	# jalur lain tumbuh dari dinding membentuk tangga ke platform atas
	_bunyi(BUNYI_AKAR[1], -6.0)
	simpang.get_node("Tangga/Pijak1").tumbuh_ke(1.0, 1.4)
	await _tunggu(0.6)
	simpang.get_node("Tangga/Pijak2").tumbuh_ke(1.0, 1.4)
	await _tunggu(0.6)
	await simpang.get_node("Tangga/Pijak3").tumbuh_ke(1.0, 1.4)
	await _tunggu(0.3)
	await Percakapan.putar(self, [
		"ALYA|Aku yakin tadi jalan di sebelah kiri masih terbuka.",
		"AKSA|Kau yakin atau berharap?",
		"ALYA|Aku yakin delapan puluh persen. Dua puluh persen sisanya adalah kemungkinan hutan ini memang tidak menyukaiku.",
		"NARA|Perubahan tersebut mengikuti aliran energi. Aksa, gunakan Resonansi pada simpul di pangkal akar. Kita perlu mengalihkan arus agar lintasan berhenti bergerak.",
	])
	_sin.bilah(false)
	_pemain.terkunci = false
	if _alya:
		_alya.jaga_di(get_node("../Simpang/TitikAlyaPanel").global_position)
	panel.atur_aktif(true)
	_atur_tujuan(tujuan_simpul % 0)
	_petunjuk(PengaturanInput.prompt("interaksi", "Interaksi"))                                  # prompt dari naskah

# ------------------------------------------------------------------ 3. PUZZLE RESONANSI (panel -> 2 simpul)
func _mulai_puzzle() -> void:
	if puzzle_aktif or puzzle_selesai:
		return
	_tutup_petunjuk()
	puzzle_aktif = true
	berikut = 0
	_bunyi(BUNYI_ISI, -6.0)
	if _nara:
		_nara.kilat_gelang(3.0)
	var inti := panel.get_node("Inti") as Sprite2D
	inti.texture = simpul[0].tekstur_nyala
	create_tween().tween_property(panel.get_node("Cahaya"), "energy", 0.9, 0.6)
	_tampil_aliran(_ruas[0])
	denyut.visible = true
	simpul[0].atur(false, true)
	if _alya:
		_alya.jaga_di(null)
	_petunjuk("Ikuti jalur bercahaya: sentuh simpul dengan %s" % PengaturanInput.teks("interaksi"), false, 5.0)   # BUKAN dari naskah

func _simpul_disentuh(s) -> void:
	if not puzzle_aktif:
		return
	var i: int = simpul.find(s)
	if i != berikut:
		return
	s.atur(true, false)
	_bunyi(BUNYI_NADA[i], -4.0)
	berikut += 1
	_atur_tujuan(tujuan_simpul % berikut)
	if i == 0:
		# arus dialihkan: lintasan berhenti bergerak dan memanjang penuh
		_bunyi(BUNYI_AKAR[1], -6.0)
		lintasan.tumbuh_ke(1.0, 1.4)
		_tampil_aliran(_ruas[1])
		simpul[1].atur(false, true)
	else:
		_tampil_aliran(_ruas[2])
		await _selesai_puzzle()

func _selesai_puzzle() -> void:
	puzzle_aktif = false
	puzzle_selesai = true
	denyut.visible = false
	_tutup_petunjuk()
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	# akar menahan posisinya dan membentuk jembatan
	_bunyi(BUNYI_AKAR[0], -4.0)
	await jembatan.tumbuh_ke(1.0, 2.2)
	_bunyi(BUNYI_SELESAI, -4.0)
	for s in simpul:
		s.cahaya.texture_scale *= 1.5
	aliran.width *= 1.5
	await _tunggu(0.6)
	await _kumpulkan_alya()
	await Percakapan.putar(self, [
		"AKSA|Akar-akar ini bergerak seperti bagian dari satu tubuh.",
		"NARA|Karena mereka memang berbagi jaringan pengatur. Setiap perubahan pada satu simpul dapat memengaruhi bagian lain.",
		"ALYA|Seperti kota. Satu sistem rusak, semuanya ikut berubah.",
		"AKSA|Bedanya, hutan ini tidak dibangun untuk mengurung siapa pun.",
	])
	# [Alya menoleh kepada Aksa; ia memahami Aksa sedang mengingat Sektor 07; tidak membantah, hanya berjalan mendekat]
	_pemain.terkunci = true
	if _alya:
		var kx := _kaki_pemain().x
		var sisi := -1.0 if _alya.global_position.x < kx else 1.0
		_alya.hadap_paksa = -sisi
		await _tunggu(0.8)
		await _alya.pergi_ke(kx + sisi * 26.0, 2.0)
		_alya.hadap_paksa = -sisi
		await _tunggu(0.4)
	await Percakapan.putar(self, ["ALYA|Mungkin tidak. Tapi bukan berarti semua yang dibuat manusia pasti tahu kapan harus berhenti."])
	if _alya:
		_alya.hadap_paksa = 0.0
		_alya.lepas_arahan()
	_pemain.terkunci = false
	terminal.atur_aktif(true)
	_atur_tujuan(tujuan_menara)

# ------------------------------------------------------------------ 5. TERMINAL TUA (Arsip catatan 018)
func _baca_terminal() -> void:
	if terminal_selesai:
		return
	terminal_selesai = true
	_pemain.terkunci = true
	_pemain.velocity.x = 0.0
	if _nara:
		_nara.kilat_gelang(2.0)
	_bunyi(BUNYI_TERMINAL, -6.0)
	# Resonansi Aksa menghidupkan layar dengan beberapa baris catatan
	var layar := terminal.get_node("Layar") as Sprite2D
	layar.texture = load("res://Bab3_KotaAnanta/GedungHunian/terminal_aktif.png")
	create_tween().tween_property(terminal.get_node("Cahaya"), "energy", 0.8, 0.5)
	var log := terminal.get_node("Log") as Node2D
	var teks := log.get_node("Teks") as Label
	teks.text = TEKS_TERMINAL
	teks.visible_ratio = 0.0
	log.visible = true
	create_tween().tween_property(teks, "visible_ratio", 1.0, 2.0)
	_catat_arsip()
	await _tunggu(0.6)
	await Percakapan.putar(self, [
		"NARA|Arsip pemeliharaan. Catatan nomor 018. \"Pertumbuhan jalur akar berhasil disinkronkan dengan kebutuhan habitat. Sistem akan menyesuaikan jalur berdasarkan perubahan populasi dan suplai energi.\"",
		"AKSA|Mereka membuat hutan ini untuk mengatur dirinya sendiri.",
		"NARA|Untuk menjaga keseimbangan, kemungkinan besar.",
		"ALYA|Lalu siapa yang menjaga penjaganya?",
	])
	_pemain.terkunci = true
	# Nara diam sedikit lebih lama dari biasanya; satu baris rusak berkedip, lalu layar padam
	if _nara:
		_nara.berkedip(1.4)
	_bunyi(BUNYI_RUSAK, -8.0)
	teks.text = TEKS_RUSAK
	teks.visible_ratio = 1.0
	teks.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))
	for i in 8:
		teks.visible = i % 2 == 0
		await _tunggu(0.32)
	teks.visible = true
	await _tunggu(0.6)
	log.visible = false
	layar.texture = load("res://Bab3_KotaAnanta/GedungHunian/terminal_mati.png")
	create_tween().tween_property(terminal.get_node("Cahaya"), "energy", 0.0, 0.4)
	await _tunggu(0.6)
	await Percakapan.putar(self, [
		"AKSA|Nara?",
		"NARA|Aku belum dapat memastikan arti catatan tersebut. Kita sebaiknya melanjutkan perjalanan.",
	])
	_pemain.terkunci = false
	_atur_tujuan(tujuan_lembah)
	selesai = true

func _catat_arsip() -> void:
	var id := "bab2_catatan_018"
	if Arsip.sudah(id):
		return
	Arsip.catat_bab(id, "bab2")
	Arsip.catat(id, "ARSIP PEMELIHARAAN: Catatan 018", TEKS_TERMINAL.get_slice("\n", 1))
	_bunyi(BUNYI_ARSIP, -8.0)
	var lapis := CanvasLayer.new()
	lapis.layer = 40
	var akar_ui := Control.new()
	akar_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(akar_ui)
	var l := Label.new()
	l.text = "FRAGMEN ARSIP  %d/%d   %s Jurnal" % [Arsip.jumlah_bab("bab2"), Arsip.total_bab("bab2"), PengaturanInput.teks("jurnal")]
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", Color(0.6, 1.0, 0.75))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.anchor_left = 1.0
	l.anchor_right = 1.0
	l.offset_left = -240
	l.offset_right = -12
	l.offset_top = 12
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	akar_ui.add_child(l)
	add_child(lapis)
	var tw := l.create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lapis.queue_free)

# ------------------------------------------------------------------ pembantu
func _tampil_aliran(sampai: int) -> void:
	var titik := PackedVector2Array()
	for k in sampai + 1:
		titik.append(_jalur[k])
	aliran.points = titik

## Alya didekatkan ke Aksa sebelum dialog (bila tertinggal jauh: menyusul seperti biasa).
func _kumpulkan_alya() -> void:
	if _alya == null:
		return
	var t := 0.0
	while t < 3.0 and _alya.global_position.distance_to(_kaki_pemain()) > 160.0:
		await (Engine.get_main_loop() as SceneTree).process_frame
		t += get_process_delta_time()
	if _alya.global_position.distance_to(_kaki_pemain()) > 160.0 and _alya.has_method("_susul"):
		_alya._susul()
		await _tunggu(0.8)

func _kaki_pemain() -> Vector2:
	var s := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return _pemain.global_position + Vector2(70, 142)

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

func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false, false, true).timeout
