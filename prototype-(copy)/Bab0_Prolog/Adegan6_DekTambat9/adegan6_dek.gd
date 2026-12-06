# PROLOG - ADEGAN 6: DEK TAMBAT-9  (gameplay lalu sinematik, tepi Saranjana, fajar 3187) - tanpa pertarungan.
# Naskah: Prolog Adegan 6. Urutan:
#   1. Dek terbuka ke langit fajar & lautan awan, lift kargo di tiang tambat. Aksa berhenti: pertama kali melihat langit.
#      AKSA / NARA.
#   2. Aksa berjalan ke tengah dek; kontrol dikunci saat langkah bot terdengar. Dr. Sagara + empat penjaga (siluet
#      sementara) muncul dari pintu dek. SAGARA / AKSA (persis naskah).
#   3. Aron & Alya muncul dari lorong samping, senapan Aron terarah pada penjaga. ARON / SAGARA / ALYA / SAGARA / ARON.
#   4. Mutan memanjat naik ke dek; penjaga panik, tembakan, dek berguncang. SAGARA / ARON / AKSA / ALYA.
#   5. Aron memasangkan gelang komunikasi berukir lima nama ke lengan Aksa; Nara menyatu dengan gelang, muncul
#      di atas pergelangan: "Perangkat Komunikasi diperoleh." Dialog perpisahan (persis naskah).
#   6. Aron menarik tuas; pintu lift menutup. Aron berbalik menghadapi mutan; Sagara berlari ke tepi, tatapan bertemu,
#      Sagara mengucapkan sesuatu tanpa suara; tembakan, kilatan; pintu lift tertutup rapat. AKSA "ARON!"
#   -> Adegan 7 (Turun): node Adegan7 (Adegan7_Turun/adegan7_turun.gd).
extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"

const ALYA := preload("res://Umum/Alya/alya_pendamping.tscn")
const BUNYI_LANGKAH := [preload("res://SFX/Player/footstep_metal_01.wav"), preload("res://SFX/Player/footstep_metal_03.wav")]
const BUNYI_RAUNG := preload("res://SFX/UI/glitch_01.wav")
const BUNYI_GELANG := preload("res://SFX/Interaction/nara_comm_open.wav")
const BUNYI_TUAS := preload("res://SFX/Environment/metal_clang_02.wav")
const BUNYI_LIFT := preload("res://SFX/Environment/blast_door.wav")

@export var tujuan_lift := "Menuju lift kargo"            # BUKAN dari naskah (teks HUD)

@onready var dek: Node2D = get_node("../Dek")
@onready var sagara: Node2D = get_node("../Dek/Sagara")
@onready var aron: Node2D = get_node("../Dek/AronDek")

var alya: CharacterBody2D
var tahap := 0           # 0 belum, 1 langit, 2 konfrontasi, 3 selesai
var _penjaga: Array = []

func _ready() -> void:
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_dasar()
	dek.get_node("PemicuDek").body_entered.connect(_langit)
	dek.get_node("PemicuTengah").body_entered.connect(_konfrontasi)
	for i in 4:
		_penjaga.append(dek.get_node("Penjaga%d" % i))

# ------------------------------------------------------------------ 1. pertama kali melihat langit
func _langit(b: Node) -> void:
	if b != _pemain or tahap > 0:
		return
	tahap = 1
	_pemain.terkunci = true
	_pemain.velocity = Vector2.ZERO
	_akar.lagu_ke(-20.0, 2.0)
	await _jalan_ke(_kaki().x + 40.0, 60.0)
	await _tunggu(1.0)
	await Percakapan.putar(self, ["AKSA|Jadi ini langit..."])          # (nyaris tak terdengar)
	await Percakapan.putar(self, ["NARA|Ya. Aku tidak tahu kenapa, tapi kurasa kau seharusnya melihatnya jauh lebih awal."])
	_akar.lagu_ke(-14.0, 3.0)
	_pemain.terkunci = false
	_atur_tujuan(tujuan_lift)

