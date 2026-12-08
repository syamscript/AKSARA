# BAB 2 - ADEGAN 5: JALUR DI BAWAH AKAR  (gameplay, Kawasan Pemeliharaan)
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 5. Skema: Dokumen/skema_a5.png.
#   1. Lorong pemeliharaan (dinding logam ditembus batang, indikator habitat). ALYA / NARA / AKSA / NARA.
#   2. Celah, akar penyapu bergerak, celah lompat ganda. Panel Resonansi 1 (Aksa) + panel manual (Alya, area aman).
#      ALYA / AKSA / ALYA / NARA. Jalur bawah: dua katup akar putih (lewati saat padam). Panel Resonansi 2 -> jembatan turun.
#   3. Kepompong dinding terbuka: dua mutan di ruang sempit. ALYA / AKSA / NARA. Keputusan tim 7 Des 2026: serigala
#      kristal & jerat akar diganti MUTAN PELUDAH TERBANG (jalur udara, bola spora) + MUTAN PENERJANG (jalur tanah),
#      diselesaikan dengan PERFECT REFLECT + pilihan arah pantulan (Umum_Bab2/arena_reflect.gd). Masing-masing 3 HP.
#   4. Panel utama: Alya membaca diagram, Nara menerjemahkan. 7 baris. Tujuan "Buka Akses Menuju Sanctum Akar".
#   5. Lubang akar menurun -> jatuh ke WilayahSanctum (peta bersambung).
extends "res://Bab2_RimbaNiskala/Umum_Bab2/bantu_adegan.gd"

const BUNYI_PANEL := preload("res://SFX/Interaction/resonance_charge_02.wav")
const BUNYI_MANUAL := preload("res://SFX/Interaction/interact_02.wav")
const BUNYI_JEMBATAN := preload("res://SFX/Environment/metal_clang_02.wav")
const BUNYI_ENGSEL := preload("res://SFX/Environment/wood_creak_02.wav")
const BUNYI_KEPOMPONG := preload("res://SFX/Environment/glass_break_02.wav")
const BUNYI_AKAR := preload("res://SFX/Environment/wood_creak_01.wav")
const ArenaReflect := preload("res://Bab2_RimbaNiskala/Umum_Bab2/arena_reflect.gd")

@export var tujuan_sanctum := "Buka Akses Menuju Sanctum Akar"              # dari naskah
@export_file("*.tscn") var scene_berikut := ""     # dulu bab2_sanctum.tscn; kini satu peta (bab2_rimba.tscn)

var masuk := false
var panel1 := false
var panel2 := false
var mutan_muncul := false
var dijerat := 0
var panel_utama := false
var selesai := false
var _pindah := false
var _kembali := false      # sedang dikembalikan dari jalur bawah (cegah panggil ganda)
var arena: Node2D

@onready var a5: Node2D = get_node("../Pemeliharaan")
@onready var p1 = get_node("../Pemeliharaan/Panel1")
@onready var p2 = get_node("../Pemeliharaan/Panel2")
@onready var jembatan: Node2D = get_node("../Pemeliharaan/Jembatan")
@onready var mutan := [get_node("../Pemeliharaan/Mutan1"), get_node("../Pemeliharaan/Mutan2")]   # Peludah, Penerjang
@onready var penutup_lubang: Node2D = get_node("../Pemeliharaan/PenutupLubang")

