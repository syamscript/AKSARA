# PROLOG - ADEGAN 3: KAPSUL OBSERVASI  (gameplay, Sektor 07, Saranjana, tahun 3187)
# Naskah: Prolog Adegan 3. Urutan:
#   1. Gelap, detak jantung makin cepat. Mata Aksa terbuka; tutup kapsul terbuka berdesis. Lampu darurat merah,
#      guncangan & ledakan jauh. Kendali ke pemain: tutorial [A/D] Bergerak. AKSA (bergumam).
#   2. Interkom: SAGARA (interkom) / AKSA (dialog persis naskah). Panel pintu: TERKUNCI.
#   3. (opsional) Kaca observasi [E]: monolog AKSA, kamera pengawas mengikuti, panel SUBJEK 07, lalu ledakan.
#   4. (opsional) Terminal [E]: LOG SEKTOR 07 (teks persis naskah).
#   5. Panel pintu [E]: daya cadangan putus -> Aksa menempelkan telapak -> aksara emas menjalar (Resonansi pertama),
#      lampu berkedip serempak, panel biru, pintu terbuka. AKSA / SUARA "Subjek 07. Akhirnya." / AKSA. Raungan jauh.
extends "res://Bab0_Prolog/Umum_Prolog/adegan_prolog.gd"

const BUNYI_DETAK := preload("res://SFX/UI/countdown_tick.wav")
const BUNYI_DESIS := preload("res://SFX/Interaction/door_open_01.wav")
const BUNYI_INTERKOM := preload("res://SFX/Interaction/terminal_beep_01.wav")
const BUNYI_TERKUNCI := preload("res://SFX/UI/error_01.wav")
const BUNYI_RESONANSI := preload("res://SFX/Resonansi/resonance_activate.wav")
const BUNYI_PINTU := preload("res://SFX/Interaction/door_open_02.wav")
const BUNYI_BISIK := preload("res://SFX/UI/glitch_02.wav")
const BUNYI_MOTOR := preload("res://SFX/Interaction/scanner_sweep.wav")
const BUNYI_RAUNG := preload("res://SFX/UI/glitch_01.wav")

@export var tujuan_awal := "Keluar dari ruang observasi"         # BUKAN dari naskah (teks HUD)
@export var tujuan_keluar := "Cari jalan keluar dari Sektor 07"   # BUKAN dari naskah (teks HUD)

@export var kaki_dalam_kapsul := Vector2(150.0, 582.0)   # lantai tabung kapsul (kapsul_aktif.png skala 1,5, dasar kaca y 84)
@export var kaki_luar_kapsul := Vector2(196.0, 640.0)    # Aksa melangkah turun ke lantai ruangan

@onready var kamar: Node2D = get_node("../Kamar")

var kendali := false
var pintu_terbuka := false
var kaca_selesai := false
var _sibuk := false

func _ready() -> void:
	_siapkan.call_deferred()

func _siapkan() -> void:
	_siapkan_dasar()
	_gambar_goresan()
	kamar.get_node("ObjekKaca").dipakai.connect(_kaca)
	kamar.get_node("Terminal").dipakai.connect(_terminal)
	kamar.get_node("ObjekPanel").dipakai.connect(_panel)
	var term := kamar.get_node("Terminal")
	term.set_meta("kepala", Vector2(0, -110))
	term.set_meta("warna", Color(0.6, 1.0, 0.85))
	term.set_meta("gaya", "mengambang")
	if _akar.putar_sinematik:
		_pembuka()
	else:
		kamar.get_node("TutupKapsul").position.y = -60.0
		(kamar.get_node("TutupKapsul") as CanvasItem).modulate.a = 0.0
		_pemain.global_position = kaki_luar_kapsul - Vector2(70, 142)
		kendali = true
		_atur_tujuan(tujuan_awal)

