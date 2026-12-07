# BAB 2 - ADEGAN 3: MAKHLUK YANG BELAJAR  (gameplay, Lembah Spora) - pertemuan pertama Mutan Adaptif
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 3. Keputusan tim 7 Des 2026: Mutan Adaptif (serigala kristal) + jerat akar
# diganti MUTAN PELUDAH TERBANG (adaptif) dengan PERFECT REFLECT (Umum_Bab2/arena_reflect.gd); pengenalan sebelum Adegan 5.
# (Dokumen/skema_a3.png untuk tata letak). Alur:
#   1. Melewati akar patah -> suara hutan menghilang. ALYA / NARA.
#   2. Mutan keluar dari balik akar, mengamati Aksa. AKSA / NARA / ALYA. Akar menutup arena.
#   3. Mutan meludahkan bola spora; prompt Gelombang Resonansi & [Shift] Menghindar. Perfect reflect (zona kuning bar ritme)
#      menahan bola di telapak, lalu dilepas ke mutan ([W]/[↑]/[K]).
#   4. Pantulan pertama mengenai (3 -> 2 HP), lalu lapisan kristal tumbuh di DEPAN tubuhnya; pantulan berikutnya tertahan.
#      AKSA / NARA / ALYA (giliran serangan berhenti selama dialog).
#   5. Tiap bola tertahan di telapak, mutan berbalik & pindah posisi: punggung menyala = celah. Lepas saat itu (2x) ->
#      HP habis -> jatuh, cahaya meredup, menjadi debu energi yang terserap akar.
#   6. AKSA / NARA / ALYA / AKSA / ALYA / AKSA / NARA; Alya tertawa pendek (*).
#   7. [Q] pindai sisa kristal -> pola energi identik dengan akar. NARA / AKSA / NARA.
#   8. Kolam bercahaya di depan. Tujuan "Selidiki Kolam Memori". Jalan terus ke WilayahKolam (peta bersambung).
extends "res://Bab2_RimbaNiskala/Umum_Bab2/bantu_adegan.gd"

const BUNYI_AKAR := preload("res://SFX/Environment/wood_creak_02.wav")
const BUNYI_PATAH := preload("res://SFX/Environment/wood_creak_01.wav")
const BUNYI_PINDAI := preload("res://SFX/Interaction/scanner_sweep.wav")
const ArenaReflect := preload("res://Bab2_RimbaNiskala/Umum_Bab2/arena_reflect.gd")

@export var tujuan_kolam := "Selidiki Kolam Memori"                 # dari naskah
@export_file("*.tscn") var scene_berikut := ""     # dulu bab2_kolam.tscn; kini satu peta (bab2_rimba.tscn)

var mulai := false
var bertarung := false
var dialog_adaptasi := false
var dijerat := false
var selesai := false
var _mengamati := false
var _petunjuk_goyah := 0
var _pindah := false
var arena: Node2D

@onready var mutan = get_node("../Lembah/Mutan")                  # mutan_peludah.gd (adaptif)
@onready var kristal_sisa = get_node("../Lembah/KristalSisa")
@onready var dinding := [get_node("../Lembah/DindingKiri"), get_node("../Lembah/DindingKanan")]

func _ready() -> void:
	get_node("../Lembah/PemicuSunyi").body_entered.connect(_masuk)
	var pk := get_node_or_null("../Lembah/PemicuKolam")          # peta bersambung: tidak ada (kolam langsung di sebelah)
	if pk:
		pk.body_entered.connect(_ke_kolam)
	mutan.tertahan.connect(_saat_tertahan)
	mutan.lenyap_selesai.connect(_saat_dijerat.bind(mutan))
	arena = ArenaReflect.new()
	arena.name = "ArenaReflect"
	add_child(arena)
	arena.perfect.connect(_saat_perfect)
	kristal_sisa.dipakai.connect(_pindai_kristal)
	kristal_sisa.atur_aktif(false)
	kristal_sisa.visible = false
	for d in dinding:
		_atur_dinding(d, false)
	_siapkan_tokoh.call_deferred()

func _process(delta: float) -> void:
	super._process(delta)
	# kepala mutan bergerak mengikuti gerakan Aksa (mengamati)
	if _mengamati and _pemain:
		mutan.hadap = signf(_kaki().x - mutan.global_position.x)

