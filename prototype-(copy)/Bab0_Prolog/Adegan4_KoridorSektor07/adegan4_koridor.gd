# PROLOG - ADEGAN 4: KORIDOR SEKTOR 07  (gameplay, Saranjana 3187) - TANPA pertarungan.
# Naskah: Prolog Adegan 4 (mekanik lompat, jongkok, panjat, menghindar). Penyesuaian (keputusan tim 5 Des 2026,
# karena jongkok & panjat belum ada di Script/player.gd):
#   - "[S] Jongkok" menyelinap melewati mutan  -> bersembunyi di CERUK dinding dengan [E] (Umum_Prolog/ceruk.gd)
#   - "[W] Panjat" ventilasi                  -> naik ke saluran ventilasi dengan LOMPAT GANDA (reruntuhan 3 tile)
# Urutan:
#   1. Koridor rusak (kabel memercik, tumpukan brankar). Mutan pincang di balik kaca retak: AKSA "Makhluk apa itu...?"
#   2. Satu mutan berpatroli; bersembunyi di ceruk saat ia mendekat. Terlihat = kembali ke titik cek (tanpa HP).
#   3. Ventilasi (lompat ganda). Dari jendela: puluhan mutan memanjat tiang tambat. AKSA (persis naskah).
#   4. Mutan menerjang: [Shift] Menghindar (waktu melambat) -> Aksa berguling. Aron menembak, mutan terjungkal.
#      ARON / AKSA / ARON.
#   5. Gelombang kedua: Aron menarik Aksa ke ceruk; mutan lewat. Dialog panjang Aron-Aksa (persis naskah).
#   6. Berlari; pintu pembatas besi jatuh memisahkan Aron. ARON / AKSA / ARON. -> pintu Sayap Artefak terbuka (Adegan 5).
extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"

const Ceruk = preload("res://Bab0_Prolog/Umum_Prolog/ceruk.gd")
const BUNYI_RAUNG := preload("res://SFX/UI/glitch_01.wav")
const BUNYI_PINTU_BESI := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_CLANG := preload("res://SFX/Environment/metal_clang_01.wav")
const TEX_MUTAN := preload("res://Assets/Enemy/Wayang/Robot-Wayang.png")

@export var tujuan_artefak := "Lari ke Sayap Artefak"              # BUKAN dari naskah (teks HUD)
@export var x_patroli := Vector2(1790.0, 2250.0)
@export var x_aman_patroli := 2300.0                            # lewat dari sini = sudah di atas reruntuhan

@onready var koridor: Node2D = get_node("../Koridor")
@onready var aron: Node2D = get_node("../Koridor/Aron")

var tahap := 0          # 0 awal, 1 patroli, 2 ventilasi, 3 bersama Aron, 4 terpisah, 5 selesai
var _kaca_dilihat := false
var _jendela_dilihat := false
var _patroli_mulai := false
var _tertangkap := false
var _aron_ikut := false
var _aron_jalan_t := 0.0        # jeda kecil: jangan kedip "jalan"/"diam" tiap frame saat menyusul
var _pemanjat: Array[Sprite2D] = []

func _ready() -> void:
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_dasar()
	koridor.get_node("PemicuKaca").body_entered.connect(_kaca)
	koridor.get_node("PemicuPatroli").body_entered.connect(_patroli)
	koridor.get_node("PemicuJendela").body_entered.connect(_jendela)
	koridor.get_node("PemicuTerjang").body_entered.connect(_terjang)
	koridor.get_node("PemicuPembatas").body_entered.connect(_pembatas)
	koridor.get_node("PemicuArtefak").body_entered.connect(_ke_artefak)
	var mk = koridor.get_node("MutanKaca")
	mk.pincang = true
	mk.hadap(-1.0)
	var mp = koridor.get_node("MutanPatroli")
	mp.x_kiri = x_patroli.x
	mp.x_kanan = x_patroli.y
	mp.hadap(-1.0)
	var mt = koridor.get_node("MutanTerjang")
	mt.hadap(-1.0)
	(koridor.get_node("CerukAron") as Node).aktif = false
	_buat_pemanjat()

