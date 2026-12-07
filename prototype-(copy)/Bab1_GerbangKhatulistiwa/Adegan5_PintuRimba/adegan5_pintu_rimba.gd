# BAB 1 - ADEGAN 5: PINTU RIMBA  (gameplay lalu sinematik, Akses Lift Niskala) - mekanik: Puzzle Resonansi
# Naskah: storyline Bab 1 Adegan 5. Pilihan puzzle: Opsi 2 "Jalur Akar" (denah_adegan5.png).
#   1. Ujung fasilitas: gerbang besar berlumut & akar bercahaya hijau, panel dengan 4 simpul mati.
#      NARA / AKSA / ALYA "Biar kulihat." (berjalan ke panel, memeriksa kabel di bawahnya) "Kabel fisiknya..." / AKSA.
#   2. Prompt [E] Interaksi di panel -> energi Resonansi terisi (batas waktu). Aliran merambat di akar ke 4 simpul;
#      Aksa naik akar (lompat ganda) & menyentuh tiap simpul dengan [E] berurutan sebelum energi habis.
#      Energi habis = simpul padam, coba lagi dari panel (tanpa hukuman).
#   3. 4 simpul menyala -> akar melonggar & mundur -> gerbang terbuka -> hutan biru-hijau.
#      ALYA (terpana) / NARA / AKSA / NARA.
#   4. Adegan emosional Alya (ekspresi diganti posisi, getar, jongkok - lihat SPEK_ADEGAN5.md, tanda (*)).
#   5. AKSA (menggenggam Sword Saber) / ALYA. Berjalan masuk hutan, layar hitam, musik -> Rimba Niskala.
#      Kartu "BAB 1 SELESAI" (BUKAN dari naskah, mengikuti penutup Bab 3).
extends Node2D

