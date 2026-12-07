# BAB 2 - ADEGAN 4: KOLAM MEMORI  (gameplay lalu sinematik) - puzzle tiga simpul akar & Fragmen Memori I
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 4. Skema: Dokumen/skema_a4.png. Gaya memori: "A · Ruang Memori di dunia".
#   1. Masuk dari Scene 1. Kolam tidak memantulkan Aksa & Alya, tetapi kilasan ruang putih, sosok berjalan, menara runtuh.
#      ALYA / NARA / AKSA / NARA / ALYA.
#   2. Prompt [R] Petunjuk (relief: urutan aliran cahaya) & [E] Interaksi: tiga simpul sesuai urutan -> akar membuka kristal.
#   3. Sentuh kristal: cahaya memenuhi layar, suara hutan hilang, dengung lembut. Ruang Memori: lab purba, peta jaringan,
#      ilmuwan, alarm jauh; SUARA MEMORI x3; gambar terputus -> pintu besar & tujuh lingkaran; SUARA MEMORI.
#   4. Aksa terhuyung (*), Alya menahan. Dialog; proyeksi Nara berkedip & menatap Aksa. Aksa melepas kristal; Alya curiga.
#   5. Notifikasi "Fragmen Memori I diperoleh." Jalur ke kawasan pemeliharaan terbuka.
extends "res://Bab2_RimbaNiskala/Umum_Bab2/bantu_adegan.gd"

const BUNYI_NADA := [preload("res://SFX/Resonansi/resonance_note_3.wav"), preload("res://SFX/Resonansi/resonance_note_5.wav"),
	preload("res://SFX/Resonansi/resonance_note_7.wav")]
const BUNYI_SALAH := preload("res://SFX/Resonansi/resonance_wrong.wav")
const BUNYI_SELESAI := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_AKAR := preload("res://SFX/Environment/wood_creak_01.wav")
const BUNYI_KRISTAL := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_ALARM := preload("res://SFX/UI/error_02.wav")
const BUNYI_PUTUS := preload("res://SFX/UI/glitch_01.wav")
const DENGUNG := preload("res://SFX/Ambience/amb_underground_hum_loop.wav")
const BUNYI_RELIEF := preload("res://SFX/Interaction/book_page_01.wav")

@export var tujuan_kolam := "Selidiki Kolam Memori"                    # dari naskah (Adegan 3)
@export var tujuan_lanjut := "Telusuri kawasan pemeliharaan"           # BUKAN dari naskah (teks HUD)
@export var urutan: Array[int] = [2, 1, 0]                             # indeks simpul: 0 kiri, 1 atas, 2 kanan

var mulai := false
var puzzle_aktif := false
var puzzle_selesai := false
var memori_selesai := false
var selesai := false
var maju := 0
var salah := 0
var _t := 0.0

@onready var simpul := [get_node("../Kolam/SimpulKiri"), get_node("../Kolam/SimpulAtas"), get_node("../Kolam/SimpulKanan")]
@onready var relief = get_node("../Kolam/Relief")
@onready var kristal = get_node("../Kolam/Kristal")
@onready var kilasan: Node2D = get_node("../Kolam/Kilasan")
@onready var memori: Node2D = get_node("../RuangMemori")
@onready var gerbang_a5: Node2D = get_node("../Kolam/GerbangAkar")

func _ready() -> void:
	get_node("../Kolam/PemicuTepi").body_entered.connect(_tepi_kolam)
	relief.dipakai.connect(_baca_relief)
	relief.atur_aktif(false)
	kristal.dipakai.connect(_sentuh_kristal)
	kristal.atur_aktif(false)
	for s in simpul:
		s.disentuh.connect(_simpul_disentuh)
	memori.visible = false
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_tokoh()
	_atur_gerbang(true)
	if _akar.peta_bersambung:
		return                                   # peta bersambung: Aksa datang berjalan dari lembah; tujuan sudah dari Adegan 3
	if _akar.putar_sinematik:
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.langsung_hitam()
		_pemain.terkunci = true
		await _tunggu(0.4)
		_sin.pudar(true, 1.2)
		await _jalan_aksa(120.0, 1.2)
		_pemain.terkunci = false
	_atur_tujuan(tujuan_kolam)