# ------------------------------------------------------------------ 1-2. bangun + interkom
func _pembuka() -> void:
	_pemain.terkunci = true
	var sin = _sinematik()
	sin.langsung_hitam()
	sin.boleh_lewati = false
	var tutup := kamar.get_node("TutupKapsul") as Polygon2D
	tutup.z_index = 6
	# Aksa berdiri di dalam tabung kapsul, di balik kaca (fisika dimatikan supaya tidak jatuh ke lantai ruangan)
	_pemain.set_physics_process(false)
	_pemain.velocity = Vector2.ZERO
	_pemain.global_position = kaki_dalam_kapsul - Vector2(70, 142)
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	_pemain.facing = "kanan"
	aksa.flip_h = false
	aksa.play("idle")
	# detak jantung yang makin cepat (bunyi detak diturunkan nadanya)
	var jeda := 0.9
	for i in 9:
		_bunyi_nada(BUNYI_DETAK, -8.0, 0.45)
		await _tunggu(0.16)
		_bunyi_nada(BUNYI_DETAK, -12.0, 0.4)
		await _tunggu(jeda)
		jeda = maxf(0.28, jeda * 0.8)
	_akar.lagu_ke(-16.0, 4.0)
	await sin.pudar(true, 1.2)
	# mata terbuka; tutup kapsul terbuka berdesis
	_bunyi(BUNYI_DESIS, -6.0)
	var tw := create_tween()
	tw.tween_property(tutup, "position:y", -60.0, 0.9).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(tutup, "modulate:a", 0.0, 0.9)      # kaca masuk ke kepala kapsul (tidak menggantung di atas)
	await tw.finished
	tutup.z_index = -1
	_akar.ledakan_jauh(-6.0, 5.0)
	await _tunggu(0.6)
	await _turun_dari_kapsul()
	await _jalan_ke(210.0, 70.0)
	await Percakapan.putar(self, ["AKSA|Ini bukan jadwal bangunku."])      # (bergumam)
	await _tunggu(0.4)
	# interkom menyala
	_bunyi(BUNYI_INTERKOM, -6.0)
	var lampu := kamar.get_node("Interkom/Lampu") as ColorRect
	lampu.color = Color(1.0, 0.8, 0.2)
	await Percakapan.putar(self, [
		"SAGARA (interkom)|Subjek 07, tetap di ruanganmu. Ulangi, jangan tinggalkan ruangan.",
		"AKSA|.....",
		"SAGARA (interkom)|Gangguan di tiang tambat bawah. Keamanan sedang menanganinya. Tim penjemput akan membawamu ke ruang prosedur.",
		"AKSA|Prosedur? Jadwalnya baru besok pagi.",
		"SAGARA (interkom)|...Jadwalnya dimajukan.",
		"AKSA|Dimajukan kenapa? Apa kalian memang selalu berbuat seenaknya?",
		"SAGARA (interkom)|Tetap di tempatmu, Aksa. Tolong.",
	], {"SAGARA (interkom)": kamar.get_node("Interkom")})
	# interkom putus; panel pintu berkedip merah: TERKUNCI
	lampu.color = Color(0.2, 0.22, 0.24)
	_bunyi(BUNYI_TERKUNCI, -10.0)
	var panel := kamar.get_node("PanelPintu/Layar") as ColorRect
	var tw2 := create_tween().set_loops(3)
	tw2.tween_property(panel, "modulate:a", 0.2, 0.15)
	tw2.tween_property(panel, "modulate:a", 1.0, 0.15)
	_pemain.terkunci = false
	kendali = true
	_atur_tujuan(tujuan_awal)

## Aksa melangkah keluar dari tabung kapsul: lengkung pendek turun ke lantai ruangan, lalu fisika aktif lagi.
func _turun_dari_kapsul() -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	if aksa.sprite_frames.has_animation("lompat"):
		aksa.play("lompat")
	var p0 := _pemain.global_position
	var p1 := kaki_luar_kapsul - Vector2(70, 142)
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var p := p0.lerp(p1, t)
		p.y -= sin(t * PI) * 14.0
		_pemain.global_position = p, 0.0, 1.0, 0.45)
	await tw.finished
	_bunyi(preload("res://SFX/Player/jump_01.wav"), -12.0)
	aksa.play("idle")
	_pemain.velocity = Vector2.ZERO
	_pemain.set_physics_process(true)