# ------------------------------------------------------------------ 1-2. SUNYI & MUTAN MUNCUL
func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	var a2 = get_node_or_null("../Adegan2")
	if a2 and not a2.selesai:
		return
	mulai = true
	# suara hutan mendadak menghilang
	_bunyi(BUNYI_PATAH, -8.0)
	_akar.lonceng_aktif = false
	_akar.suasana_ke(0.0, 0.5)
	_akar.lagu_ke(-34.0, 1.0)
	await _ucap(["ALYA|Kenapa tiba-tiba sunyi?", "NARA|Ada pergerakan di balik kabut. Satu organisme mendekat."])
	_sinematik_mulai()
	_kamera_mulai(Rect2(3830, -260, 1150, 1060))
	await _gerak_kamera(Vector2(4160, 640), 1.0, 1.4)
	mutan.bangkit(1.4)
	var tw := create_tween()
	tw.tween_property(mutan, "global_position:x", 4370.0, 1.4).set_trans(Tween.TRANS_SINE)
	_mengamati = true
	await _tunggu(1.8)
	await _ucap([
		"AKSA|Itu mutan?",
		"NARA|Struktur biologisnya telah berubah karena paparan energi. Jangan mendekat tanpa mengamati gerakannya.",
		"ALYA|Ia sedang menatapmu. Aku tidak suka kalau sesuatu menatap kita seperti sedang menghitung.",
	])
	_pemain.terkunci = true
	# Aksa & Alya masuk ke lantai lembah dulu: pemicu sunyi ada di anak tangga (x 3800), di luar dinding akar kiri (x 3858)
	var titik_alya: Vector2 = get_node("../Lembah/TitikAlya").global_position
	if _alya:
		_alya.jaga_di(null)
		_alya.pergi_ke(titik_alya.x + 20.0, 1.4)
	if _kaki().x < 3960.0:
		await _jalan_aksa(3990.0, 1.0)
	if _alya:
		_alya.lepas_arahan()
		if _alya.global_position.x < titik_alya.x - 10.0:
			_alya.global_position = titik_alya
			_alya.velocity = Vector2.ZERO
	# akar menutup arena kiri & kanan; Alya berjaga di tepi kiri
	_bunyi(BUNYI_AKAR, -6.0)
	for d in dinding:
		_atur_dinding(d, true)
	if _alya:
		_alya.jaga_di(get_node("../Lembah/TitikAlya").global_position)
	if _akar.saber:
		_akar.saber.nyalakan(0.4)
	await _tunggu(0.6)
	_zoom_area(true, 0.0)                    # arena: kamera mundur (kamera sinematik ikut menyesuaikan saat kembali)
	await _kamera_selesai(0.8)
	_sinematik_selesai()
	_mengamati = false
	_akar.lagu_ke(-12.0, 1.5)
	# mutan menyerang: giliran ludah dimulai (Aksa tanpa HP; mutan 3 HP)
	bertarung = true
	mutan.kejar(true)
	mutan.terjang_ke(_kaki().x - 60.0)
	_petunjuk("%s    %s Menghindar" % [PengaturanInput.prompt("resonansi", "Gelombang Resonansi"), PengaturanInput.teks("dash")], false, 7.0)   # naskah: "Sword Saber" (diganti keputusan tim, lihat SPEK)
	_atur_tujuan("Hadapi organisme yang beradaptasi")          # BUKAN dari naskah (teks HUD)

# ------------------------------------------------------------------ 4. ADAPTASI
func _saat_tertahan(_sisi := 0) -> void:
	if dialog_adaptasi or not bertarung:
		return
	dialog_adaptasi = true
	arena.ditahan = true
	await _tunggu(0.6)
	await _ucap([
		"AKSA|Gelombangku tidak lagi menembus lapisannya!",          # naskah: "Pedangku ..." (diganti keputusan tim, lihat SPEK)
		"NARA|Organisme itu sedang beradaptasi terhadap pola seranganmu. Jangan ulangi gerakan yang sama. Amati bagian tubuh yang belum terlindungi.",
		"ALYA|Bagian punggungnya menyala setiap kali ia mengubah posisi! Mungkin itu titik yang belum sempat dilindungi!",
	])
	mutan.punggung_aktif = true
	arena.ditahan = false
	_petunjuk("Bola tertahan di telapak: lepas [W]/[↑]/[K] saat punggungnya menyala", false, 7.0)   # BUKAN dari naskah

## Petunjuk pertama kali bola tertahan di telapak (BUKAN dari naskah).
func _saat_perfect() -> void:
	_petunjuk_goyah += 1
	if _petunjuk_goyah == 1 and _nara:
		_nara.bicara("Bola sporanya tertahan. Arahkan kembali kepadanya!", 2.6)   # BUKAN dari naskah