# ------------------------------------------------------------------ 2-6. konfrontasi sampai pintu lift tertutup
func _konfrontasi(b: Node) -> void:
	if b != _pemain or tahap != 1:
		return
	tahap = 2
	_pemain.terkunci = true
	_pemain.velocity = Vector2.ZERO
	# langkah bot di belakang Aksa
	for i in 4:
		_bunyi(BUNYI_LANGKAH[i % 2], -8.0)
		await _tunggu(0.28)
	_hadapkan(false)
	sagara.visible = true
	sagara.global_position.x = 5408.0
	for i in _penjaga.size():
		var p = _penjaga[i]
		p.visible = true
		p.global_position.x = 5408.0
		p.jalan_ke(5640.0 + i * 30.0, 120.0)
		await _tunggu(0.15)
	await sagara.jalan_ke(5780.0, 90.0)
	sagara.hadap(1.0)
	for p in _penjaga:
		p.hadap(1.0)
	var sumber := {"SAGARA": sagara, "ARON": aron}
	await Percakapan.putar(self, [
		"SAGARA|Aksa. Berhenti di sana.",
		"AKSA|......",
		"SAGARA|Aku tahu kau takut. Aku juga. Tapi dengarkan aku. Jaringan di bawah Saranjana sekarat. Tanpa penyelarasan, kota ini jatuh dalam tiga hari. Dua juta orang.",
		"AKSA|Mengapa aku harus peduli? Mereka semua menganggapku sebagai sebuah alat.",
		"SAGARA|Kau akan menyelamatkan mereka.",
		"AKSA|Kau bahkan tidak bertanya apakah aku mau.",
	], sumber)
	await _tunggu(0.8)                                                  # (diam sejenak)
	await Percakapan.putar(self, [
		"SAGARA|Kalau kutanya, kau akan menjawab tidak. Dan aku tidak punya pilihan untuk mendengar jawaban itu.",
		"AKSA|Sembilan belas tahun, Dokter. Anda mengajariku membaca. Anda bilang aku bagian dari tempat ini.",
		"SAGARA|Kau memang bagian dari tempat ini.",
		"AKSA|Bagian, atau komponen?",
	], sumber)
	# Sagara tidak menjawab. Aron & Alya muncul dari lorong samping; Aron berdarah di bahu, senapan terarah ke penjaga
	await _tunggu(1.0)
	aron.visible = true
	aron.hadap(-1.0)
	alya = ALYA.instantiate()
	_akar.add_child(alya)
	alya.global_position = Vector2(6140.0, 612.0)
	alya.jaga_di(Vector2(6140.0, 612.0))
	aron.jalan_ke(6000.0, 120.0)
	await _tunggu(0.8)
	aron.hadap(-1.0)
	await Percakapan.putar(self, [
		"ARON|Turunkan senjata kalian.",
		"SAGARA|Aron. Letakkan senapanmu. Kau tahu apa yang terjadi kalau penyelarasan gagal.",
		"ALYA|Penyelarasan itu akan gagal, titik hitung dan frekuensinya memang sangat cocok. Namun, itu lebih kearah satu kesatuan.",
		"SAGARA|Alya…",
		"ARON|Aku tahu apa yang terjadi kalau orang dikirim ke bawah demi \"jawaban\". Lima orang tidak pernah naik, Sagara. Aku tidak akan memberimu orang keenam.",
	], sumber)
	# raungan: mutan memanjat naik ke dek dari sisi tiang tambat; penjaga panik, tembakan, dek berguncang
	_bunyi(BUNYI_RAUNG, -2.0)
	_akar.ledakan_jauh(-6.0, 6.0)
	_mutan_naik()
	await _tunggu(1.0)
	for p in _penjaga:
		p.hadap(-1.0)
	_tembak_penjaga()
	await Percakapan.putar(self, ["SAGARA|Mundur ke pintu! Lindungi— lindungi Aksa!"], sumber)     # (terbata)
	# Aron mendorong Aksa & Alya ke arah lift
	await Percakapan.putar(self, ["ARON|Sekarang, Aksa, Alya! Naik!"], sumber)
	alya.jaga_di(Vector2(6300.0, 612.0))
	aron.jalan_ke(6160.0, 160.0)
	await _jalan_ke(6262.0, 150.0)
	_hadapkan(false)
	aron.hadap(1.0)
	await Percakapan.putar(self, ["AKSA|Aku tidak akan meninggalkanmu!", "ALYA|Ayah… tidak!"], sumber)
	# gelang komunikasi berukir lima nama
	await Percakapan.putar(self, ["ARON|Pakai ini."], sumber)
	_bunyi(BUNYI_GELANG, -6.0)
	# spanduk lima nama di gelang dihapus (keputusan tim 7 Des 2026)
	await _tunggu(2.6)
	await Percakapan.putar(self, [
		"ARON|Perangkat komunikasi tim ekspedisi. Aku mengukir lima nama itu sendiri. Mereka yang menemukanmu. Biar mereka ikut turun bersamamu.",
		"ARON|Itu cahaya dari Inti. Wulan menyerahkannya padaku. Aku tidak pernah berani menyentuhnya lagi.",   # (melihat Nara, terdiam) naskah: "Itu kristal dari Inti." (diganti keputusan tim, lihat SPEK)
		"ARON|Alya… jaga dirimu baik-baik, ayah sangat menyayangimu. Aksa aku titipkan Alya padamu.",
		"ALYA|...",                                                           # (Menangis)
		"NARA|Lima nama... akan kujaga.",                                     # (pelan)
		"ARON|Satukan cahayanya dengan gelang itu. Dia yang akan memandumu.",     # (mengangguk) naskah: "Pasang kristalnya di gelang itu." (diganti keputusan tim)
	], sumber)
	# Nara menyatu dengan gelang: muncul di atas pergelangan
	var nara = get_tree().get_first_node_in_group("nara")
	if nara:
		nara.kilat_gelang(4.0)
		nara.menyala_penuh(2.5)
	_kilat_layar(Color(0.5, 1.0, 0.95, 0.45))
	PetunjukLayar.spanduk(self, "Perangkat Komunikasi diperoleh.", 2.0)     # naskah: notifikasi
	await _tunggu(2.2)
	await Percakapan.putar(self, [
		"AKSA|Ikut aku, Aron. Kumohon.",
		"ARON|Kalau aku ikut, tak ada yang menahan mereka. Dan seseorang harus menutup pintu ini dari atas, Nak.",
		"AKSA|Aron—",
		"ARON|Dengar baik-baik. Di bawah sana, sistem itu akan memanggilmu \"Subjek 07\". Jangan jawab panggilan itu.",
		"AKSA|Lalu aku harus menjawab apa?",
		"ARON|Namamu. Nama yang kupilih, bukan yang mereka tulis. Dulu aku membawamu naik. Sekarang waktunya kau turun.",   # (tersenyum letih)
	], sumber)
	await _tutup_lift()

