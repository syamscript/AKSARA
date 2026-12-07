# PROLOG - ADEGAN 5: RUANG ARTEFAK  (gameplay, Sayap Artefak, Saranjana 3187)
# Naskah: Prolog Adegan 5 - puzzle aliran energi dengan Resonansi, petunjuk [R]; Nara bergabung. Urutan:
#   1. Rak pecah, benda kuno berserakan, setengah lampu menyala. Kotak kaca berisi NARA yang tertidur (bola Nara redup melayang;
#      keputusan tim: menggantikan kristal & kain); panel padam
#      karena dua simpul mati. [E]: AKSA -> Resonansi: arus berpindah, simpul 1 lalu 2 menyala.
#   2. Ruangan bergetar, kristal berdenyut seirama detak jantung, kaca retak. AKSA. Cahaya memadat menjadi NARA
#      (bola cahaya Nara yang dipakai di semua bab). NARA / AKSA (persis naskah).
#   3. Nara keluar dari kotak kaca: "Nara bergabung." (naskah: "Kristal Inti diperoleh.", diganti keputusan tim) Pintu Dek Tambat-9 terkunci (tiga simpul mati). Prompt [R] Petunjuk.
#      NARA / AKSA / NARA (persis naskah).
#   4. Puzzle tiga simpul: ambil arus dari SEL CADANGAN (kiri) dengan [E], bawa ke simpul (lantai, konduit bawah, konduit atas)
#      lalu [E] - satu per satu, sebelum arus memudar. [R] menyorot jalur energi yang masih hidup. Tanpa HP.
#   5. Tiga simpul menyala: pintu terbuka, cahaya pucat dari luar masuk.
extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"

const NARA := preload("res://Umum/Nara/nara.tscn")
const BUNYI_NADA := [preload("res://SFX/Resonansi/resonance_note_1.wav"), preload("res://SFX/Resonansi/resonance_note_3.wav"),
	preload("res://SFX/Resonansi/resonance_note_5.wav")]