# ------------------------------------------------------------------ 3. kaca observasi (opsional)
func _kaca() -> void:
	if _sibuk or pintu_terbuka:
		kamar.get_node("ObjekKaca").reset()
		return
	_sibuk = true
	_pemain.terkunci = true
	await _jalan_ke(630.0, 90.0)
	_hadapkan(true)
	await Percakapan.putar(self, ["AKSA|Bangun. Diuji. Diberi makan. Tidur. Besok diulang. Mereka menyebutnya hidup."])   # (lirih)
	# kamera pengawas mengikuti gerak Aksa (bunyi motor halus)
	_bunyi(BUNYI_MOTOR, -16.0)
	var kam := kamar.get_node("KameraPengawas") as Node2D
	create_tween().tween_property(kam, "rotation", -0.5, 0.8).set_trans(Tween.TRANS_SINE)
	await Percakapan.putar(self, ["AKSA|Aku bahkan tak pernah memilih kapan harus bangun, apa yang boleh kulihat, atau ke mana aku boleh pergi."])
	# tatapan jatuh pada tulisan SUBJEK 07
	var id_ := kamar.get_node("TeksID") as CanvasItem
	var tw := create_tween().set_loops(2)
	tw.tween_property(id_, "modulate:a", 0.3, 0.25)
	tw.tween_property(id_, "modulate:a", 1.0, 0.25)
	await _tunggu(1.2)
	await Percakapan.putar(self, ["AKSA|Aku muak jadi bagian dari sistem ini. Mereka menyusun hidupku, lalu menyebutnya demi kebaikanku."])   # (menahan marah)
	await _tunggu(0.5)
	await Percakapan.putar(self, ["AKSA|Aku cuma ingin ada satu hal dalam hidupku yang benar-benar kupilih sendiri."])   # (hampir berbisik)
	# ledakan dari luar mengguncang kaca; Aksa menoleh ke pintu
	_akar.ledakan_jauh(-2.0, 7.0)
	var kaca := kamar.get_node("Kaca") as ColorRect
	var tw3 := create_tween()
	tw3.tween_property(kaca, "color:a", 0.35, 0.05)
	tw3.tween_property(kaca, "color:a", 0.14, 0.4)
	await _tunggu(0.5)
	_hadapkan(true)
	kaca_selesai = true
	_pemain.terkunci = false
	_sibuk = false

# ------------------------------------------------------------------ 4. terminal (opsional)
func _terminal() -> void:
	if _sibuk:
		kamar.get_node("Terminal").reset()
		return
	_sibuk = true
	_bunyi(BUNYI_INTERKOM, -8.0)
	var term := kamar.get_node("Terminal")
	await Percakapan.putar(self, [
		"LOG SEKTOR 07|LOG SEKTOR 07, HARI KE-6.940. Subjek 07 stabil. 212 artefak diuji, tidak ada respons. Prosedur Penyelarasan dijadwalkan fajar. Dr. S.",
		"LOG SEKTOR 07|Aron bertanya lagi apakah Aksa boleh melihat langit. Kujawab: belum. Aku tidak berani menjawab: tidak akan pernah.",
	], {"LOG SEKTOR 07": term})
	_sibuk = false

