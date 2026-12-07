# BAB 2 - ADEGAN 6: SANG PENJAGA RIMBA  (gameplay / bos, Sanctum Akar) - pengganti boss fight (revisi dosen)
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 6. Pilihan "A · Simpul pada Jeda" (Dokumen/skema_a6.png).
#   1. Koridor: cahaya ruangan padam satu per satu. Tanah bergetar, Penjaga muncul dari balik batang pohon purba.
#      ALYA / NARA / ALYA ("ALyA" di naskah) / NARA.
#   2. Akar menutup jalan keluar; bos dimulai (musik bos). NARA "Perhatikan jeda...".
#   3. Fase 1 & 2: hindari serangan; saat JEDA tahan [E] di simpul lantai yang menyala. Penjaga menutup simpul yang baru
#      dipakai & berjaga di sisi itu. Pertama kali: AKSA / ALYA / NARA. Fase 2 menambah akar duri.
#   4. Fase akhir: Penjaga mengumpulkan energi di pusat tubuh (bar); simpul pusat di struktur logam -> tahan [E].
#      Cahaya menyebar ke seluruh akar, gerakan berhenti.
#   5. Penjaga terhuyung & berlutut, tidak hancur; musik berhenti. AKSA / NARA / ALYA / NARA. SANG PENJAGA x3 + AKSA x2.
#      Akar membuka pintu ke ruang inti. ALYA / AKSA / NARA. Notifikasi "Sang Penjaga Rimba dikalahkan."
extends "res://Bab2_RimbaNiskala/Umum_Bab2/bantu_adegan.gd"

const SimpulTahan = preload("res://Bab2_RimbaNiskala/Adegan6_SangPenjagaRimba/simpul_tahan.gd")
const MUSIK_BOS := preload("res://AKSARA_Musik/AKSARA_Musik/BGM/boss_guardian.ogg")
const BUNYI_PADAM := preload("res://SFX/Environment/neon_flicker_02.wav")
const BUNYI_GEMPA := preload("res://SFX/Environment/rubble_fall_01.wav")
const BUNYI_AKAR := preload("res://SFX/Environment/wood_creak_01.wav")
const BUNYI_STABIL := preload("res://SFX/Resonansi/resonance_puzzle_solved.wav")
const BUNYI_GEMA := preload("res://SFX/Resonansi/gong_ageng.wav")

@export var lama_kumpul := 14.0
@export var tujuan_inti := "Masuki Ruang Inti Rimba"                     # BUKAN dari naskah (teks HUD)

var mulai := false
var bertarung := false
var fase := 1
var terpakai_fase := 0
var dialog_simpul := false
var fase_akhir := false
var selesai := false
var _bar: CanvasLayer
var _isi_bar: ColorRect
var _sisa_kumpul := 0.0
var _guncang := 0.0
var _zoom_asal := Vector2.ZERO            # zoom kamera pemain sebelum arena (dipulihkan setelah Penjaga tenang)

@onready var sanctum: Node2D = get_node("../Sanctum")
@onready var penjaga = get_node("../Sanctum/Penjaga")
@onready var s_kiri = get_node("../Sanctum/SimpulKiri")
@onready var s_kanan = get_node("../Sanctum/SimpulKanan")
@onready var s_pusat = get_node("../Sanctum/SimpulPusat")
@onready var pintu_masuk: Node2D = get_node("../Sanctum/AkarMasuk")
@onready var pintu_inti: Node2D = get_node("../Sanctum/PintuInti")

func _ready() -> void:
	sanctum.get_node("PemicuKoridor").body_entered.connect(_koridor)
	sanctum.get_node("PemicuArena").body_entered.connect(_masuk_arena)
	for s in [s_kiri, s_kanan, s_pusat]:
		s.terisi.connect(_simpul_terisi)
	penjaga.jeda_mulai.connect(_jeda_mulai)
	penjaga.jeda_selesai.connect(_jeda_selesai)
	penjaga.kumpul_habis.connect(_kumpul_habis)
	penjaga.visible = false
	_atur_akar(pintu_masuk, false, true)
	_atur_akar(pintu_inti, true, true)
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_tokoh()
	if _akar.peta_bersambung:
		return                                   # tujuan dipasang saat Aksa tiba lewat lubang akar (tiba())
	if _akar.putar_sinematik:
		_sin = Sinematik.new()
		add_child(_sin)
		_sin.langsung_hitam()
		_pemain.terkunci = true
		await _tunggu(0.4)
		_sin.pudar(true, 1.2)
		await _jalan_aksa(_o().x + 140.0, 1.2)
		_pemain.terkunci = false
	_atur_tujuan("Buka Akses Menuju Sanctum Akar")                    # lanjutan tujuan naskah Adegan 5