func _pemain_ok(b: Node) -> bool:
	return b == _pemain

func _process(delta: float) -> void:
	_gerak_pemanjat(delta)
	if _pemain == null:
		return
	# 2. patroli: terlihat mutan = kembali ke titik cek
	if tahap == 1 and not _tertangkap:
		var mp = koridor.get_node("MutanPatroli")
		if _kaki().x >= x_aman_patroli and _kaki().y < 600.0:
			tahap = 2
			mp.aktif = false
			_tutup_petunjuk()
		elif mp.melihat(_kaki(), Ceruk.ada_yang_bersembunyi(get_tree())):
			_ketahuan(mp)
	# 6. Aron menyusul di belakang Aksa sampai pintu pembatas jatuh
	if _aron_ikut and is_instance_valid(aron):
		var tujuan := _kaki().x - 64.0
		var dx := tujuan - aron.global_position.x
		if absf(dx) > 6.0:
			aron.hadap(signf(dx))
			var langkah := _langkah_aron(signf(dx) * minf(absf(dx), 210.0 * delta))
			aron.global_position.x += langkah
			_aron_jalan_t = 0.12 if langkah != 0.0 else maxf(_aron_jalan_t - delta, 0.0)
		else:
			_aron_jalan_t = maxf(_aron_jalan_t - delta, 0.0)
		# ganti animasi hanya saat status berubah (play tiap frame = animasi jalan selalu ter-reset)
		var anim := "jalan" if _aron_jalan_t > 0.0 else "diam"
		if aron.sprite.animation != anim:
			aron.sprite.play(anim)

## Aron tidak bisa melompat: langkahnya dipotong bila badan akan menabrak dinding.
func _langkah_aron(langkah: float) -> float:
	var bentuk := RectangleShape2D.new()
	bentuk.size = Vector2(24.0, 56.0)                  # badan Aron (sel sprite 64 px), kaki di dasar
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = bentuk
	q.transform = Transform2D(0.0, aron.global_position + Vector2(langkah, -32.0))
	q.collision_mask = 1
	q.exclude = [_pemain.get_rid()]
	return 0.0 if not get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty() else langkah

# ------------------------------------------------------------------ 1. mutan pincang di balik kaca retak
func _kaca(b: Node) -> void:
	if not _pemain_ok(b) or _kaca_dilihat:
		return
	_kaca_dilihat = true
	var mk = koridor.get_node("MutanKaca")
	mk.jalan_ke(1530.0, 22.0)
	await Percakapan.putar(self, ["AKSA|Makhluk apa itu...?"])            # (berbisik)
	await _tunggu(3.0)
	mk.padam(1.5)

# ------------------------------------------------------------------ 2. patroli + ceruk
func _patroli(b: Node) -> void:
	if not _pemain_ok(b) or _patroli_mulai:
		return
	_patroli_mulai = true
	tahap = 1
	var mp = koridor.get_node("MutanPatroli")
	mp.aktif = true
	# naskah: "[S] Jongkok" -> disesuaikan: bersembunyi di ceruk
	_petunjuk("Dekati ceruk lalu tekan %s untuk bersembunyi saat mutan mendekat" % PengaturanInput.teks("interaksi"), false)

func _ketahuan(mp) -> void:
	_tertangkap = true
	_pemain.terkunci = true
	mp.aktif = false
	mp.raung()
	PetunjukLayar.spanduk(self, "MUTAN MELIHATMU", 1.2)            # BUKAN dari naskah
	await _tunggu(0.9)
	await _akar.kembalikan_pemain(koridor.get_node("TitikCek").global_position)
	mp.global_position.x = x_patroli.y
	mp.hadap(-1.0)
	mp.aktif = true
	_pemain.terkunci = false
	_tertangkap = false