# ------------------------------------------------------------------ 5. panel pintu: Resonansi pertama
func _panel() -> void:
	if _sibuk or pintu_terbuka:
		kamar.get_node("ObjekPanel").reset()
		return
	_sibuk = true
	_pemain.terkunci = true
	kendali = false
	await _jalan_ke(1012.0, 90.0)
	_hadapkan(true)
	_bunyi(BUNYI_TERKUNCI, -12.0)                            # panel mati: daya cadangan terputus
	var layar := kamar.get_node("PanelPintu/Layar") as ColorRect
	layar.color = Color(0.08, 0.08, 0.1)
	await _tunggu(0.8)
	# telapak di panel: aksara emas menjalar dari telapak ke lengan
	_bunyi(BUNYI_RESONANSI, -4.0)
	var efek := _resonansi_lengan(0.0)
	await _tunggu(0.9)
	# lampu ruangan berkedip serempak
	var lampu: Array = kamar.find_children("*", "PointLight2D", true, false)
	for i in 3:
		for l in lampu:
			(l as PointLight2D).visible = false
		await _tunggu(0.08)
		for l in lampu:
			(l as PointLight2D).visible = true
		await _tunggu(0.1)
	layar.color = Color(0.3, 0.6, 1.0)
	(kamar.get_node("PanelPintu/Label") as Label).text = "TERBUKA"
	(kamar.get_node("PanelPintu/Label") as Label).add_theme_color_override("font_color", Color(0.5, 0.85, 1.0))
	await _buka_pintu()
	await Percakapan.putar(self, ["AKSA|Apa yang barusan kulakukan?"])     # (menatap tangannya)
	create_tween().tween_property(efek, "modulate:a", 0.0, 0.8)
	# bisikan dari dinding, bukan dari interkom
	_bunyi_nada(BUNYI_BISIK, -10.0, 0.55)
	var gelap := _akar.get_node("Gelap") as CanvasModulate
	var warna_asal := gelap.color
	create_tween().tween_property(gelap, "color", Color(0.35, 0.45, 0.6), 0.5)
	await Percakapan.putar(self, ["SUARA|Subjek 07. Akhirnya."], {"SUARA": kamar.get_node("TitikSuara")})
	# Aksa membeku; lampu kembali merah; bisikan lenyap
	create_tween().tween_property(gelap, "color", warna_asal, 0.3)
	await _tunggu(0.6)
	await Percakapan.putar(self, ["AKSA|Siapa di sana? ...Siapa?"])        # (berbisik)
	await _tunggu(1.0)
	_bunyi_nada(BUNYI_RAUNG, -8.0, 0.4)                     # raungan makhluk menggema jauh di dalam kota
	_akar.ledakan_jauh(-12.0, 3.0)
	efek.queue_free()
	pintu_terbuka = true
	_pemain.terkunci = false
	_sibuk = false
	_atur_tujuan(tujuan_keluar)

func _buka_pintu() -> void:
	var pintu := kamar.get_node("Pintu")
	var daun := pintu.get_node("Daun") as Sprite2D
	_bunyi(BUNYI_PINTU, -4.0)
	var tw := create_tween()
	tw.tween_property(daun, "position:y", daun.position.y - 92.0, 0.7).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(daun, "modulate:a", 0.0, 0.7).set_delay(0.3)
	(pintu.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
	await tw.finished

# ------------------------------------------------------------------ pembantu
func _bunyi_nada(s: AudioStream, db: float, nada: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = nada
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

## Goresan kecil di dinding dekat ranjang yang menghitung hari; beberapa saling tindih (BENTUK SEDERHANA).
func _gambar_goresan() -> void:
	var g := kamar.get_node("Goresan") as Node2D
	var acak := RandomNumberGenerator.new()
	acak.seed = 7
	for baris in 4:
		for k in 6:
			var x0 := k * 10.0 + baris * 1.5
			var y0 := baris * 14.0
			for j in 4:
				var l := Line2D.new()
				l.width = 1.0
				l.default_color = Color(0.85, 0.85, 0.8, 0.55)
				l.points = PackedVector2Array([Vector2(x0 + j * 2.0, y0), Vector2(x0 + j * 2.0 + acak.randf_range(-0.6, 0.6), y0 + 9.0)])
				g.add_child(l)
			var c := Line2D.new()
			c.width = 1.0
			c.default_color = Color(0.85, 0.85, 0.8, 0.55)
			c.points = PackedVector2Array([Vector2(x0 - 1.0, y0 + 7.0), Vector2(x0 + 8.0, y0 + 2.0)])
			g.add_child(c)
	# hitungan yang saling tindih (pernah kehilangan hitungan)
	for j in 5:
		var l := Line2D.new()
		l.width = 1.0
		l.default_color = Color(0.85, 0.85, 0.8, 0.45)
		l.points = PackedVector2Array([Vector2(14.0 + j * 3.0, 20.0), Vector2(18.0 + j * 3.0, 31.0)])
		g.add_child(l)