## Peta bersambung: Aksa jatuh dari lubang akar kolam ke Sanctum.
func tiba() -> void:
	_atur_tujuan("Buka Akses Menuju Sanctum Akar")                    # lanjutan tujuan naskah Adegan 5

func _process(delta: float) -> void:
	super._process(delta)
	_kamera_arena(delta)
	if _kamera and _guncang > 0.0:
		_guncang = maxf(_guncang - delta, 0.0)
		_kamera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 5.0 * minf(_guncang * 2.0, 1.0) * float(Engine.get_meta("getaran", 1.0))
	if fase_akhir and _isi_bar and penjaga.aktif:
		_sisa_kumpul = maxf(_sisa_kumpul - delta, 0.0)
		_isi_bar.size.x = 140.0 * _sisa_kumpul / lama_kumpul
		_isi_bar.color = Color(1.0, 0.5, 0.35) if (_sisa_kumpul < 4.0 and fmod(_t_bantu, 0.4) < 0.2) else Color(1.0, 0.85, 0.45)

## Kamera arena: selama bos, kamera pemain melebar dan bergeser ke arah Penjaga agar Aksa & Penjaga sama-sama terlihat.
func _kamera_arena(delta: float) -> void:
	if _pemain == null or _kamera != null:
		return
	var kam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if kam == null:
		return
	if _zoom_asal == Vector2.ZERO:
		_zoom_asal = kam.zoom
	var aktif_arena := bertarung and not selesai
	kam.set_meta("kamera_adegan", aktif_arena)      # kamera rombongan Alya tidak ikut mengatur selama arena
	var geser := 0.0
	var geser_y := 0.0
	var zoom := _zoom_asal
	if aktif_arena:
		# dasar zoom arena = ZOOM_AREA (Penjaga pohon setinggi ±216 px harus terlihat utuh), lalu melebar sesuai jarak
		var dasar := Vector2(minf(ZOOM_AREA, _zoom_asal.x), minf(ZOOM_AREA, _zoom_asal.y))
		var jarak: float = penjaga.global_position.x - _pemain.global_position.x
		geser = clampf(jarak * 0.5, -260.0, 260.0)
		geser_y = -45.0
		zoom = dasar * clampf(480.0 / maxf(absf(jarak) + 220.0, 1.0), 0.85, 1.0)
	var k := minf(delta * 2.5, 1.0)
	kam.offset.x = lerpf(kam.offset.x, geser, k)
	kam.offset.y = lerpf(kam.offset.y, geser_y, k)
	kam.zoom = kam.zoom.lerp(zoom, k)

# ------------------------------------------------------------------ 1. KORIDOR & KEMUNCULAN
func _koridor(b: Node) -> void:
	if b != _pemain or mulai:
		return
	mulai = true
	# seluruh cahaya di ruangan padam satu per satu
	for l in sanctum.get_node("LampuKoridor").get_children():
		_bunyi(BUNYI_PADAM, -16.0)
		for c in l.get_children():
			if c is PointLight2D:
				create_tween().tween_property(c, "energy", 0.0, 0.2)
			elif c is CanvasItem:
				create_tween().tween_property(c, "modulate", Color(0.25, 0.3, 0.3), 0.2)
		await _tunggu(0.35)

func _masuk_arena(b: Node) -> void:
	if b != _pemain or bertarung or selesai:
		return
	if not mulai:
		_koridor(b)
	bertarung = true
	_sinematik_mulai()
	_kamera_mulai(Rect2(_o().x + 600, _o().y - 100, 1360, 1004))
	await _gerak_kamera(_o() + Vector2(1180, 560), 1.0, 1.2)
	# tanah bergetar; Penjaga muncul dari balik batang pohon
	_bunyi(BUNYI_GEMPA, -2.0)
	_guncang = 1.6
	penjaga.visible = true
	await penjaga.muncul(_o().x + 1275.0, 2.0)
	await _ucap([
		"ALYA|Itu... penjaganya?",
		"NARA|Sang Penjaga Rimba. Sistem mengidentifikasi kita sebagai akses yang belum diverifikasi.",
		"ALYA|Bisakah kau memberitahunya bahwa kita hanya ingin berlibur disini?",
		"NARA|Apa-apaan itu? aku mencoba mengirimkan identitas Resonansi Aksa. Tidak ada respons.",
	])
	_pemain.terkunci = true
	# akar menutup jalan keluar; pertarungan bos dimulai
	_bunyi(BUNYI_AKAR, -4.0)
	var titik_alya: Vector2 = sanctum.get_node("TitikAlya").global_position
	if _alya and _alya.global_position.x < pintu_masuk.global_position.x + 60.0:
		# Alya masih di mulut koridor: pindahkan ke dalam arena dulu agar tidak terjepit akar yang menutup
		_alya.global_position = titik_alya
		_alya.velocity = Vector2.ZERO
	_atur_akar(pintu_masuk, true)
	if _alya:
		_alya.jaga_di(titik_alya)
	_akar.ganti_lagu(MUSIK_BOS, -10.0, 1.5)
	await _kamera_selesai(0.8)
	_sinematik_selesai()
	penjaga.mulai_serang()
	_atur_tujuan("Ganggu aliran energi Penjaga")                       # BUKAN dari naskah (teks HUD)
	await _tunggu(0.8)
	await _ucap(["NARA|Perhatikan jeda di antara serangannya! Jangan menyerang saat lapisan luarnya menyala."])