# ------------------------------------------------------------------ 3. ventilasi: jendela ke tiang tambat
func _buat_pemanjat() -> void:
	var wadah := koridor.get_node("JendelaLuar/PemanjatTiang")
	var at := AtlasTexture.new()                 # lembar 4 frame 64x64: pakai frame pertama
	at.atlas = TEX_MUTAN
	at.region = Rect2(0, 0, 64, 64)
	for i in 7:
		var s := Sprite2D.new()
		s.texture = at
		s.scale = Vector2(0.28, 0.28)
		s.modulate = Color(0.05, 0.06, 0.08)
		s.position = Vector2(104.0 + (i % 3) * 14.0, 90.0 - i * 16.0)
		s.rotation = -0.25 if i % 2 == 0 else 0.2
		wadah.add_child(s)
		_pemanjat.append(s)

func _gerak_pemanjat(delta: float) -> void:
	for i in _pemanjat.size():
		var s := _pemanjat[i]
		s.position.y -= (7.0 + (i % 3) * 2.0) * delta
		if s.position.y < -12.0:
			s.position.y = 92.0

func _jendela(b: Node) -> void:
	if not _pemain_ok(b) or _jendela_dilihat:
		return
	_jendela_dilihat = true
	await Percakapan.putar(self, ["AKSA|Mereka tidak menuju gerbang kota. Tidak juga reaktor. Mereka naik ke sini."])

# ------------------------------------------------------------------ 4. mutan menerjang -> menghindar -> Aron
func _terjang(b: Node) -> void:
	if not _pemain_ok(b) or tahap >= 3:
		return
	tahap = 3
	_pemain.terkunci = true
	_pemain.velocity = Vector2.ZERO
	_hadapkan(true)
	var mt = koridor.get_node("MutanTerjang")
	mt.raung()
	await _tunggu(0.5)
	# prompt [Shift] Menghindar (naskah) - waktu melambat sampai pemain menekan Shift
	Engine.time_scale = 0.25
	mt.terjang(110.0, 0.8)
	_petunjuk("%s Menghindar" % PengaturanInput.teks("dash"))
	_pemain.terkunci = false
	_pemain.boleh_menghindar = true
	await _pemain.menghindar_dimulai
	Engine.time_scale = 1.0
	_tutup_petunjuk()
	_pemain.terkunci = true
	# Aksa terguling ke samping
	await _berguling_ke(_kaki().x - 70.0)
	_hadapkan(true)
	# tembakan energi: mutan terjungkal. Aron berlari dari ujung koridor
	aron.visible = true
	aron.global_position.x = 3560.0
	aron.hadap(-1.0)
	await _tunggu(0.2)
	aron.tembak(mt.global_position + Vector2(0, -36))
	mt.terjungkal()
	await _tunggu(0.6)
	await aron.jalan_ke(_kaki().x + 60.0, 200.0)
	aron.hadap(-1.0)
	await Percakapan.putar(self, [
		"ARON|Aksa! Kau terluka?",
		"AKSA|Tidak. Aron, apa yang—",
		"ARON|Nanti. Ikut aku. Cepat!",
	], {"ARON": aron})
	await _gelombang_kedua()