const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const MUSIK_RIMBA := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/bab2_rimba_niskala.ogg")
const AMB_HUTAN := preload("res://SFX/Ambience/amb_overgrown_loop.wav")
const BUNYI_ISI := preload("res://SFX/Interaction/resonance_charge_01.wav")
const BUNYI_GAGAL := preload("res://SFX/Interaction/resonance_fail.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_GERBANG := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_AKAR := preload("res://SFX/Environment/wood_creak_01.wav")
const BUNYI_NADA := [
	preload("res://SFX/Resonansi/resonance_note_1.wav"), preload("res://SFX/Resonansi/resonance_note_2.wav"),
	preload("res://SFX/Resonansi/resonance_note_3.wav"), preload("res://SFX/Resonansi/resonance_note_4.wav"),
]

@export var lama_energi := 5.0                                           # detik
@export var tujuan_simpul := "Alirkan Resonansi ke empat simpul (%d/4)"   # BUKAN dari naskah (teks HUD)
@export_file("*.tscn") var scene_awal_bab1 := "res://Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn"
@export_file("*.tscn") var scene_menu := "res://Scene/opening.tscn"
@export_file("*.tscn") var scene_bab2 := "res://Bab2_RimbaNiskala/bab2_rimba.tscn"

@onready var rimba: Node2D = get_node("../Rimba")
@onready var panel: Node2D = get_node("../Rimba/Panel")
@onready var gerbang: Node2D = get_node("../Rimba/Gerbang")
@onready var hutan: Node2D = get_node("../Hutan")
@onready var aliran: Line2D = get_node("../Rimba/Aliran")
@onready var denyut: Node2D = get_node("../Rimba/Denyut")
@onready var simpul := [get_node("../Rimba/Simpul1"), get_node("../Rimba/Simpul2"), get_node("../Rimba/Simpul3"), get_node("../Rimba/Simpul4")]
@onready var indikator := [get_node("../Rimba/Panel/Indikator1"), get_node("../Rimba/Panel/Indikator2"),
	get_node("../Rimba/Panel/Indikator3"), get_node("../Rimba/Panel/Indikator4")]

var _akar: Node2D
var _pemain: CharacterBody2D
var _aksa: AnimatedSprite2D
var _alya
var _nara
var _sin
var mulai := false
var puzzle_aktif := false
var puzzle_selesai := false
var selesai := false
var energi := 0.0
var berikut := 0
var gagal := 0
var _jalur: Array[Vector2] = []          # panel -> simpul 1..4 (koordinat lokal Rimba)
var _t := 0.0
var _dilewati := false
var _menutup := false
var _getar := 0.0                         # getar bahu Alya (px)
var _bar: CanvasLayer
var _isi_bar: ColorRect
var _amb: AudioStreamPlayer
var _musik: AudioStreamPlayer

func _ready() -> void:
	_akar = get_parent()
	get_node("../Rimba/PemicuMasuk").body_entered.connect(_masuk)
	panel.dipakai.connect(_mulai_puzzle)
	panel.atur_aktif(false)
	for s in simpul:
		s.disentuh.connect(_simpul_disentuh)
	_jalur = [aliran.to_local(panel.global_position + Vector2(36, -60))]
	for s in simpul:
		_jalur.append(aliran.to_local(s.global_position))
	aliran.points = PackedVector2Array()
	denyut.visible = false
	hutan.modulate = Color(0.08, 0.1, 0.12)
	for l in hutan.get_node("Cahaya").get_children():
		l.set_meta("energi", l.energy)
		l.energy = 0.0
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_aksa = _pemain.get_node("Aksa") as AnimatedSprite2D if _pemain else null
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(delta: float) -> void:
	_t += delta
	if _alya and is_instance_valid(_alya):
		var spr := _alya.get_node("Sprite") as Node2D
		spr.position.x = sin(_t * 38.0) * _getar if _getar > 0.05 else 0.0
	if not puzzle_aktif:
		return
	energi -= delta
	if _isi_bar:
		var k := clampf(energi / lama_energi, 0.0, 1.0)
		_isi_bar.size.x = 140.0 * k
		var rendah := energi < lama_energi * 0.3
		_isi_bar.color = Color(1.0, 0.45, 0.35) if (rendah and fmod(_t, 0.4) < 0.2) else Color(0.45, 1.0, 0.85)
	# denyut energi merambat dari simpul terakhir ke simpul berikutnya (menunjukkan arah)
	if berikut < 4:
		var a: Vector2 = _jalur[berikut]
		var b: Vector2 = _jalur[berikut + 1]
		denyut.position = aliran.position + a.lerp(b, fmod(_t * 0.9, 1.0))
	if energi <= 0.0:
		_gagal()

# ------------------------------------------------------------------ 1. TIBA DI GERBANG
func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	var a4 = get_node_or_null("../Adegan4")
	if a4 and not a4.selesai:
		return
	mulai = true
	_pemain.terkunci = true
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	await _tunggu(0.8)
	await Percakapan.putar(self, [
		"NARA|Ini gerbang menuju Rimba Niskala, ekosistem buatan di bawah fasilitas ini.",
		"AKSA|Panelnya mati total.",
		"ALYA|Biar kulihat.",
	])
	_pemain.terkunci = true
	# (Alya memeriksa kabel-kabel di bawah panel)
	if _alya:
		await _alya.pergi_ke(panel.global_position.x - 26.0, 3.0)
		_alya.hadap_paksa = 1.0
		_jongkok_alya(0.72, 0.35)
		await _tunggu(1.2)
	await Percakapan.putar(self, ["ALYA|Kabel fisiknya terputus. Sistem manual tidak akan bekerja. Ini harus dipancing dengan lonjakan daya mentah dari dalam."])
	if _alya:
		_jongkok_alya(1.0, 0.3)
	await Percakapan.putar(self, ["AKSA|Biar aku yang coba."])
	if _alya:
		_alya.lepas_arahan()
		_alya.jaga_di(get_node("../Rimba/TitikAlya").global_position)
	_sin.bilah(false)
	_pemain.terkunci = false
	panel.atur_aktif(true)
	_atur_tujuan(tujuan_simpul % 0)
	_petunjuk(PengaturanInput.prompt("interaksi", "Interaksi"))

# ------------------------------------------------------------------ 2. PUZZLE RESONANSI
func _mulai_puzzle() -> void:
	if puzzle_aktif or puzzle_selesai:
		return
	_tutup_petunjuk()
	puzzle_aktif = true
	energi = lama_energi
	berikut = 0
	_bunyi(BUNYI_ISI, -6.0)
	if _nara:
		_nara.kilat_gelang(3.0)
	panel.get_node("Cahaya").energy = 0.8
	aliran.points = PackedVector2Array([_jalur[0], _jalur[0]])
	denyut.visible = true
	simpul[0].atur(false, true)
	_tampil_bar(true)
	_atur_tujuan(tujuan_simpul % 0)
	if gagal == 0:
		_petunjuk("Ikuti aliran di akar: sentuh simpul 1-4 dengan %s sebelum energi habis" % PengaturanInput.teks("interaksi"), false, 6.0)   # BUKAN dari naskah

func _simpul_disentuh(s) -> void:
	if not puzzle_aktif:
		return
	var i: int = simpul.find(s)
	if i != berikut:
		return
	s.atur(true, false)
	indikator[i].texture = s.tekstur_nyala
	indikator[i].modulate = Color(1.4, 1.6, 1.4)
	_bunyi(BUNYI_NADA[i], -4.0)
	berikut += 1
	var titik := PackedVector2Array()
	for k in berikut + 1:
		titik.append(_jalur[k])
	aliran.points = titik
	_atur_tujuan(tujuan_simpul % berikut)
	if berikut >= 4:
		_berhasil()
	else:
		simpul[berikut].atur(false, true)

func _gagal() -> void:
	puzzle_aktif = false
	gagal += 1
	_bunyi(BUNYI_GAGAL, -6.0)
	for i in 4:
		simpul[i].atur(false, false)
		indikator[i].texture = simpul[i].tekstur_mati
		indikator[i].modulate = Color(1, 1, 1)
	aliran.points = PackedVector2Array()
	denyut.visible = false
	panel.get_node("Cahaya").energy = 0.0
	_tampil_bar(false)
	panel.reset()
	_atur_tujuan(tujuan_simpul % 0)
	if _nara:
		if gagal >= 2:
			_nara.bicara("Naik lewat akar-akar itu. Lompat dua kali, lalu sentuh simpulnya berurutan.", 3.4)   # BUKAN dari naskah
		else:
			_nara.bicara("Resonansinya terputus. Kembali ke panel dan coba lagi, Aksa.", 3.0)               # BUKAN dari naskah

func _berhasil() -> void:
	puzzle_aktif = false
	puzzle_selesai = true
	denyut.visible = false
	_tampil_bar(false)
	_tutup_petunjuk()
	panel.atur_aktif(false)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	_bunyi(BUNYI_SELESAI, -4.0)
	# keempat simpul menyala terang
	for s in simpul:
		s.cahaya.texture_scale *= 1.6
	aliran.width *= 1.6
	await _tunggu(0.6)
	_pemain.terkunci = true
	_pemain.velocity.x = 0.0
	_sin.bilah(true)
	await _tunggu(0.4)
	# rombongan berkumpul di depan gerbang (layar hitam sebentar) supaya gerbang terlihat utuh saat terbuka
	await _sin.pudar(false, 0.4)
	await _tunggu_mendarat()
	_taruh_aksa(get_node("../Rimba/TitikLihatAksa").global_position.x)
	_aksa.flip_h = false
	_aksa.play("idle")
	if _alya:
		var t_alya: Vector2 = get_node("../Rimba/TitikLihatAlya").global_position
		_alya.jaga_di(t_alya)
		_alya.global_position = t_alya
		_alya.velocity = Vector2.ZERO
		_alya.hadap_paksa = 1.0
	if _nara:
		_nara.pindah_ke(null)
	await _tunggu(0.25)
	await _sin.pudar(true, 0.5)
	await _tunggu(0.4)
	# 3. akar melonggar & mundur, gerbang terbuka perlahan, hutan bercahaya
	_bunyi(BUNYI_AKAR, -4.0)
	_akar.lagu_ke(-30.0, 3.0)
	gerbang.buka()
	await _tunggu(gerbang.lama_akar - 0.2)
	_bunyi(BUNYI_GERBANG, -6.0)
	_nyalakan_hutan(3.5)
	if not gerbang.get("_terbuka_selesai"):
		await gerbang.terbuka
	await _tunggu(0.8)
	await _adegan_hutan()

func _nyalakan_hutan(lama: float) -> void:
	create_tween().tween_property(hutan, "modulate", Color(1, 1, 1), lama)
	for l in hutan.get_node("Cahaya").get_children():
		create_tween().tween_property(l, "energy", float(l.get_meta("energi", 0.8)), lama)
	var kunang := hutan.get_node_or_null("Kunang") as GPUParticles2D
	if kunang:
		kunang.emitting = true
	_amb = AudioStreamPlayer.new()
	_amb.stream = AMB_HUTAN
	_amb.volume_db = -40.0
	_amb.finished.connect(_amb.play)
	add_child(_amb)
	_amb.play()
	create_tween().tween_property(_amb, "volume_db", -16.0, lama)

# ------------------------------------------------------------------ 3-5. HUTAN & ALYA
func _adegan_hutan() -> void:
	_sin.boleh_lewati = true
	_sin.minta_lewati.connect(_lewati)
	# rombongan berdiri di ambang gerbang menatap hutan
	await _sin.pudar(false, 0.5)
	if _dilewati:
		await _akhiri()
		return
	var titik_aksa: Vector2 = get_node("../Rimba/TitikAksa").global_position
	var titik_alya: Vector2 = get_node("../Rimba/TitikAlyaAkhir").global_position
	_taruh_aksa(titik_aksa.x)
	_aksa.flip_h = false
	if _alya:
		_alya.jaga_di(titik_alya)
		_alya.global_position = titik_alya
		_alya.velocity = Vector2.ZERO
		_alya.hadap_paksa = 1.0
	if _nara:
		_nara.pindah_ke(null)
	await _tunggu(0.3)
	await _sin.pudar(true, 0.8)
	if await _ucap(["ALYA|Indah sekali... Ayah tidak pernah menceritakan ada hutan menyala di bawah tanah."]):
		await _akhiri()
		return
	if await _ucap([
		"NARA|Rimba Niskala. Tempat di mana alam dan mesin purba menyatu.",
		"AKSA|Tempat ini... terasa familiar.",
		"NARA|Tentu saja. Dunia ini pernah menjadi rumah. Ayo, perjalanan kalian baru saja dimulai.",
	]):
		await _akhiri()
		return
	# [Aksa mengalihkan pandangan ke Alya. Bahu Alya bergetar hebat, tangannya mengepal (*)]
	_akar.lagu_ke(-36.0, 4.0)
	await _tunggu(0.6)
	_aksa.flip_h = true
	await _tunggu(0.5)
	create_tween().tween_property(self, "_getar", 1.2, 1.2)
	await _tunggu(1.4)
	if await _ucap(["AKSA|Alya..."]):
		await _akhiri()
		return
	# (cepat-cepat mengusap mata, memaksakan senyum) (*): getar berhenti, Alya melangkah ke arah hutan
	_getar = 0.0
	if await _ucap(["ALYA|Ayo, kita tidak punya banyak waktu, kan?"]):
		await _akhiri()
		return
	if _alya:
		_alya.jaga_di(titik_alya + Vector2(22, 0))
	await _tunggu(0.4)
	# (menahan lengan Alya perlahan): Aksa melangkah ke sisinya
	await _jalan_aksa(titik_alya.x + 22.0 - 34.0, 0.6)
	_aksa.flip_h = false
	if _alya:
		_alya.hadap_paksa = -1.0
	if await _ucap(["AKSA|Berhentilah berpura-pura."]):
		await _akhiri()
		return
	if await _ucap([
		"ALYA|Aku tidak berpura-pura. Aku cuma-",
		"AKSA|Kau tidak perlu terus menjadi yang paling tegar di sini, Alya. Kita baru saja meninggalkan ayahmu di atas sana... sendirian menghadapi para mutan demi kita. Kau berhak marah, kau berhak takut. Jangan memendamnya seolah-olah semuanya baik-baik saja.",
	]):
		await _akhiri()
		return
	# [pertahanan Alya runtuh: bibir bergetar, air mata tumpah (*)]
	create_tween().tween_property(self, "_getar", 1.6, 0.6)
	await _tunggu(0.8)
	if await _ucap(["ALYA|Aku... aku takut sekali, Aksa! Dia berjanji... Ayah bilang dia hanya akan menahan pintu itu sebentar! Tapi di sana terlalu banyak monster!"]):
		await _akhiri()
		return
	# [Alya jatuh terduduk ke lantai besi, menutup wajah, menangis (*)]
	if _alya:
		_alya.hadap_paksa = 1.0
	_jongkok_alya(0.62, 0.35)
	_getar = 0.9
	await _tunggu(1.0)
	if await _ucap(["ALYA|Bagaimana kalau dia tidak berhasil turun?! Bagaimana kalau aku tidak akan pernah melihatnya lagi?! Dia adalah satu-satunya keluarga yang kumiliki, dia selalu melakukan apapun demi mewujudkan apa pun yang kuinginkan, dan dia selalu terlihat kuat walaupun sebenarnya aku tahu bahwa ayah sangatlah rapuh!"]):
		await _akhiri()
		return
	# [Aksa ikut berlutut & memeluk Alya (*): Aksa merapat & merendah, keduanya diam]
	await _jalan_aksa(titik_alya.x + 22.0 - 30.0, 0.5)     # merapat ke Alya tanpa menumpuk
	_aksa.flip_h = false
	_jongkok_aksa(0.78, 0.4)
	await _tunggu(1.2)
	if await _ucap(["AKSA|Aron itu pria terkeras kepala dan terkuat yang kita kenal. Dia bertahan hidup di tempat mengerikan ini tujuh belas tahun lalu demi membawaku ke atas, Alya. Dia pasti akan menemukan cara untuk kembali pada kita. Menangislah... keluarkan semuanya. Aku di sini bersamamu."]):
		await _akhiri()
		return
	# [Nara memperhatikan dari proyeksi gelangnya, sedih]
	if _nara:
		_nara.pindah_ke(Vector2(titik_alya.x - 70.0, titik_alya.y - 70.0))
		create_tween().tween_property(_nara, "redup", 0.45, 1.5)
	await _tunggu(1.8)
	if await _ucap(["NARA|Perpisahan memang selalu menjadi beban terberat bagi mereka yang ditinggalkan..."]):
		await _akhiri()
		return
	# [tangis mereda; Aksa melepas pelukan & membantu Alya berdiri]
	create_tween().tween_property(self, "_getar", 0.0, 2.5)
	await _tunggu(2.6)
	_jongkok_aksa(1.0, 0.4)
	await _tunggu(0.5)
	_jongkok_alya(1.0, 0.5)
	if _nara:
		_nara.pindah_ke(null)
		create_tween().tween_property(_nara, "redup", 1.0, 1.5)
	await _tunggu(0.8)
	var saber = get_node("../Adegan3").get("saber") if get_node_or_null("../Adegan3") else null
	if saber:
		saber.nyalakan(0.35)                    # (menggenggam Sword Saber-nya)
	await _tunggu(0.5)
	if await _ucap(["AKSA|Sudah merasa lebih baik? Siap untuk jalan-jalan di hutan?"]):
		await _akhiri()
		return
	if await _ucap(["ALYA|Selama tidak ada seseorang yang menganggap dirinya ultraman... aku siap."]):
		await _akhiri()
		return
	if saber:
		saber.redupkan(0.15, 1.5)
	# [Aksa dan Alya melangkah berdampingan masuk ke dalam hutan. Layar memudar hitam.]
	_sin.boleh_lewati = false
	if _alya:
		_alya.jaga_di(null)
		_alya.lepas_arahan()
	_jalan_aksa(_pemain.global_position.x + 70.0 + 300.0, 2.6)
	await _tunggu(1.1)
	await _akhiri()

func _lewati() -> void:
	_dilewati = true
	Gelembung.tutup_semua()
	if _nara:
		_nara.hentikan_bicara()

func _ucap(baris: Array) -> bool:
	await Percakapan.putar(self, baris, {}, func() -> bool: return _dilewati)
	if _pemain:
		_pemain.terkunci = true
	return _dilewati

# ------------------------------------------------------------------ PENUTUP
func _akhiri() -> void:
	if _menutup:
		return
	_menutup = true
	selesai = true
	if is_instance_valid(_sin):
		_sin.boleh_lewati = false
	# [Musik transisi dari emosional-melankolis ke tekstur organik yang menenangkan namun misterius]
	_akar.lagu_ke(-60.0, 3.0)
	_musik = AudioStreamPlayer.new()
	_musik.stream = MUSIK_RIMBA
	_musik.volume_db = -40.0
	add_child(_musik)
	_musik.play()
	create_tween().tween_property(_musik, "volume_db", -10.0, 4.0)
	if _amb:
		create_tween().tween_property(_amb, "volume_db", -24.0, 3.0)
	await _sin.pudar(false, 1.6)
	_sin.bilah(false)
	await _tunggu(1.0)
	_kartu_selesai()

func _kartu_selesai() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 70
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	var wadah := VBoxContainer.new()
	wadah.alignment = BoxContainer.ALIGNMENT_CENTER
	wadah.add_theme_constant_override("separation", 8)
	wadah.modulate.a = 0.0
	var judul := _label("BAB 1 SELESAI", 20, Color(0.95, 0.85, 0.6))              # BUKAN dari naskah
	var sub := _label("GATE OF EQUATOR", 9, Color(0.55, 0.92, 0.86))
	var ringkasan := _label("Fragmen Arsip: %d / %d" % [Arsip.jumlah_bab("bab1"), Arsip.total_bab("bab1")], 9, Color(0.75, 0.95, 0.82))
	var jeda := Control.new()
	jeda.custom_minimum_size = Vector2(0, 6)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 14)
	var btn_lanjut := _tombol("Lanjut ke Bab 2", Color(0.45, 1.0, 0.8, 0.9))
	var btn_ulangi := _tombol("Ulangi Bab 1", Color(0.95, 0.85, 0.6, 0.85))
	var btn_menu := _tombol("Kembali ke Menu", Color(0.55, 0.92, 0.86, 0.85))
	btn_ulangi.pressed.connect(func() -> void:
		Arsip.reset()
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_awal_bab1))
	btn_menu.pressed.connect(func() -> void:
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_menu))
	btn_lanjut.pressed.connect(func() -> void:
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(scene_bab2))
	if scene_bab2 != "" and ResourceLoader.exists(scene_bab2):
		baris.add_child(btn_lanjut)
	else:
		btn_lanjut.free()
	baris.add_child(btn_ulangi)
	baris.add_child(btn_menu)
	for c in [judul, sub, ringkasan, jeda, baris]:
		wadah.add_child(c)
	tengah.add_child(wadah)
	lapis.add_child(tengah)
	add_child(lapis)
	await create_tween().tween_property(wadah, "modulate:a", 1.0, 1.5).finished
	if is_instance_valid(btn_lanjut):
		btn_lanjut.grab_focus()
	else:
		btn_ulangi.grab_focus()