func _process(delta: float) -> void:
	super._process(delta)
	_t += delta
	# kilasan di permukaan kolam (ruang putih, sosok berjalan, menara runtuh) berganti-ganti
	if not memori_selesai:
		var i := int(_t / 1.6) % kilasan.get_child_count()
		for k in kilasan.get_child_count():
			var c := kilasan.get_child(k) as CanvasItem
			var target := 0.55 if k == i else 0.0
			c.modulate.a = lerpf(c.modulate.a, target * (0.8 + 0.2 * sin(_t * 9.0)), 0.06)
	# sosok di ruang memori berjalan pelan
	if memori.visible:
		for s in memori.get_node("Sosok").get_children():
			(s as Node2D).position.x += sin(_t * 0.7 + s.get_index()) * 0.15

# ------------------------------------------------------------------ 1. TEPI KOLAM
func _tepi_kolam(b: Node) -> void:
	if b != _pemain or mulai:
		return
	mulai = true
	await _ucap([
		"ALYA|Itu bukan pantulan kita.",
		"NARA|Kolam ini merupakan media penyimpanan biologis. Airnya membawa partikel data yang terhubung dengan akar utama.",
		"AKSA|Jadi ini arsip?",
		"NARA|Lebih tepatnya, fragmen memori yang disimpan melalui jaringan organik.",
		"ALYA|Seperti ingatan yang ditanam di dalam hutan.",
	])
	puzzle_aktif = true
	_zoom_area(true)                         # panel simbol relief terlihat utuh
	relief.atur_aktif(true)
	for s in simpul:
		s.atur(false, true)
	_petunjuk("%s Petunjuk    %s Interaksi" % [PengaturanInput.teks("baca"), PengaturanInput.teks("interaksi")], false, 7.0)          # prompt dari naskah
	_atur_tujuan("Aktifkan tiga simpul energi (0/3)")               # BUKAN dari naskah (teks HUD)

# ------------------------------------------------------------------ 2. RELIEF & SIMPUL
func _baca_relief() -> void:
	relief.reset()                                                  # bisa dibaca berulang
	_bunyi(BUNYI_RELIEF, -10.0)
	var panel := relief.get_node("Panel") as Node2D
	panel.visible = true
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.3)
	# cahaya mengalir berurutan di relief (menunjukkan urutan)
	var titik := panel.get_node("Aliran") as Node2D
	for n in 2:
		for k in urutan.size():
			var p := panel.get_node("Pola%d" % (k + 1)) as Node2D
			titik.position = p.position
			p.modulate = Color(2.0, 2.0, 1.4)
			await _tunggu(0.55)
			p.modulate = Color(1, 1, 1)
	await _tunggu(1.2)
	create_tween().tween_property(panel, "modulate:a", 0.0, 0.4)

func _simpul_disentuh(s) -> void:
	if not puzzle_aktif:
		return
	var i: int = simpul.find(s)
	if s.nyala:
		return
	if i == urutan[maju]:
		s.atur(true, false)
		_bunyi(BUNYI_NADA[maju], -4.0)
		maju += 1
		_atur_tujuan("Aktifkan tiga simpul energi (%d/3)" % maju)
		if maju >= urutan.size():
			_buka_kristal()
	else:
		salah += 1
		maju = 0
		_bunyi(BUNYI_SALAH, -6.0)
		for k in simpul:
			k.atur(false, true)
		_atur_tujuan("Aktifkan tiga simpul energi (0/3)")
		if _nara and salah >= 2:
			_nara.bicara("Urutannya belum tepat. Baca reliefnya dengan R, lalu ikuti arah alirannya.", 3.2)   # BUKAN dari naskah

func _buka_kristal() -> void:
	puzzle_aktif = false
	puzzle_selesai = true
	relief.atur_aktif(false)
	_tujuan_selesai()
	_bunyi(BUNYI_SELESAI, -4.0)
	await _tunggu(0.4)
	_bunyi(BUNYI_AKAR, -6.0)
	for a in kristal.get_node("Kunci").get_children():
		if a.has_method("tumbuh_ke"):
			a.tumbuh_ke(0.0, 1.6)
	var g := kristal.get_node("Gambar") as Node2D
	# kristal berdiri di tanah (kolam tanpa air, keputusan tim): saat terbuka kristal menyala lebih terang, tidak turun
	create_tween().tween_property(g, "modulate", Color(1.5, 1.5, 1.7), 1.6).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(kristal.get_node("Cahaya"), "energy", 1.4, 1.2)
	await _tunggu(1.6)
	kristal.atur_aktif(true)
	_petunjuk(PengaturanInput.prompt("interaksi", "Interaksi"), true, 5.0)