# ------------------------------------------------------------------ 5. gelombang kedua: bersembunyi bersama Aron
func _gelombang_kedua() -> void:
	var ceruk := koridor.get_node("CerukAron")
	# Aron menarik Aksa ke ceruk dinding
	aron.jalan_ke(ceruk.global_position.x + 16.0, 180.0)
	await _jalan_ke(ceruk.global_position.x - 10.0, 160.0)
	_hadapkan(true)
	var aksa := _pemain.get_node("Aksa") as CanvasItem
	aksa.z_index = -1                       # di relung: gelombang mutan pas lewat di depan
	create_tween().tween_property(aksa, "modulate", Color(0.4, 0.4, 0.48), 0.2)
	create_tween().tween_property(aron, "modulate", Color(0.6, 0.6, 0.7), 0.2)
	aron.hadap(1.0)
	# gelombang mutan lewat tanpa menoleh (dari ujung koridor ke belakang)
	var gel: Array = koridor.get_node("Gelombang").get_children()
	for i in gel.size():
		var m = gel[i]
		m.visible = true
		m.modulate.a = 1.0
		m.global_position.x = 4060.0 + i * 70.0
		m.hadap(-1.0)
		_lewat(m, 2900.0, 70.0 + i * 6.0)
	_bunyi(BUNYI_RAUNG, -12.0)
	await Percakapan.putar(self, [
		"AKSA|Mereka mengincar sektor ini. Mengincarku.",
		"ARON|Kau memperhatikan. Bagus.",
		"AKSA|Kenapa?",
		"ARON|Karena sesuatu di bawah sana memanggilmu. Dan mereka mengikuti panggilannya.",
		"AKSA|Aku mendengarnya. Tadi, di ruang kapsul. Suara itu memanggilku \"Subjek 07\".",
	], {"ARON": aron})
	# Aron menegang; genggamannya pada senapan mengeras
	await _tunggu(0.6)
	await Percakapan.putar(self, [
		"ARON|...Dia bicara padamu.",
		"AKSA|Kau pernah mendengarnya?",
		"ARON|Tujuh belas tahun lalu. Di tempat kau ditemukan.",
		"AKSA|Setiap kali kutanya, kau bilang \"nanti\". Ini \"nanti\"-nya?",
		"ARON|Ini \"nanti\"-nya.",
	], {"ARON": aron})
	# mutan terakhir menjauh; Aron merendahkan suara
	await Percakapan.putar(self, [
		"ARON|Tiga puluh orang turun dari Saranjana. Enam sampai di dasar dunia. Satu yang pulang.",
		"AKSA|Kau.",
		"ARON|Aku, dan seorang bayi di dadaku.",
		"AKSA|...Aku.",
		"ARON|Kau tertidur di dalam kapsul. Satu dari tujuh. Enam lainnya sudah lama jadi debu.",
		"AKSA|Kenapa hanya aku?",
		"ARON|Aku tidak tahu. Yang kutahu, sesuatu yang menjaga tempat itu membantai timku ketika mereka memisahkanmu darinya. Lalu ia membiarkan kita pergi. Setiap malam aku masih bertanya kenapa.",
		"AKSA|Dr. Sagara tahu semua ini?",
		"ARON|Dr. Sagara yang memerintahkan mereka mengambilmu.",
	], {"ARON": aron})
	# Aksa terdiam; guncangan lagi, debu berjatuhan
	_akar.ledakan_jauh(-8.0, 5.0)
	await _tunggu(1.0)
	await Percakapan.putar(self, [
		"AKSA|Dia mengajariku membaca. Dia pernah bilang aku seperti...",
		"ARON|Mungkin dia memang menganggapmu begitu. Itu tidak menghentikannya menulis Prosedur Penyelarasan.",
		"AKSA|Apa sebenarnya prosedur itu?",
		"ARON|Reaktor Saranjana sekarat. Jaringan purba yang menopangnya tidak lagi stabil. Mereka ingin menyambungkan seseorang yang bisa \"berbicara\" langsung dengan jaringan itu. Seseorang itu kau.",
		"AKSA|Menyambungku ke reaktor.",
		"ARON|Sampai fajar, lalu seterusnya. Sebelum kau ada dua relawan. Keduanya tidak pernah bangun lagi.",
		"AKSA|...Sejak kapan kau tahu?",
		"ARON|Dua hari. Aku sedang mencari cara membawamu keluar. Lalu mutan-mutan itu datang lebih dulu.",
		"ARON|Selama sembilan belas tahun aku mengira aku menyelamatkanmu. Ternyata aku hanya memindahkanmu dari satu sangkar ke sangkar lain.",
		"AKSA|Kau tetap di sampingku selama itu.",
		"ARON|Itu tidak membuat sangkarnya jadi rumah, Nak.",
	], {"ARON": aron})
	# raungan mendekat; Aron berdiri, siaga
	_bunyi(BUNYI_RAUNG, -6.0)
	aksa.z_index = 0
	create_tween().tween_property(aksa, "modulate", Color.WHITE, 0.2)
	create_tween().tween_property(aron, "modulate", Color.WHITE, 0.2)
	await aron.jalan_ke(ceruk.global_position.x + 40.0, 120.0)
	aron.hadap(-1.0)
	await Percakapan.putar(self, [
		"ARON|Dengar. Lorong utama sudah runtuh. Satu-satunya jalan ke Dek Tambat-9 lewat Ruang Artefak. Dari sana ada lift kargo ke permukaan.",
		"AKSA|Permukaan? Aku belum pernah keluar dari sektor ini, Aron.",
		"ARON|Aku tahu.",
		"AKSA|Dan di bawah sana?",
		"ARON|Jawaban. Dan hal-hal yang jauh lebih buruk dari mutan.",
		"ARON|Ayo.",
	], {"ARON": aron})
	# mereka berlari (pemain memegang kendali, Aron menyusul di belakang)
	tahap = 4
	_aron_ikut = true
	_pemain.terkunci = false
	_atur_tujuan(tujuan_artefak)