func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var l := Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l

func _tombol(teks: String, warna_tepi: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.96))
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.04, 0.07, 0.1, 0.9)
	gaya.border_color = warna_tepi
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 12
	gaya.content_margin_right = 12
	gaya.content_margin_top = 5
	gaya.content_margin_bottom = 5
	var sorot := gaya.duplicate() as StyleBoxFlat
	sorot.bg_color = Color(0.09, 0.16, 0.22, 0.95)
	b.add_theme_stylebox_override("normal", gaya)
	b.add_theme_stylebox_override("hover", sorot)
	b.add_theme_stylebox_override("focus", sorot)
	b.add_theme_stylebox_override("pressed", sorot)
	return b

# ------------------------------------------------------------------ pembantu
## Bar energi Resonansi (atas layar). Teks "RESONANSI" BUKAN dari naskah.
func _tampil_bar(ya: bool) -> void:
	if not ya:
		if _bar:
			_bar.queue_free()
			_bar = null
			_isi_bar = null
		return
	if _bar:
		return
	_bar = CanvasLayer.new()
	_bar.layer = 25
	var tepi := ColorRect.new()
	tepi.color = Color(0.02, 0.05, 0.06, 0.85)
	tepi.position = Vector2(216, 20)
	tepi.size = Vector2(144, 10)
	_bar.add_child(tepi)
	_isi_bar = ColorRect.new()
	_isi_bar.color = Color(0.45, 1.0, 0.85)
	_isi_bar.position = Vector2(218, 22)
	_isi_bar.size = Vector2(140, 6)
	_bar.add_child(_isi_bar)
	var l := _label("RESONANSI", 7, Color(0.6, 1.0, 0.9))
	l.position = Vector2(216, 8)
	l.size = Vector2(144, 10)
	_bar.add_child(l)
	add_child(_bar)

