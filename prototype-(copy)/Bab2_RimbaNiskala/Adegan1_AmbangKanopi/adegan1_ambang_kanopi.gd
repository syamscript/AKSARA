# BAB 2 - ADEGAN 1: AMBANG KANOPI  (sinematik ke gameplay, Gerbang Rimba Niskala, sesaat setelah Bab 1)
# Naskah: STORYLINE_BAB2_RIMBA_NISKALA.md Adegan 1. Urutan:
#   1. Layar hitam. Tangis Alya mereda (*), mesin gerbang menutup di belakang mereka. Musik Bab 1 berakhir pada satu
#      nada panjang; tetesan air & dengung organik mengambil alih.
#   2. Kamera mengikuti Aksa & Alya melewati gerbang -> hutan bawah tanah: batang melilit pilar logam, akar bercahaya,
#      spora melayang, kubah batu menelan kanopi, cahaya biru-hijau. (Kartu judul BAB 2 = BUKAN dari naskah.)
#   3. Alya berhenti, mengangkat tangan (*) ke daun bercahaya; daun menutup perlahan.
#   4. ALYA / AKSA / ALYA. Aksa memperhatikan akar; cahaya di lengannya berdenyut lemah.
#   5. AKSA / NARA / AKSA / NARA / ALYA / NARA / AKSA / NARA / ALYA / NARA / ALYA / AKSA / ALYA.
#   6. Alya tersenyum kecil (*), lalu melihat gelang komunikasi Aksa, senyum meredup (*). ALYA / AKSA / NARA.
#   7. Kontrol ke pemain. Tujuan "Capai Menara Pemeliharaan". Prompt [A/D] Bergerak & [Space] Melompat singkat.
# (*) ekspresi yang belum ada sprite-nya diganti getar/jeda/arah hadap (slot animasi tim, lihat SPEK_ADEGAN1.md).
# Tahan E untuk melewati.
extends Node2D

const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const BUNYI_GERBANG := preload("res://SFX/Environment/blast_door.wav")
const NADA_PANJANG := preload("res://SFX/Resonansi/resonance_note_1.wav")
const BUNYI_DAUN := preload("res://SFX/Player/cloth_move_02.wav")

@export var tujuan := "Capai Menara Pemeliharaan"      # dari naskah
@export var x_aksa_awal := 300.0
@export var x_aksa_jalan := 470.0
@export var x_alya_daun := 524.0

var selesai := false
var sedang := false
var _akar: Node2D
var _sin
var _kamera: Camera2D
var _pemain: CharacterBody2D
var _aksa: AnimatedSprite2D
var _alya
var _nara
var _dilewati := false
var _getar := 0.0
var _t := 0.0

@onready var gerbang: Node2D = get_node("../Gerbang")
@onready var daun = get_node("../DaunBercahaya")

func _ready() -> void:
	_akar = get_parent()
	_mulai.call_deferred()

func _process(delta: float) -> void:
	_t += delta
	if _alya and is_instance_valid(_alya):
		var spr := _alya.get_node("Sprite") as Node2D
		spr.position.x = sin(_t * 34.0) * _getar if _getar > 0.05 else 0.0

func _mulai() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_aksa = _pemain.get_node("Aksa") as AnimatedSprite2D if _pemain else null
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")
	if _pemain == null:
		return
	if not _akar.putar_sinematik:
		_keadaan_akhir()
		_akar.lagu_ke(_akar.volume_lagu, 0.5)
		_atur_tujuan(tujuan)
		selesai = true
		return
	sedang = true
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.langsung_hitam()
	_sin.bilah(true, 0.01)
	_sin.minta_lewati.connect(_lewati)
	_kunci(true)
	_taruh_aksa(x_aksa_awal)
	if _alya:
		_alya.global_position = Vector2(x_aksa_awal - 36.0, 640.0 - _alya._tinggi_kaki())
	if _nara:
		_nara.tunda_petunjuk = 9999.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(true)
	_kamera = Camera2D.new()
	add_child(_kamera)
	_akar.atur_batas(_kamera)
	_kamera.limit_right = 1150          # kamera sinematik dibatasi ke area Adegan 1
	_kamera.zoom = Vector2(1.5, 1.5)
	_kamera.global_position = Vector2(x_aksa_awal - 10.0, 560.0)
	_kamera.make_current()
	await get_tree().physics_frame
	await _jalankan()
	await _akhiri()