func _ready() -> void:
	a5.get_node("PemicuMasuk").body_entered.connect(_masuk)
	a5.get_node("PemicuPanelUtama").body_entered.connect(_panel_utama)
	a5.get_node("PemicuLubang").body_entered.connect(_ke_sanctum)
	p1.dipakai.connect(_panel_satu)
	p2.dipakai.connect(_panel_dua)
	p1.atur_aktif(false)
	p2.atur_aktif(false)
	arena = ArenaReflect.new()
	arena.name = "ArenaReflect"
	add_child(arena)
	arena.mutan_tumbang.connect(func(_m): _satu_dijerat())
	arena.ulang.connect(func():
		dijerat = 0
		_atur_tujuan("Hadapi kedua organisme (0/2)"))
	# pilar akar tetap sebagai hiasan; tidak lagi menghalangi (terjangan & pantulan butuh ruang terbuka)
	for pil in get_tree().get_nodes_in_group("pilar_akar"):
		var b := pil.get_node_or_null("Badan/Bentuk") as CollisionShape2D
		if b:
			b.set_deferred("disabled", true)
	for k in a5.get_node("Indikator").get_children():
		if k is Line2D:
			k.set_meta("dasar", (k as Node2D).scale)
	_siapkan_tokoh.call_deferred()

func _process(delta: float) -> void:
	super._process(delta)
	# indikator habitat berubah terlalu cepat (kelembapan, aliran energi, populasi)
	for k in a5.get_node("Indikator").get_children():
		if not (k is Line2D):
			continue
		var b := k as Node2D
		var d: Vector2 = b.get_meta("dasar", Vector2.ONE)
		b.scale.y = d.y * (0.3 + 0.7 * absf(sin(_t_bantu * (3.0 + b.get_index() * 1.7))))
	# Jalur bawah (lantai y 856, x 2800-3300) hanya boleh dituruni setelah Panel 1.
	# Dinding Lantai3 di x 2800 setinggi 220 px tidak bisa dipanjat kembali, jadi pemain
	# yang jatuh ke sana lebih awal dikembalikan ke titik aman seperti jatuh ke jurang.
	if panel1 or _kembali or _pemain == null or _akar == null:
		return
	var kaki := _kaki()
	if kaki.x > _o().x + 2810.0 and kaki.x < _o().x + 3300.0 and kaki.y > 700.0:
		_kembali = true
		await _akar._jatuh(_pemain)
		_kembali = false

# ------------------------------------------------------------------ 1. LORONG
func _masuk(b: Node) -> void:
	if b != _pemain or masuk:
		return
	var a4 = get_node_or_null("../Adegan4")
	if a4 and not a4.selesai:
		return
	masuk = true
	await _ucap([
		"ALYA|Tempat ini seperti ruang mesin yang ditelan hutan.",
		"NARA|Kawasan ini mengatur suplai energi dan pertumbuhan Rimba Niskala. Jika pusatnya tidak stabil, seluruh ekosistem dapat bereaksi secara tidak terduga.",
		"AKSA|Termasuk mutan tadi?",
		"NARA|Kemungkinan besar.",
	])
	p1.atur_aktif(true)
	_zoom_area(true)                         # panel, katup & jembatan terlihat utuh
	_atur_tujuan("Turunkan jembatan pemeliharaan")                 # BUKAN dari naskah (teks HUD)

# ------------------------------------------------------------------ 2. PANEL & JEMBATAN
func _panel_satu() -> void:
	if panel1:
		return
	panel1 = true
	_bunyi(BUNYI_PANEL, -6.0)
	if _nara:
		_nara.kilat_gelang(2.5)
	(p1.get_node("Inti") as Sprite2D).modulate = Color(1.6, 2.0, 1.6)
	create_tween().tween_property(p1.get_node("Cahaya"), "energy", 0.9, 0.5)
	_sinematik_mulai()
	# Alya tetap di area aman dan mengoperasikan panel manual
	var manual: Node2D = a5.get_node("PanelManual")
	await _kumpulkan_alya(200.0)
	if _alya:
		await _alya.pergi_ke(manual.global_position.x - 20.0, 2.5)
		_alya.hadap_paksa = 1.0
		_alya.jaga_di(_alya.global_position)
		_condong(_alya.get_node("Sprite"), 0.1, 0.3, 0.6)
	await _tunggu(0.5)
	_bunyi(BUNYI_MANUAL, -6.0)
	create_tween().tween_property(manual.get_node("Lampu"), "energy", 0.8, 0.3)
	await _tunggu(0.6)
	await _ucap([
		"ALYA|Panel pertama aktif. Tapi jembatannya belum turun. Ada sirkuit yang terputus di sisi seberang.",
		"AKSA|Aku akan ke sana.",
		"ALYA|Tunggu. Jangan injak akar yang warnanya putih. Lihat denyutnya? Itu bukan jalur energi, itu seperti... katup.",
		"NARA|Analisis Alya benar. Akar tersebut melepaskan tekanan secara berkala. Tunggu hingga cahayanya padam sebelum melintas.",
	])
	_sinematik_selesai()
	p2.atur_aktif(true)
	_atur_tujuan("Aktifkan panel di sisi seberang")                # BUKAN dari naskah (teks HUD)