## Jongkok/terduduk: tinggi sprite dikali `rasio`, kaki tetap di lantai. (*) pengganti animasi duduk/berlutut.
func _jongkok_alya(rasio: float, lama: float) -> void:
	if not _alya:
		return
	var spr := _alya.get_node("Sprite") as Node2D
	if not spr.has_meta("asli"):
		spr.set_meta("asli", [spr.scale, spr.position.y])
	var asli: Array = spr.get_meta("asli")
	var kaki: float = _alya._tinggi_kaki()
	_tween_jongkok(spr, asli[0], asli[1], kaki, rasio, lama)

func _jongkok_aksa(rasio: float, lama: float) -> void:
	if not _aksa:
		return
	if not _aksa.has_meta("asli"):
		_aksa.set_meta("asli", [_aksa.scale, _aksa.position.y])
	var asli: Array = _aksa.get_meta("asli")
	var kaki := (_kaki_aksa().y - _pemain.global_position.y) / _pemain.scale.y
	_tween_jongkok(_aksa, asli[0], asli[1], kaki, rasio, lama)

## Dulu sprite dipendekkan (scale.y) sebagai pengganti pose duduk -> tampak gepeng & melayang. Sekarang ukuran sprite
## tidak diubah; bila tim menambah animasi "jongkok" di sprite, animasi itu yang diputar (slot tim).
func _tween_jongkok(spr: Node2D, skala: Vector2, pos_y: float, _kaki: float, rasio: float, _lama: float) -> void:
	spr.scale = skala
	spr.position.y = pos_y
	var anim := spr as AnimatedSprite2D
	if anim and anim.sprite_frames:
		if rasio < 1.0 and anim.sprite_frames.has_animation("jongkok"):
			anim.play("jongkok")
		elif rasio >= 1.0 and anim.animation == "jongkok":
			anim.play("idle" if anim.sprite_frames.has_animation("idle") else "diam")