# ------------------------------------------------------------------ 2-3. JEDA & SIMPUL ARENA
func _jeda_mulai() -> void:
	if fase_akhir:
		return
	for s in [s_kiri, s_kanan]:
		if s.keadaan == SimpulTahan.Keadaan.MATI:
			s.atur(SimpulTahan.Keadaan.SIAP)

func _jeda_selesai() -> void:
	for s in [s_kiri, s_kanan]:
		if s.keadaan == SimpulTahan.Keadaan.SIAP:
			s.atur(SimpulTahan.Keadaan.MATI)

func _simpul_terisi(s) -> void:
	if s == s_pusat:
		await _penjaga_tenang()
		return
	_jeda_selesai()
	penjaga.goyah()
	terpakai_fase += 1
	if _nara:
		_nara.kilat_gelang(2.0)
	await _tunggu(0.5)
	# Penjaga menutup simpul yang baru dipakai & berjaga di sisi itu
	s.atur(SimpulTahan.Keadaan.TERTUTUP)
	penjaga.jaga_ke(s.global_position.x + (180.0 if s == s_kiri else -180.0))
	if not dialog_simpul:
		dialog_simpul = true
		penjaga.hentikan()
		await _tunggu(0.4)
		await _ucap([
			"AKSA|Ia menutup bagian yang kuserang sebelumnya!",
			"ALYA|Simpul di lantai menyala setiap kali ia mengubah pola. Mungkin kita bisa mengalihkan energinya!",
			"NARA|Benar. Gunakan Resonansi pada simpul arena ketika Penjaga membuka jarak. Itu dapat mengganggu aliran energinya untuk sesaat.",
		])
		await _tunggu(0.3)
		penjaga.mulai_serang()
	if terpakai_fase >= 2:
		terpakai_fase = 0
		if fase == 1:
			# fase 2: kedua simpul dibuka lagi, ditambah akar duri
			fase = 2
			penjaga.fase = 2
			s_kiri.atur(SimpulTahan.Keadaan.MATI)
			s_kanan.atur(SimpulTahan.Keadaan.MATI)
			_akar.lagu.pitch_scale = 1.08
			_akar.lagu_ke(-8.0, 1.0)
			_atur_tujuan("Ganggu aliran energi Penjaga (fase 2)")       # BUKAN dari naskah (teks HUD)
		else:
			await _mulai_fase_akhir()

# ------------------------------------------------------------------ 4. FASE AKHIR
func _mulai_fase_akhir() -> void:
	fase_akhir = true
	penjaga.hentikan()
	_akar.lagu.pitch_scale = 1.15
	await penjaga.jaga_ke(_o().x + 1275.0, 1.0)
	s_kiri.atur(SimpulTahan.Keadaan.TERTUTUP)
	s_kanan.atur(SimpulTahan.Keadaan.TERTUTUP)
	s_pusat.atur(SimpulTahan.Keadaan.SIAP)
	_tampil_bar(true)
	_atur_tujuan("Salurkan Resonansi ke simpul pusat")                 # BUKAN dari naskah (teks HUD)
	if _nara:
		_nara.bicara("Energinya terkumpul di pusat! Naik ke simpul di struktur logam itu!", 3.2)   # BUKAN dari naskah
	_kumpul()

func _kumpul() -> void:
	_sisa_kumpul = lama_kumpul
	penjaga.aktif = true
	await penjaga.kumpul_energi(lama_kumpul)

func _kumpul_habis() -> void:
	# energi terlepas (hentakan besar); fase akhir diulang
	if selesai:
		return
	_guncang = 0.8
	await _tunggu(1.4)
	if not selesai:
		_kumpul()