func _jalankan() -> void:
	# 1 - layar hitam: tangis Alya mereda (*), gerbang menutup di belakang, nada panjang, lalu tetesan & dengung
	_getar = 0.9
	create_tween().tween_property(self, "_getar", 0.0, 4.5)
	_bunyi(BUNYI_GERBANG, -6.0)
	_tutup_gerbang(3.0)
	var nada := _bunyi(NADA_PANJANG, -8.0, 0.5)
	create_tween().tween_property(nada, "volume_db", -40.0, 4.0).set_delay(0.8)
	_sin.boleh_lewati = true
	await _tunggu(2.0)
	if _dilewati: return
	_akar.nyalakan_suasana(4.0)
	_akar.lagu_ke(-30.0, 6.0)
	await _tunggu(0.8)
	if _dilewati: return
	# 2 - kamera mengikuti Aksa & Alya melewati gerbang
	_sin.pudar(true, 1.8)
	await _jalan_aksa(x_aksa_jalan, 2.2, true)
	if _dilewati: return
	_akar.lagu_ke(-18.0, 4.0)
	await _gerak_kamera(Vector2(640, 318), 0.52, 3.4)       # hamparan hutan + kubah batu menelan kanopi
	if _dilewati: return
	_sin.kartu_judul("BAB 2", "RIMBA NISKALA", 2.4)         # BUKAN dari naskah (kartu judul bab)
	await _tunggu(4.0)
	if _dilewati: return
	# 3 - Alya berhenti, menatap pepohonan, lalu menyentuh daun bercahaya; daun menutup
	await _gerak_kamera(Vector2((x_aksa_jalan + x_alya_daun) / 2.0 + 20.0, 580.0), 1.6, 1.6)
	if _alya:
		await _alya.pergi_ke(x_alya_daun, 2.5)
		_alya.hadap_paksa = 1.0
	await _tunggu(0.6)
	if _dilewati: return
	_angkat_tangan_alya()                                   # (*) mengangkat tangan
	await _tunggu(0.35)
	_bunyi(BUNYI_DAUN, -14.0)
	daun.tutup(1.6)
	await _tunggu(1.8)
	if _dilewati: return
	if await _ucap([
		"ALYA|Aku pernah membayangkan dunia bawah tanah itu gelap, penuh debu, dan tidak punya apa-apa selain reruntuhan.",
		"AKSA|Sepertinya kau salah membayangkan.",
		"ALYA|Aku tidak keberatan salah kali ini. Lihat tempat ini. Bahkan tanaman di sini punya lampu sendiri.",
	]): return
	# 4 - Aksa memperhatikan akar yang membentang ke pilar kuno; cahaya di lengannya berdenyut sangat lemah
	_aksa.flip_h = true
	await _gerak_kamera(Vector2(450, 520), 1.3, 1.6)
	for i in 3:
		if _nara:
			_nara.kilat_gelang(0.9)
		await _tunggu(0.7)
	if _dilewati: return
	await _gerak_kamera(Vector2((x_aksa_jalan + x_alya_daun) / 2.0, 570.0), 1.5, 1.0)
	if await _ucap([
		"AKSA|Tempat ini terasa... mengenaliku.",
		"NARA|Resonansi pada gelangmu meningkat sejak kita melewati gerbang. Rimba Niskala terhubung dengan jaringan energi yang sama dengan fasilitas karantina.",
		"AKSA|Jadi hutan ini juga mesin?",
		"NARA|Tidak sepenuhnya. Sebagian besar organisme di sini tumbuh secara biologis. Namun, pola pertumbuhannya diatur oleh jaringan buatan.",
		"ALYA|Alam yang diberi sistem operasi. Aneh juga.",
		"NARA|Perumpamaan yang cukup dekat.",
	]): return
	_aksa.flip_h = false
	if await _ucap([
		"AKSA|Bisakah tempat ini menunjukkan jalan ke kota di bawah?",
		"NARA|Aku mendeteksi jalur pemeliharaan di sebelah timur. Namun, peta yang tersimpan tidak sesuai dengan struktur yang terlihat sekarang.",
		"ALYA|Maksudmu jalannya berubah?",
		"NARA|Kemungkinan besar. Ekosistem ini dapat mengubah jalur pertumbuhannya berdasarkan kondisi energi.",
		"ALYA|Bagus. Hutan yang bisa mengubah jalan. Persis yang kita butuhkan setelah perjalanan lift yang menyenangkan.",
		"AKSA|Kau mulai terdengar seperti ayahmu.",
		"ALYA|Jangan bilang begitu. Aku masih ingin punya kepribadian sendiri.",
	]): return
	# 5 - Alya tersenyum kecil (*), lebih ringan; lalu melihat gelang komunikasi Aksa dan senyumnya meredup (*)
	if _alya:
		_alya.hadap_paksa = -1.0
	_lompat_kecil_alya()
	await _tunggu(1.0)
	if _nara:
		_nara.kilat_gelang(1.2)
	await _tunggu(0.4)
	_getar = 0.25
	create_tween().tween_property(self, "_getar", 0.0, 1.2)
	await _tunggu(1.0)
	if _dilewati: return
	if await _ucap([
		"ALYA|Kita tetap akan mencari cara menghubungi Ayah, kan?",
		"AKSA|Iya. Begitu kita menemukan sinyal yang bisa menembus lapisan ini, kita coba lagi.",
		"NARA|Aku akan memeriksa kemungkinan jalur komunikasi. Untuk sekarang, prioritas kita adalah mencapai menara pemeliharaan.",
	]): return