func _kaki_aksa() -> Vector2:
	var cs := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape is CapsuleShape2D:
		return cs.global_position + Vector2(0, (cs.shape as CapsuleShape2D).height / 2.0 * _pemain.scale.y)
	return _pemain.global_position + Vector2(70, 142)

func _tunggu_mendarat() -> void:
	var t := 0.0
	while _pemain and not _pemain.is_on_floor() and t < 1.5:
		await (Engine.get_main_loop() as SceneTree).physics_frame
		t += get_physics_process_delta_time()

## Taruh Aksa dengan kaki di x tertentu (lantai y 640).
func _taruh_aksa(x_kaki: float) -> void:
	var off := _kaki_aksa() - _pemain.global_position
	_pemain.global_position = Vector2(x_kaki - off.x, 640.0 - off.y)
	_pemain.velocity = Vector2.ZERO
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.reset_smoothing()

## Aksa berjalan (sinematik) sampai kaki di x tertentu.
func _jalan_aksa(x_kaki: float, lama: float) -> void:
	var off := _kaki_aksa() - _pemain.global_position
	var tujuan := x_kaki - off.x
	var kanan := tujuan > _pemain.global_position.x
	_aksa.flip_h = not kanan
	_aksa.play("walk")                                  # flip_h diatur di atas
	_pemain.velocity = Vector2(40.0 if kanan else -40.0, 0)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", tujuan, lama)
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	_aksa.play("idle")

var _p_aktif = null
func _petunjuk(teks: String, kedip := true, lama := 0.0) -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()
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