func _lewat(m, x_akhir: float, v: float) -> void:
	await m.jalan_ke(x_akhir, v)
	m.padam(0.8)

# ------------------------------------------------------------------ 6. pintu pembatas besi jatuh
func _pembatas(b: Node) -> void:
	if not _pemain_ok(b) or tahap != 4:
		return
	tahap = 5
	_aron_ikut = false
	_pemain.terkunci = true
	_pemain.velocity = Vector2.ZERO
	var pintu := koridor.get_node("PintuPembatas")
	if aron.global_position.x > pintu.global_position.x - 40.0:
		aron.global_position.x = pintu.global_position.x - 60.0
	aron.sprite.play("diam")
	# pintu pembatas besi jatuh
	var daun := pintu.get_node("Daun") as Node2D
	var pita := pintu.get_node("Pita") as Node2D
	daun.position.y -= 224.0
	pita.position.y -= 224.0
	_bunyi(BUNYI_PINTU_BESI, -2.0)
	var tw := create_tween().set_parallel()
	tw.tween_property(daun, "position:y", daun.position.y + 224.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(pita, "position:y", pita.position.y + 224.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	(pintu.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", false)
	_bunyi(BUNYI_CLANG, -2.0)
	_guncang(6.0)
	# gerombolan mutan menerjang dari belakang Aron
	var gel: Array = koridor.get_node("Gelombang").get_children()
	for i in gel.size():
		var m = gel[i]
		m.visible = true
		m.modulate.a = 1.0
		m.global_position.x = 3150.0 - i * 60.0
		m.hadap(1.0)
		m.jalan_ke(3480.0 - i * 40.0, 90.0)
	_hadapkan(false)
	aron.hadap(-1.0)
	await _tunggu(0.4)
	await Percakapan.putar(self, [
		"ARON|AKSA! Terus lewat Ruang Artefak! Aku buka jalur dari sisi lain! Temui aku di Dek Tambat-9!",
		"AKSA|Aron!",
		"ARON|Aku tidak ke mana-mana! Jalan!",         # (dari balik pintu)
	], {"ARON": aron})
	aron.tembak(Vector2(3420.0, 600.0))
	_pemain.terkunci = false
	_atur_tujuan(tujuan_artefak)

# ------------------------------------------------------------------ pintu Sayap Artefak terbuka -> Adegan 5
func _ke_artefak(b: Node) -> void:
	if not _pemain_ok(b) or tahap != 5:
		return
	tahap = 6
	var pintu := koridor.get_node("PintuArtefak")
	var daun := pintu.get_node("Daun") as Sprite2D
	_bunyi(preload("res://SFX/Interaction/door_open_02.wav"), -6.0)
	var tw := create_tween()
	tw.tween_property(daun, "position:y", daun.position.y - 92.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(daun, "modulate:a", 0.0, 0.6).set_delay(0.25)
	(pintu.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