func _mutan_naik() -> void:
	var gel: Array = dek.get_node("MutanDek").get_children()
	for i in gel.size():
		var m = gel[i]
		m.visible = true
		m.hadap(1.0)
		var tw: Tween = m.create_tween()
		tw.tween_interval(i * 0.35)
		tw.tween_property(m, "global_position:y", 640.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void: m.jalan_ke(m.global_position.x + 50.0, 30.0))

func _tembak_penjaga() -> void:
	var gel: Array = dek.get_node("MutanDek").get_children()
	for k in 3:
		for i in _penjaga.size():
			var p = _penjaga[i]
			if is_instance_valid(p):
				p.tembak(gel[(i + k) % gel.size()].global_position + Vector2(0, -36))
			await _tunggu(0.18)
		_guncang(3.0)

func _tutup_lift() -> void:
	var lift := dek.get_node("Lift")
	# Aksa & Alya masuk lift
	alya.jaga_di(Vector2(6322.0, 612.0))       # kabin lift seukuran Bab 1 (192 px); pintu x 6208-6256, ruang berdiri x 6256-6352
	await _jalan_ke(6276.0, 120.0)
	_hadapkan(false)
	# Aron menarik tuas
	await aron.jalan_ke(6176.0, 120.0)
	var tuas := dek.get_node("Tuas") as Line2D
	_bunyi(BUNYI_TUAS, -2.0)
	tuas.points = PackedVector2Array([Vector2(0, 0), Vector2(0, -30), Vector2(-8, -38)])
	_bunyi(BUNYI_LIFT, -4.0)
	_guncang(2.0)
	# pintu pengaman menutup perlahan; Aksa menempel di kaca
	var pintu := lift.get_node("PintuLift") as Sprite2D
	# pintu turun seperti rana dari atas bukaan (ukuran tetap 2x, dulu skalanya membesar dari garis tipis)
	var tinggi := pintu.texture.get_height()
	var lebar := pintu.texture.get_width()
	pintu.centered = false
	pintu.position = Vector2(-72.0 - lebar, -48.0 - tinggi)         # sudut kiri atas bukaan (pusat lama -72,-48)
	pintu.region_enabled = true
	pintu.region_rect = Rect2(0, tinggi, lebar, 0)
	pintu.modulate.a = 1.0
	pintu.visible = true
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		pintu.region_rect = Rect2(0, tinggi - k, lebar, k), 0.0, float(tinggi), 2.6)
	# Aron berbalik menghadapi mutan; Sagara berlari ke tepi, tatapan bertemu
	aron.jalan_ke(6150.0, 140.0)
	sagara.jalan_ke(6060.0, 170.0)
	await _tunggu(1.2)
	sagara.hadap(1.0)
	aron.tembak(Vector2(5900.0, 600.0))
	await _tunggu(0.5)
	_kilat_layar()
	aron.tembak(Vector2(5860.0, 610.0))
	await tw.finished
	pintu.modulate.a = 1.0
	_bunyi(BUNYI_TUAS, -4.0)
	tahap = 3
	await Percakapan.putar(self, ["AKSA|ARON!"])
	await _tunggu(0.4)
	await get_node("../Adegan7").mainkan()                                    # Adegan 7: lift mulai turun, layar gelap, judul, Bab 1