# ------------------------------------------------------------------ 5-6. MUTAN TUMBANG (nama lama "dijerat" dipertahankan)
func _saat_dijerat(_m) -> void:
	if dijerat:
		return
	dijerat = true
	bertarung = false
	arena.berhenti()
	_tutup_petunjuk()
	_tujuan_selesai()
	for d in dinding:
		_atur_dinding(d, false)
	_bunyi(BUNYI_AKAR, -8.0)
	_akar.suasana_ke(1.0, 2.0)
	_akar.lonceng_aktif = true
	_akar.lagu_ke(_akar.volume_lagu, 2.0)
	if _akar.saber:
		_akar.saber.redupkan(0.0, 1.5)
	_zoom_area(false, 1.2)
	await _tunggu(0.8)
	await _kumpulkan_alya()
	await _ucap([
		"AKSA|Ia belajar dari seranganku. Benar-benar tidak keren.",
		"NARA|Respons adaptifnya jauh lebih cepat dari organisme karantina yang kita temui sebelumnya. Ia tidak hanya bereaksi terhadap ancaman. Ia mengenali pola. Berhati-hatilah Aksa.",
		"ALYA|Jadi, jangan bertarung dengan cara yang sama dua kali.",
		"AKSA|Setidaknya bukan kalau lawannya bisa mengingat.",
		"ALYA|Kau baru saja kalah berdebat dengan seekor kadal. Jangan sampai kalah lagi.",
		"AKSA|Aku tidak kalah. Aku sedang mengumpulkan data.",
		"NARA|Pernyataan itu tidak mengubah hasil pertarungan… tahu.",
	])
	# [Alya tertawa pendek. Suasana sedikit mencair.] (*) dua lonjakan kecil
	if _alya:
		var s := _alya.get_node("Sprite") as Node2D
		var tw := create_tween()
		for i in 2:
			tw.tween_property(s, "position:y", -3.0, 0.1)
			tw.tween_property(s, "position:y", 0.0, 0.12)
	if _alya:
		_alya.jaga_di(null)
		_alya.lepas_arahan()
	# sisa kristal bisa dipindai
	kristal_sisa.visible = true
	kristal_sisa.modulate.a = 0.0
	create_tween().tween_property(kristal_sisa, "modulate:a", 1.0, 0.8)
	kristal_sisa.atur_aktif(true)
	_petunjuk("[Q] Pindai", true, 6.0)                         # BUKAN dari naskah (prompt tombol)

# ------------------------------------------------------------------ 7. PINDAI SISA KRISTAL
func _pindai_kristal() -> void:
	_tutup_petunjuk()
	_pemain.terkunci = true
	_bunyi(BUNYI_PINDAI, -8.0)
	var pola := kristal_sisa.get_node("Pola") as Node2D
	pola.visible = true
	pola.modulate.a = 0.0
	create_tween().tween_property(pola, "modulate:a", 1.0, 0.6)
	await _tunggu(1.0)
	await _ucap([
		"NARA|Ada kesamaan frekuensi antara organisme ini dan jaringan Rimba Niskala. Kemungkinan mereka tumbuh sebagai bagian dari satu sistem.",
		"AKSA|Kalau sistemnya rusak, makhluk-makhluk ini ikut berubah.",
		"NARA|Itu salah satu kemungkinan.",
	])
	_pemain.terkunci = true
	create_tween().tween_property(pola, "modulate:a", 0.0, 0.6)
	# [Jauh di depan, sebuah kolam bercahaya memantulkan bayangan bangunan yang tidak ada di lokasi tersebut.]
	_sinematik_mulai()
	var kolam := get_node_or_null("../WilayahKolam/Kolam") as Node2D
	if kolam:
		# peta bersambung: kamera menyorot Kolam Memori yang sebenarnya, tepat setelah lembah
		_kamera_mulai(Rect2(3830, -260, kolam.global_position.x + 1100.0 - 3830.0, 1060))
		await _gerak_kamera(Vector2(kolam.global_position.x + 560.0, 600), 1.0, 2.6)
	else:
		_kamera_mulai(Rect2(3830, -260, 1500, 1060))
		await _gerak_kamera(Vector2(5150, 640), 1.2, 2.2)
	await _tunggu(1.6)
	await _kamera_selesai(1.2)
	_sinematik_selesai()
	_atur_tujuan(tujuan_kolam)
	selesai = true

# ------------------------------------------------------------------ 8. KE KOLAM MEMORI
func _ke_kolam(b: Node) -> void:
	if b != _pemain or not selesai or _pindah:
		return
	_pindah = true
	_pemain.terkunci = true
	await _pindah_scene(scene_berikut, 0.9)

# ------------------------------------------------------------------ pembantu
## Dinding akar arena: akar tumbuh/mundur + penghalang (StaticBody2D "Badan").
func _atur_dinding(d: Node2D, tutup: bool) -> void:
	var b := d.get_node("Badan/Bentuk") as CollisionShape2D
	b.set_deferred("disabled", not tutup)
	for a in d.get_children():
		if a.has_method("tumbuh_ke"):
			if mulai:
				a.tumbuh_ke(1.0 if tutup else 0.0, 0.9)
			else:
				a.atur_tumbuh(0.0)