# ------------------------------------------------------------------ 3. FRAGMEN MEMORI I
func _sentuh_kristal() -> void:
	_tutup_petunjuk()
	_zoom_area(false, 0.6)
	_sinematik_mulai()
	if _alya:
		_alya.jaga_di(_alya.global_position)
	_bunyi(BUNYI_KRISTAL, -4.0)
	if _nara:
		_nara.kilat_gelang(3.0)
	# cahaya memenuhi layar, suara hutan menghilang, dengung lembut menyerupai suara manusia
	await _layar_putih(1.0, 0.9)
	_akar.suasana_ke(0.0, 0.4)
	_akar.lagu_ke(-50.0, 0.6)
	var dengung := AudioStreamPlayer.new()
	dengung.stream = DENGUNG
	dengung.pitch_scale = 1.9
	dengung.volume_db = -40.0
	add_child(dengung)
	dengung.play()
	create_tween().tween_property(dengung, "volume_db", -18.0, 1.5)
	memori.visible = true
	_kamera_mulai(Rect2(memori.global_position.x - 40.0, -200.0, 1400.0, 1000.0))
	_kamera.global_position = memori.get_node("TitikLab").global_position
	_kamera.zoom = Vector2(1.25, 1.25)
	await _tunggu(0.3)
	await _layar_putih(0.0, 1.2)
	# laboratorium purba: alarm terdengar jauh
	var alarm := _alarm()
	var suara: Node2D = memori.get_node("Suara")
	suara.set_meta("warna", Color(0.75, 0.9, 1.0))
	suara.set_meta("gaya", "mengambang")
	suara.set_meta("kepala", Vector2.ZERO)
	await _ucap([
		"SUARA MEMORI|Jaringan ini dibuat untuk menjaga kehidupan, bukan menggantikannya.",
		"SUARA MEMORI|Kita menghubungkan akar, air, dan mesin agar semua bagian dapat saling memulihkan.",
		"SUARA MEMORI|Tapi sekarang ia menyimpan setiap pola. Ia tidak lagi tahu kapan harus melepaskan sesuatu.",
	], {"SUARA MEMORI": suara})
	# gambar terputus -> sekilas pintu besar dan tujuh lingkaran cahaya
	_bunyi(BUNYI_PUTUS, -6.0)
	await _layar_putih(0.9, 0.12)
	_kamera.global_position = memori.get_node("TitikPintu").global_position
	suara.global_position = memori.get_node("TitikPintu").global_position + Vector2(0, -70)
	await _layar_putih(0.0, 0.25)
	var cincin := memori.get_node("Pintu/Lingkaran") as Node2D
	for c in cincin.get_children():
		create_tween().tween_property(c, "modulate:a", 1.0, 0.5).set_delay(c.get_index() * 0.15)
	await _tunggu(1.4)
	await _ucap(["SUARA MEMORI|Jika anak itu terbangun, jangan biarkan jaringan menentukan siapa dirinya."], {"SUARA MEMORI": suara})
	await _tunggu(0.4)
	# fragmen padam
	alarm.queue_free()
	await _layar_putih(1.0, 0.4)
	memori.visible = false
	await _kamera_selesai(0.0)
	create_tween().tween_property(dengung, "volume_db", -60.0, 0.8)
	_akar.suasana_ke(1.0, 2.0)
	_akar.lagu_ke(_akar.volume_lagu, 3.0)
	# Aksa terhuyung dan nyaris jatuh (*); Alya segera menahan lengannya
	_jongkok_aksa(0.8, 0.25)
	if _aksa:
		_condong(_aksa, -0.12, 0.25, 0.8)
	await _layar_putih(0.0, 0.5)
	if _alya:
		_alya.jaga_di(null)
		_alya.lepas_arahan()
		await _alya.pergi_ke(_kaki().x - 26.0, 1.2)
		_alya.hadap_paksa = 1.0
	_jongkok_aksa(1.0, 0.6)
	memori_selesai = true
	_arsip_memori()
	await _ucap([
		"ALYA|Aksa! Kau dengar aku?",
		"AKSA|Aku melihat tempat lain. Ada orang-orang... mereka sedang membicarakan tempat tifak jelas ini.",
		"NARA|Fragmen memori berhasil dipulihkan. Namun, sebagian besar datanya rusak.",
		"AKSA|Kau mengenali suara itu?",
	])
	_pemain.terkunci = true
	# [Proyeksi Nara berkedip; ekspresinya berubah seolah mengingat sesuatu yang menyakitkan; ia menatap Aksa, bukan kristal]
	if _nara:
		_nara.berkedip(1.6)
		_nara.pindah_ke(_kaki() + Vector2(34, -72))
	_hadap_aksa(true)
	await _tunggu(1.8)
	await _ucap([
		"NARA|Aku... tidak dapat memastikan. Ada bagian dari memoriku yang merespons suara tersebut.",
		"AKSA|Kau bilang memorimu terkunci. Apa ada hubungan antara kau dan tempat ini?",
		"NARA|Aku dibuat pada masa Peradaban Aksara. Itu yang dapat kupastikan.",
		"ALYA|Dan apa yang tidak dapat kau pastikan?",
		"NARA|Alasan aku disimpan di dalam kristal itu. Serta mengapa frekuensimu dapat membangunkanku… sepertinya.",
		"AKSA|Kau selalu bilang akan memanduku. Tapi kadang aku merasa kau tahu lebih banyak daripada yang kau katakan.",
		"NARA|Aku tidak akan memberikan jawaban yang belum dapat kubuktikan, Aksa.",
	])
	_pemain.terkunci = true
	# [Aksa melepaskan kristal perlahan, tidak memaksa. Alya memperhatikan keduanya dengan curiga.]
	create_tween().tween_property(kristal.get_node("Cahaya"), "energy", 0.4, 1.2)
	await _tunggu(1.0)
	if _alya and _nara:
		_alya.hadap_paksa = signf(_nara.global_position.x - _alya.global_position.x)
	await _tunggu(1.2)
	await _ucap([
		"ALYA|Kalau ingatanmu kembali sedikit demi sedikit, mungkin kita akan menemukan jawabannya bersama.",
		"NARA|Terima kasih, Alya.",
	])
	if _nara:
		_nara.pindah_ke(null)
	if _alya:
		_alya.hadap_paksa = 0.0
		_alya.lepas_arahan()
	_sinematik_selesai()
	# notifikasi & jalur ke kawasan pemeliharaan
	_spanduk("Fragmen Memori I diperoleh.", 2.6)                   # dari naskah
	_bunyi(BUNYI_AKAR, -6.0)
	_atur_gerbang(false)
	_atur_tujuan(tujuan_lanjut)
	selesai = true