# ------------------------------------------------------------------ penutup adegan
func _akhiri() -> void:
	sedang = false
	if _dilewati:
		await _sin.pudar(false, 0.25)
		Gelembung.tutup_semua()
		if _nara:
			_nara.hentikan_bicara()
		_keadaan_akhir()
	_sin.boleh_lewati = false
	var kam_p := _pemain.get_node("Camera2D") as Camera2D
	if not _dilewati:
		var tw := create_tween().set_parallel()
		tw.tween_property(_kamera, "global_position", kam_p.get_screen_center_position(), 1.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(_kamera, "zoom", kam_p.zoom, 1.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
	kam_p.make_current()
	kam_p.reset_smoothing()
	_kamera.queue_free()
	_kamera = null
	_sin.bilah(false)
	if _dilewati:
		_sin.pudar(true, 0.6)
	_akar.lagu_ke(_akar.volume_lagu, 3.0)
	_kunci(false)
	if _alya:
		_alya.hadap_paksa = 0.0
		_alya.lepas_arahan()
	if _nara:
		_nara.tunda_petunjuk = 20.0
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.sembunyikan(false)
	await _tunggu_nyata(0.5)
	_atur_tujuan(tujuan)
	selesai = true
	# [Prompt [A/D] Bergerak dan [Space] Melompat ditampilkan kembali secara singkat]
	var p = PetunjukLayar.tampil(self, "%s Bergerak    %s Melompat" % [PengaturanInput.teks("gerak"), PengaturanInput.teks("lompat")], false)
	await _tunggu_nyata(4.0)
	if is_instance_valid(p):
		p.tutup()
	await _tunggu_nyata(1.0)
	_sin.queue_free()

## Keadaan setelah adegan (dilewati / putar_sinematik = false).
func _keadaan_akhir() -> void:
	_getar = 0.0
	_gerbang_tertutup_langsung()
	_akar.nyalakan_suasana(0.5)
	_taruh_aksa(x_aksa_jalan)
	_aksa.flip_h = false
	_aksa.play("idle")
	if _alya:
		_alya.global_position = Vector2(x_alya_daun, 640.0 - _alya._tinggi_kaki())
		_alya.velocity = Vector2.ZERO
		_alya.set_physics_process(true)
		(_alya.get_node("Sprite") as Node2D).position = Vector2.ZERO
	if daun and not daun.tertutup:
		daun.tutup(0.3)
	if _nara:
		_nara.pindah_ke(null)

func _lewati() -> void:
	_dilewati = true
	Gelembung.tutup_semua()
	if _nara:
		_nara.hentikan_bicara()

# ------------------------------------------------------------------ gerbang menutup di belakang
func _tutup_gerbang(lama: float) -> void:
	var kiri := gerbang.get_node("DaunKiri") as Node2D
	var kanan := gerbang.get_node("DaunKanan") as Node2D
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(kiri, "position:x", 72.0, lama)
	tw.tween_property(kanan, "position:x", 144.0, lama)
	tw.tween_property(gerbang.get_node("Cahaya"), "energy", 0.12, lama)
	(gerbang.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", false)

func _gerbang_tertutup_langsung() -> void:
	(gerbang.get_node("DaunKiri") as Node2D).position.x = 72.0
	(gerbang.get_node("DaunKanan") as Node2D).position.x = 144.0
	(gerbang.get_node("Cahaya") as PointLight2D).energy = 0.12
	(gerbang.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", false)

# ------------------------------------------------------------------ pengganti ekspresi (*)
func _angkat_tangan_alya() -> void:
	# belum ada animasi mengangkat tangan: Alya condong sedikit ke depan lalu kembali (slot animasi tim)
	if _alya == null:
		return
	var s := _alya.get_node("Sprite") as Node2D
	var tw := create_tween()
	tw.tween_property(s, "rotation", 0.12, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(1.4)
	tw.tween_property(s, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_SINE)

func _lompat_kecil_alya() -> void:
	# senyum kecil, lebih ringan: lonjakan kecil sprite (slot animasi tim)
	if _alya == null:
		return
	var s := _alya.get_node("Sprite") as Node2D
	var tw := create_tween()
	tw.tween_property(s, "position:y", -3.0, 0.15).set_trans(Tween.TRANS_SINE)
	tw.tween_property(s, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_SINE)

# ------------------------------------------------------------------ pembantu
func _ucap(baris: Array) -> bool:
	await Percakapan.putar(self, baris, {}, func() -> bool: return _dilewati)
	return _dilewati

func _kunci(kunci: bool) -> void:
	_pemain.set_physics_process(not kunci)
	_pemain.velocity = Vector2.ZERO
	if _alya:
		_alya.set_physics_process(true)      # Alya tetap bergerak (mengikuti / pergi_ke)
		_alya.velocity = Vector2.ZERO
	if _aksa and kunci:
		_aksa.flip_h = false
		_aksa.play("idle")

func _kaki_off() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	var kaki := s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return kaki - _pemain.global_position

func _taruh_aksa(x_kaki: float) -> void:
	var off := _kaki_off()
	_pemain.global_position = Vector2(x_kaki - off.x, 640.0 - off.y)
	_pemain.velocity = Vector2.ZERO

## Aksa berjalan (sinematik) sampai kaki di x tertentu; kamera ikut bila `ikut`.
func _jalan_aksa(x_kaki: float, lama: float, ikut := false) -> void:
	var off := _kaki_off()
	var tujuan_x := x_kaki - off.x
	var kanan := tujuan_x > _pemain.global_position.x
	_aksa.flip_h = not kanan
	_aksa.play("walk")                                  # flip_h diatur di atas
	_pemain.velocity = Vector2(60.0 if kanan else -60.0, 0)
	var tw := create_tween()
	tw.tween_property(_pemain, "global_position:x", tujuan_x, lama)
	while tw.is_running() and not _dilewati:
		if ikut and _kamera:
			_kamera.global_position = _kamera.global_position.lerp(Vector2(_pemain.global_position.x + off.x + 20.0, 560.0), 0.08)
		await _frame()
	_pemain.velocity = Vector2.ZERO
	_aksa.play("idle")

func _gerak_kamera(ke: Vector2, zoom: float, lama: float) -> void:
	if _dilewati:
		return
	var tw := create_tween().set_parallel()
	tw.tween_property(_kamera, "global_position", ke, lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kamera, "zoom", Vector2(zoom, zoom), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _tunggu(lama)

func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _bunyi(s: AudioStream, db: float, nada := 1.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = nada
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	return p

func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame

func _tunggu(detik: float) -> void:
	var t := 0.0
	while t < detik and not _dilewati:
		await _frame()
		if not (Engine.get_main_loop() as SceneTree).paused:     # menu jeda: waktu adegan ikut berhenti
			t += get_process_delta_time()

func _tunggu_nyata(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false).timeout