func _penjaga_tenang() -> void:
	selesai = true
	fase_akhir = false
	_tampil_bar(false)
	_tujuan_selesai()
	penjaga.hentikan()
	_bunyi(BUNYI_STABIL, -2.0)
	_sinematik_mulai()
	# cahaya menyebar ke seluruh akar
	for l in sanctum.get_node("AkarArena").get_children():
		var p := l.get_node_or_null("Pendar") as CanvasItem
		if p:
			create_tween().tween_property(p, "modulate", Color(2.0, 2.0, 2.0, 1.0), 1.2)
	create_tween().tween_property(sanctum.get_node("CahayaArena"), "energy", 1.2, 1.2)
	await _tunggu(1.0)
	# Penjaga terhuyung, tidak hancur, berlutut; musik pertarungan berhenti
	_akar.lagu_ke(-60.0, 1.2)
	_akar.suasana_ke(1.0, 2.0)
	await penjaga.berlutut()
	await _tunggu(0.6)
	await _kumpulkan_alya()
	await _ucap([
		"AKSA|Kenapa ia berhenti?",
		"NARA|Aliran energinya telah stabil. Sepertinya ia tidak lagi menganggap kita sebagai ancaman langsung.",
		"ALYA|Jadi kita tidak perlu menghancurkannya?",
		"NARA|Tidak. Ia bagian dari ekosistem. Menghentikan serangannya sudah cukup.",
	])
	_pemain.terkunci = true
	# kepala Penjaga terangkat; suara gema rendah berlapis
	await penjaga.angkat_kepala(1.2)
	var suara: Node2D = penjaga.get_node("Suara")
	suara.set_meta("warna", Color(0.55, 1.0, 0.75))
	suara.set_meta("gaya", "mengambang")
	suara.set_meta("kepala", Vector2.ZERO)
	var gema := func(teks: String) -> void:
		_bunyi(BUNYI_GEMA, -10.0, 0.45)
		_bunyi(BUNYI_GEMA, -16.0, 0.3)
		await _ucap(["SANG PENJAGA|" + teks], {"SANG PENJAGA": suara})
	await gema.call("Yang datang membawa gema... telah dikenali.")
	await _ucap(["AKSA|Kau bisa bicara?"])
	await gema.call("Jaringan mendengar. Jaringan mengingat.")
	await _ucap(["AKSA|Apa yang diingatnya tentang aku?"])
	await gema.call("Ingatan bukan milik satu nama.")
	_pemain.terkunci = true
	# Penjaga menunduk lagi; akar di belakangnya membuka pintu menuju ruang inti
	await penjaga.tunduk(1.0)
	_bunyi(BUNYI_AKAR, -4.0)
	_atur_akar(pintu_inti, false)
	_atur_akar(pintu_masuk, false)
	await _tunggu(1.2)
	await _ucap([
		"ALYA|Aku tidak yakin kita baru saja mendapat jawaban. Batu besar itu sangat mengecewakan.",
		"AKSA|Setidaknya sekarang kita punya jalan.",
		"NARA|Dan satu fragmen memori yang belum terbuka. Ruang di balik pintu itu menyimpan data yang lebih tua.",
	])
	if _alya:
		_alya.jaga_di(null)
		_alya.lepas_arahan()
	_sinematik_selesai()
	_akar.ganti_lagu(_akar.lagu_bab, _akar.volume_lagu, 2.0)
	await _spanduk("Sang Penjaga Rimba dikalahkan.", 2.4)              # dari naskah
	_spanduk("Akses ke Ruang Inti Rimba terbuka.", 2.4)                # dari naskah (Reward)
	_atur_tujuan(tujuan_inti)

# ------------------------------------------------------------------ pembantu
## Akar penutup (anak akar_tumbuh + Badan/Bentuk): tutup = tumbuh & menghalangi.
func _atur_akar(n: Node2D, tutup: bool, langsung := false) -> void:
	(n.get_node("Badan/Bentuk") as CollisionShape2D).set_deferred("disabled", not tutup)
	for a in n.get_children():
		if a.has_method("tumbuh_ke"):
			if langsung:
				a.atur_tumbuh(1.0 if tutup else 0.0)
			else:
				a.tumbuh_ke(1.0 if tutup else 0.0, 1.0)

## Bar energi Penjaga (fase akhir). Teks bar BUKAN dari naskah.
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
	tepi.color = Color(0.05, 0.04, 0.02, 0.85)
	tepi.position = Vector2(216, 20)
	tepi.size = Vector2(144, 10)
	_bar.add_child(tepi)
	_isi_bar = ColorRect.new()
	_isi_bar.color = Color(1.0, 0.85, 0.45)
	_isi_bar.position = Vector2(218, 22)
	_isi_bar.size = Vector2(140, 6)
	_bar.add_child(_isi_bar)
	var l := Label.new()
	l.text = "ENERGI PENJAGA"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 7)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.5))
	l.position = Vector2(216, 8)
	l.size = Vector2(144, 10)
	_bar.add_child(l)
	add_child(_bar)