func _arsip_memori() -> void:
	Arsip.catat_catatan("bab2_fragmen_memori_1", "FRAGMEN MEMORI I",
		"Jaringan ini dibuat untuk menjaga kehidupan, bukan menggantikannya. Kita menghubungkan akar, air, dan mesin agar semua bagian dapat saling memulihkan. Tapi sekarang ia menyimpan setiap pola. Ia tidak lagi tahu kapan harus melepaskan sesuatu. Jika anak itu terbangun, jangan biarkan jaringan menentukan siapa dirinya.")

func _alarm() -> Node:
	var n := Node.new()
	add_child(n)
	var f := func() -> void:
		while is_instance_valid(n):
			var p := AudioStreamPlayer.new()
			p.stream = BUNYI_ALARM
			p.volume_db = -26.0
			p.pitch_scale = 0.7
			n.add_child(p)
			p.play()
			p.finished.connect(p.queue_free)
			await _tunggu(1.3)
	f.call()
	return n

## Gerbang akar menuju kawasan pemeliharaan (tertutup sampai fragmen memori diperoleh).
func _atur_gerbang(tutup: bool) -> void:
	(gerbang_a5.get_node("Badan/Bentuk") as CollisionShape2D).set_deferred("disabled", not tutup)
	for a in gerbang_a5.get_children():
		if a.has_method("tumbuh_ke"):
			if tutup:
				a.atur_tumbuh(1.0)
			else:
				a.tumbuh_ke(0.0, 1.4)