func _panel_dua() -> void:
	if panel2:
		return
	panel2 = true
	_bunyi(BUNYI_PANEL, -6.0)
	if _nara:
		_nara.kilat_gelang(2.5)
	(p2.get_node("Inti") as Sprite2D).modulate = Color(1.6, 2.0, 1.6)
	create_tween().tween_property(p2.get_node("Cahaya"), "energy", 0.9, 0.5)
	_tujuan_selesai()
	_pemain.terkunci = true
	# jembatan berayun turun dari posisi tegak
	_bunyi(BUNYI_ENGSEL, -6.0)
	var tw := create_tween()
	tw.tween_property(jembatan, "rotation", 0.0, 2.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tw.finished
	_bunyi(BUNYI_JEMBATAN, -4.0)
	(jembatan.get_node("Badan/Bentuk") as CollisionShape2D).set_deferred("disabled", false)
	# titik aman di atas jembatan / seberang
	await _tunggu(0.4)
	# Alya ikut menyeberang jembatan (sebelumnya tertinggal di panel manual, di luar layar saat berbicara)
	if _alya:
		_alya.jaga_di(null)
		_alya.hadap_paksa = 0.0
		var x_alya := jembatan.global_position.x - 30.0
		await _alya.pergi_ke(x_alya, 4.5)
		if absf(_alya.global_position.x - x_alya) > 60.0:
			_alya.global_position = Vector2(x_alya, _alya.global_position.y)
			_alya.velocity = Vector2.ZERO
		_alya.lepas_arahan()
		_alya.jaga_di(_alya.global_position)
	# kepompong di dinding terbuka: dua mutan (Peludah Terbang & Penerjang)
	_bunyi(BUNYI_KEPOMPONG, -4.0)
	for k in a5.get_node("Kepompong").get_children():
		var tw2 := create_tween().set_parallel()
		tw2.tween_property(k, "scale", (k as Node2D).scale * 1.4, 0.3)
		tw2.tween_property(k, "modulate:a", 0.0, 0.4)
	for m in mutan:
		m.bangkit(0.6)
	await _tunggu(0.7)
	mutan_muncul = true
	await _ucap([
		"ALYA|Dua lagi! Sepertinya mereka tidak senang kita menyentuh panelnya!",
		"AKSA|Mereka juga tidak terlihat ramah sebelum kita datang.",
		"NARA|Jangan biarkan keduanya mengepungmu. Gunakan ruang di antara akar untuk memisahkan gerakan mereka.",
	])
	_pemain.terkunci = false
	if _alya:
		_alya.jaga_di(a5.get_node("TitikAlyaAman").global_position)
	if _akar.saber:
		_akar.saber.nyalakan(0.4)
	arena.siapkan(_pemain, mutan[0], mutan[1])
	arena.mulai()
	_petunjuk("[Klik Kiri/K] tepat di zona kuning: pantulkan spora    [Shift] Menghindar", false, 7.0)   # BUKAN dari naskah
	_atur_tujuan("Hadapi kedua organisme (0/2)")                   # BUKAN dari naskah (teks HUD)

# ------------------------------------------------------------------ 3. DUA MUTAN
## Satu mutan tumbang (HP habis -> debu energi). Nama fungsi dipertahankan dari versi jerat akar.
func _satu_dijerat() -> void:
	dijerat += 1
	_atur_tujuan("Hadapi kedua organisme (%d/2)" % dijerat)
	if dijerat < 2:
		return
	_tujuan_selesai()
	_tutup_petunjuk()
	if _akar.saber:
		_akar.saber.redupkan(0.0, 1.5)
	await _tunggu(0.8)
	if _alya:
		_alya.jaga_di(null)
		_alya.lepas_arahan()
	_atur_tujuan("Periksa panel utama")                            # BUKAN dari naskah (teks HUD)

# ------------------------------------------------------------------ 4. PANEL UTAMA
func _panel_utama(b: Node) -> void:
	if b != _pemain or panel_utama or dijerat < 2:
		return
	panel_utama = true
	_zoom_area(false, 1.0)
	_sinematik_mulai()
	var panel: Node2D = a5.get_node("PanelUtama")
	create_tween().tween_property(panel.get_node("Cahaya"), "energy", 0.9, 0.5)
	panel.get_node("Layar").modulate = Color(1.4, 1.6, 1.5)
	await _kumpulkan_alya(120.0)
	if _alya:
		await _alya.pergi_ke(panel.global_position.x - 18.0, 2.0)
		_alya.hadap_paksa = 1.0
	await _tunggu(0.4)
	await _ucap([
		"ALYA|Lihat ini. Aliran energinya tidak hanya menuju akar. Ada satu jalur yang mengarah ke bawah, ke pusat hutan.",
		"NARA|Itu adalah Sanctum Akar. Di sana terdapat organisme penjaga yang mengatur akses menuju inti memori.",
		"AKSA|Sang Penjaga Rimba.",
		"NARA|Nama itu muncul pada catatan yang tersimpan. Aku tidak dapat memastikan apakah ia masih berfungsi sebagaimana mestinya.",
		"ALYA|Kalau dia menjaga inti memori, mungkin dia bisa memberi kita jawaban.",
		"NARA|Atau menganggap kita sebagai gangguan.",
		"AKSA|Kita tidak akan tahu sebelum sampai di sana.",
	])
	_pemain.terkunci = true
	# [Alya menatap Aksa, lalu mengangguk. Ia tampak lebih tenang.] (*) anggukan = sprite merendah sebentar
	if _alya:
		_alya.hadap_paksa = -1.0 if _kaki().x < _alya.global_position.x else 1.0
		await _tunggu(0.5)
		var s := _alya.get_node("Sprite") as Node2D
		var tw := create_tween()
		tw.tween_property(s, "position:y", 2.0, 0.15)
		tw.tween_property(s, "position:y", 0.0, 0.2)
		await _tunggu(0.6)
		_alya.hadap_paksa = 0.0
		_alya.lepas_arahan()
	_sinematik_selesai()
	_atur_tujuan(tujuan_sanctum)
	# lubang akar menuju Sanctum terbuka
	_bunyi(BUNYI_AKAR, -6.0)
	(penutup_lubang.get_node("Badan/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
	for a in penutup_lubang.get_children():
		if a.has_method("tumbuh_ke"):
			a.tumbuh_ke(0.0, 1.2)
	selesai = true

# ------------------------------------------------------------------ 5. KE SANCTUM
func _ke_sanctum(b: Node) -> void:
	if b != _pemain or not selesai or _pindah:
		return
	_pindah = true
	if _akar.peta_bersambung:
		# peta bersambung: Aksa jatuh lewat lubang akar ke WilayahSanctum di bawahnya
		if _alya:
			_alya.jaga_di(null)                  # Alya menyusul ke Sanctum (muncul di belakang Aksa)
			_alya.lepas_arahan()
		_akar.volume_hutan = -24.0
		_akar.suasana_ke(1.0, 2.0)
		var a6 = _akar.find_child("Adegan6", true, false)
		if a6 and a6.has_method("tiba"):
			a6.tiba()
		return
	_pemain.terkunci = true
	await _pindah_scene(scene_berikut, 0.9)