const BUNYI_RESONANSI := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_AMBIL := preload("res://SFX/Interaction/resonance_charge_01.wav")
const BUNYI_GAGAL := preload("res://SFX/Interaction/resonance_fail.wav")
const BUNYI_SOROT := preload("res://SFX/Interaction/scanner_ping.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_KACA := preload("res://SFX/Environment/glass_crunch_01.wav")
const BUNYI_KRISTAL := preload("res://SFX/Resonansi/archive_fragment.wav")
const BUNYI_PINTU := preload("res://SFX/Interaction/door_open_02.wav")

@export var lama_arus := 15.0                                     # detik sebelum arus yang dibawa memudar
@export var tujuan_kotak := "Periksa kotak kaca di tengah ruangan"   # BUKAN dari naskah (teks HUD)
@export var tujuan_simpul := "Alirkan arus ke tiga simpul (%d/3)"     # BUKAN dari naskah (teks HUD)
@export var tujuan_dek := "Menuju Dek Tambat-9"                       # BUKAN dari naskah (teks HUD)

@onready var ruang: Node2D = get_node("../Artefak")

var _tidur_berdenyut := true      # Nara tertidur di kotak kaca (sebelum dibangunkan)
var _t_tidur := 0.0
var nara: Node2D
var mulai := false
var puzzle := false
var selesai := false
var membawa := false
var sisa_arus := 0.0
var menyala := {}                     # nama simpul -> true
var _efek: Node2D
var _bar: CanvasLayer
var _isi_bar: ColorRect
var _sorot := 0.0

func _ready() -> void:
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_dasar()
	ruang.get_node("PemicuMasuk").body_entered.connect(_masuk)
	ruang.get_node("ObjekKotak").dipakai.connect(_kotak)
	ruang.get_node("ObjekKotak").atur_aktif(false)
	ruang.get_node("ObjekSel").dipakai.connect(_ambil_arus)
	ruang.get_node("ObjekSel").atur_aktif(false)
	for n in ["SimpulA", "SimpulB", "SimpulC"]:
		var o = ruang.get_node("Objek" + n)
		o.dipakai.connect(_isi_simpul.bind(n))
		o.atur_aktif(false)

func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	mulai = true
	ruang.get_node("ObjekKotak").atur_aktif(true)
	_atur_tujuan(tujuan_kotak)
	_petunjuk(PengaturanInput.prompt("interaksi", "Interaksi"), false, 3.0)                        # naskah: Prompt [E] Interaksi

# ------------------------------------------------------------------ 1-3. kotak kaca, kristal, Nara
func _kotak() -> void:
	_pemain.terkunci = true
	_tutup_petunjuk()
	await _jalan_ke(4488.0, 100.0)
	_hadapkan(true)
	await Percakapan.putar(self, ["AKSA|Dua simpul padam. Tapi jalurnya masih tersambung... kalau arusnya kupindahkan dari sel cadangan—"])
	# Aksa menempelkan tangan; aksara emas menjalar; energi bergeser mengikuti gerak tangannya
	_bunyi(BUNYI_RESONANSI, -4.0)
	var efek := _resonansi_lengan(0.0)
	await _tunggu(0.8)
	for i in 2:
		var s := ruang.get_node("SimpulKotak%d" % (i + 1)) as Sprite2D
		s.texture = preload("res://Bab1_GerbangKhatulistiwa/Adegan5_PintuRimba/Gambar/simpul_nyala.png")
		_bunyi(BUNYI_NADA[i], -6.0)
		await _tunggu(0.6)
	# ruangan bergetar halus; kristal berdenyut seirama detak jantung Aksa; kaca retak
	_guncang(2.0)
	var kristal := ruang.get_node("KotakKaca/Kristal") as Sprite2D     # Nara yang tertidur (keputusan tim)
	var cahaya := ruang.get_node("KotakKaca/Cahaya") as PointLight2D
	_tidur_berdenyut = false
	create_tween().tween_property(kristal, "modulate", Color(1, 1, 1, 1), 1.4)   # Nara mulai terjaga
	var tw := create_tween().set_loops(4)
	tw.tween_property(cahaya, "energy", 1.6, 0.18)
	tw.parallel().tween_property(kristal, "scale", Vector2(1.2, 1.2), 0.18)
	tw.tween_property(cahaya, "energy", 0.6, 0.32)
	tw.parallel().tween_property(kristal, "scale", Vector2(1.0, 1.0), 0.32)
	await _tunggu(1.4)
	_bunyi(BUNYI_KACA, -4.0)
	(ruang.get_node("KotakKaca/Retak") as CanvasItem).visible = true
	await Percakapan.putar(self, ["AKSA|Kau... mengenaliku?"])        # (menahan napas)
	create_tween().tween_property(efek, "modulate:a", 0.0, 0.8)
	# cahaya memadat menjadi NARA
	_bunyi(BUNYI_KRISTAL, -4.0)
	nara = NARA.instantiate()
	_akar.add_child(nara)
	nara.global_position = kristal.global_position                 # bola yang tertidur itulah Nara: kini terbangun & terangkat
	kristal.visible = false
	nara.pindah_ke(ruang.get_node("TitikNara").global_position + Vector2(0, -40))
	nara.menyala_penuh(3.0)
	_kilat_layar(Color(0.5, 1.0, 0.95, 0.5))
	await _tunggu(1.0)
	await Percakapan.putar(self, [
		"NARA|...Sinyal terdeteksi. Frekuensi... dikenali. Sistem aktif. Aku... Nara.",    # (suara terputus-putus)
		"AKSA|Nara? Kau kecerdasan buatan?",
		"NARA|Benar, aku diatur untuk menjadi pendampingmu namun saat ini masih ada ingatan yang harus dikunci.",
		"AKSA|Dikunci?",
		"NARA|Dengarkan. Saranjana berdiri di atas tiang-tiang tambat yang tersambung ke jaringan purba. Aku bisa membaca jalurnya. Lift kargo di Dek Tambat-9 adalah satu-satunya jalan ke permukaan.",
		"AKSA|Aku memang menuju ke sana.",
		"NARA|Kalau begitu, bawa aku. Aku bisa memandumu.",
		"AKSA|Kenapa kau mau ikut? Kau baru saja bangun.",
		"NARA|Karena kaulah yang membangunkanku. Dan karena kurasa aku tidak ditinggalkan di sini tanpa alasan.",
	])
	efek.queue_free()
	# Nara keluar dari kotak kaca dan ikut Aksa
	cahaya.energy = 0.0
	_bunyi(BUNYI_KRISTAL, -6.0)
	PetunjukLayar.spanduk(self, "Nara bergabung.", 2.0)       # naskah: "Kristal Inti diperoleh." (diganti keputusan tim, lihat SPEK)
	nara.pindah_ke(null)
	await _tunggu(1.6)
	# pintu ke Dek Tambat-9 terkunci: tiga simpul energinya mati. Prompt [R] Petunjuk
	_petunjuk(PengaturanInput.prompt("baca", "Petunjuk"), false)
	await Percakapan.putar(self, [
		"NARA|Tekan %s. Kusorot jalur energi yang masih hidup." % PengaturanInput.teks("baca"),
		"AKSA|Seperti pemindai?",
		"NARA|Anggap saja begitu. Sel cadangan di kiri, konduit di atas. Pindahkan arusnya satu per satu.",
	])
	_mulai_puzzle()

# ------------------------------------------------------------------ 4. puzzle tiga simpul
func _mulai_puzzle() -> void:
	puzzle = true
	_pemain.terkunci = false
	ruang.get_node("ObjekSel").atur_aktif(true)
	for n in ["SimpulA", "SimpulB", "SimpulC"]:
		ruang.get_node("Objek" + n).atur_aktif(true)
	_atur_tujuan(tujuan_simpul % 0)
	_buat_bar()

func _unhandled_input(e: InputEvent) -> void:
	if puzzle and not selesai and e.is_action_pressed("baca") and not _pemain.terkunci:
		_sorot_jalur()

func _sorot_jalur() -> void:
	_tutup_petunjuk()
	_bunyi(BUNYI_SOROT, -8.0)
	var jalur := ruang.get_node("Jalur") as Node2D
	jalur.visible = true
	for n in [["KeA", "SimpulA"], ["KeB", "SimpulB"], ["KeC", "SimpulC"]]:
		(jalur.get_node(n[0]) as CanvasItem).visible = not menyala.has(n[1])
	_sorot = 4.0

func _process(delta: float) -> void:
	_t_tidur += delta
	if _tidur_berdenyut:
		var k := ruang.get_node("KotakKaca/Kristal") as Sprite2D
		k.position.y = -14.0 + sin(_t_tidur * 1.2) * 2.0
		k.modulate.a = 0.75 + 0.15 * sin(_t_tidur * 0.9)
	if _sorot > 0.0:
		_sorot -= delta
		var jalur := ruang.get_node("Jalur") as CanvasItem
		jalur.modulate.a = clampf(_sorot, 0.0, 1.0) * (0.75 + 0.25 * sin(_sorot * 8.0))
		if _sorot <= 0.0:
			jalur.visible = false
	if membawa:
		sisa_arus -= delta
		if _isi_bar:
			_isi_bar.size.x = 120.0 * clampf(sisa_arus / lama_arus, 0.0, 1.0)
			_isi_bar.color = Color(1.0, 0.45, 0.3) if sisa_arus < 3.0 else Color(1.0, 0.8, 0.3)
		if sisa_arus <= 0.0:
			_arus_padam()

func _ambil_arus() -> void:
	if not puzzle or selesai or membawa:
		return
	membawa = true
	sisa_arus = lama_arus
	_bunyi(BUNYI_AMBIL, -4.0)
	_efek = _resonansi_lengan(0.0)
	_bar.visible = true

func _isi_simpul(nama: String) -> void:
	if not puzzle or selesai or menyala.has(nama):
		return
	if not membawa:
		if nara:
			nara.bicara("Simpul ini butuh arus. Ambil dulu dari sel cadangan, Aksa.", 2.6)   # BUKAN dari naskah
		return
	membawa = false
	_bar.visible = false
	if is_instance_valid(_efek):
		_efek.queue_free()
	menyala[nama] = true
	var s := ruang.get_node(nama)
	(s.get_node("Mati") as CanvasItem).visible = false
	(s.get_node("Nyala") as CanvasItem).visible = true
	create_tween().tween_property(s.get_node("Cahaya"), "energy", 0.9, 0.4)
	var cabang := nama.replace("Simpul", "Ke")
	var pipa := ruang.get_node_or_null("KonduitDinding/" + cabang) as CanvasItem
	if pipa:
		create_tween().tween_property(pipa, "modulate", Color(0.95, 1.35, 1.3, 1.0), 0.4)
	ruang.get_node("Objek" + nama).atur_aktif(false)
	_bunyi(BUNYI_NADA[menyala.size() - 1], -4.0)
	_atur_tujuan(tujuan_simpul % menyala.size())
	if menyala.size() >= 3:
		_selesai()

func _arus_padam() -> void:
	membawa = false
	_bar.visible = false
	if is_instance_valid(_efek):
		create_tween().tween_property(_efek, "modulate:a", 0.0, 0.4).finished.connect(_efek.queue_free)
	_bunyi(BUNYI_GAGAL, -6.0)
	if nara:
		nara.bicara("Arusnya memudar. Ambil lagi dari sel cadangan.", 2.4)   # BUKAN dari naskah

func _buat_bar() -> void:
	_bar = CanvasLayer.new()
	_bar.layer = 44
	add_child(_bar)
	var latar := ColorRect.new()
	latar.color = Color(0.05, 0.06, 0.08, 0.85)
	latar.position = Vector2(228, 290)
	latar.size = Vector2(124, 8)
	_bar.add_child(latar)
	_isi_bar = ColorRect.new()
	_isi_bar.position = Vector2(230, 292)
	_isi_bar.size = Vector2(120, 4)
	_bar.add_child(_isi_bar)
	var l := Label.new()
	l.text = "ARUS"                                           # BUKAN dari naskah
	l.position = Vector2(196, 285)
	l.add_theme_font_size_override("font_size", 7)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	_bar.add_child(l)
	_bar.visible = false

# ------------------------------------------------------------------ 5. pintu terbuka, cahaya pucat dari luar
func _selesai() -> void:
	selesai = true
	puzzle = false
	_tutup_petunjuk()                                          # prompt [R] Petunjuk tidak terbawa ke Dek Tambat-9
	ruang.get_node("ObjekSel").atur_aktif(false)
	_bunyi(BUNYI_SELESAI, -4.0)
	await _tunggu(0.8)
	var pintu := ruang.get_node("PintuDek")
	var daun := pintu.get_node("Daun") as Sprite2D
	_bunyi(BUNYI_PINTU, -4.0)
	var tw := create_tween()
	tw.tween_property(daun, "position:y", daun.position.y - 92.0, 0.7).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(daun, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tw.parallel().tween_property(pintu.get_node("CahayaLuar"), "energy", 1.4, 1.2)
	(pintu.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
	_atur_tujuan(tujuan_dek)
