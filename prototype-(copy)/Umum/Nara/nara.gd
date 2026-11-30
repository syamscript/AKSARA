# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# NARA: bola asisten bermata yang melayang di belakang bahu Aksa.
# Keadaan: DIAM   (berpendar & melayang santai)
#          BICARA (denyut cahaya + suara komunikasi + gelang Aksa berkedip)
#          TEMU   (terbang sebentar ke objek interaktif baru lalu kembali)
#          BAHAYA (warna jingga-merah, merapat ke Aksa saat ada node grup "musuh" di dekatnya)
# Fitur: PINDAI (tombol Q) - gelombang pindai menandai objek interaktif di sekitar.
#        PETUNJUK BERTAHAP - bila Aksa diam lama di dekat objek yang belum selesai, Nara memberi petunjuk.
#        MISTERI - bicara_terpotong(): kalimat Nara terputus (memori terkunci).
extends Node2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const IKON = preload("res://Umum/Nara/Gambar/ikon_nara.png")
const GelombangPindai = preload("res://Umum/Nara/gelombang_pindai.gd")

enum Keadaan { DIAM, BICARA, TEMU, BAHAYA }

@export var jarak_ikut := Vector2(-24, -80)    # relatif terhadap kaki Aksa: di belakang bahu, sedikit di atas kepala
@export var kecepatan_ikut := 3.2              # lebih kecil = lebih "tertinggal" saat Aksa berlari
@export var jarak_temu := 150.0                # radius mendeteksi objek interaktif baru
@export var tampilkan_cincin := false     # cincin aksara opsional (lihat SPEK_CINCIN_NARA.md)
@export var jarak_bahaya := 220.0              # radius mendeteksi node grup "musuh"
@export var radius_pindai := 260.0
@export var jeda_pindai := 3.0
@export var tunda_petunjuk := 20.0             # detik Aksa diam sebelum Nara memberi petunjuk
@export var jarak_petunjuk := 220.0
# Cincin aksara buatan tim (lihat Decor/SPEK_CINCIN_NARA.md). Bila file ada, otomatis menggantikan cincin geometris sementara.
const CINCIN_AKSARA := "res://Umum/Nara/Gambar/cincin_aksara.png"
const CINCIN_AKSARA_NYALA := "res://Umum/Nara/Gambar/cincin_aksara_nyala.png"
const WARNA_TENANG := Color(0.35, 0.9, 0.85)
const WARNA_BAHAYA := Color(1.0, 0.45, 0.25)
var _cincin_biasa: Texture2D
var _cincin_nyala: Texture2D
var _frame_cincin := 0.0

var keadaan := Keadaan.DIAM
var _pemain: CharacterBody2D
var _arah := 1.0
var _antrian: Array = []
var _sedang_bicara := false
var _t := 0.0
var _tujuan_khusus = null
var _sudah_ditemukan := {}
var _temu_sisa := 0.0
var _titik_temu := Vector2.ZERO
var _gelang: PointLight2D
var redup := 1.0          # 0..1, dipakai puzzle Balairung: tiap Resonance Pulse meredupkan Nara
var _kedip := 0.0
var _penuh := 0.0
var _bahaya := 0.0        # 0..1 (dihaluskan)
var ada_musuh := false
var _kilat_gelang := 0.0
var _musuh_diperingatkan := {}
var _cek_bahaya_t := 0.0
var _pindai_siap := 0.0
var _diam_lama := 0.0

@onready var badan: Sprite2D = $Badan
@onready var cincin: Sprite2D = $Cincin
@onready var cahaya: PointLight2D = $Cahaya

func _ready() -> void:
	add_to_group("nara")
	top_level = true
	cincin.visible = tampilkan_cincin
	Aksi.pastikan()
	_muat_cincin_aksara()

func _muat_cincin_aksara() -> void:
	if not ResourceLoader.exists(CINCIN_AKSARA):
		return
	_cincin_biasa = load(CINCIN_AKSARA)
	if ResourceLoader.exists(CINCIN_AKSARA_NYALA):
		_cincin_nyala = load(CINCIN_AKSARA_NYALA)
	cincin.texture = _cincin_biasa
	cincin.visible = true          # cincin aksara buatan tim otomatis tampil
	# lembar 4 frame berjajar (lebar = 4 x tinggi) -> diputar sebagai animasi berputar
	cincin.hframes = 4 if _cincin_biasa.get_width() == _cincin_biasa.get_height() * 4 else 1

func _kaki_pemain() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

func _cari_pemain() -> bool:
	if _pemain and is_instance_valid(_pemain):
		return true
	var scene := get_tree().current_scene
	_pemain = scene.find_child("Player", true, false) if scene else null
	if _pemain:
		global_position = _kaki_pemain() + jarak_ikut
		_pasang_gelang()
	return _pemain != null

# Cahaya kecil di pergelangan Aksa = gelang komunikasi (storyline: Nara berbicara lewat gelang)
func _pasang_gelang() -> void:
	_gelang = PointLight2D.new()
	_gelang.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_gelang.color = Color(0.4, 0.95, 0.9)
	_gelang.texture_scale = 0.35
	_gelang.energy = 0.0
	_pemain.add_child(_gelang)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pindai"):
		pindai()

func _process(delta: float) -> void:
	_t += delta
	_pindai_siap = maxf(_pindai_siap - delta, 0.0)
	if not _cari_pemain():
		return
	if absf(_pemain.velocity.x) > 5.0:
		_arah = signf(_pemain.velocity.x)
	var kaki := _kaki_pemain()
	if _gelang:
		_gelang.global_position = kaki + Vector2(8.0 * _arah, -26.0)

	# --- bahaya: cek node grup "musuh" di sekitar (tiap 0,2 detik) ---
	_cek_bahaya_t -= delta
	if _cek_bahaya_t <= 0.0:
		_cek_bahaya_t = 0.2
		_cek_bahaya(kaki)
	var target_bahaya := 1.0 if ada_musuh else 0.0
	_bahaya = lerpf(_bahaya, target_bahaya, 0.12)

	# --- petunjuk bertahap saat Aksa diam lama ---
	if absf(_pemain.velocity.x) < 2.0 and absf(_pemain.velocity.y) < 2.0 and not _sedang_bicara and _tujuan_khusus == null:
		_diam_lama += delta
		if _diam_lama >= tunda_petunjuk:
			_diam_lama = 0.0
			_beri_petunjuk(kaki)
	else:
		_diam_lama = 0.0

	# --- tentukan tujuan ---
	var tujuan: Vector2
	if _tujuan_khusus != null:
		tujuan = _tujuan_khusus
	elif keadaan == Keadaan.TEMU:
		tujuan = _titik_temu
		_temu_sisa -= delta
		if _temu_sisa <= 0.0:
			keadaan = Keadaan.DIAM
	else:
		# melayang santai di belakang bahu; saat bahaya, merapat ke Aksa
		var santai := Vector2(sin(_t * 0.7) * 6.0, 0.0) if absf(_pemain.velocity.x) < 5.0 and _bahaya < 0.5 else Vector2.ZERO
		var jarak := jarak_ikut.lerp(Vector2(-12, -74), _bahaya)
		tujuan = kaki + Vector2(jarak.x * _arah, jarak.y) + santai
		if not _sedang_bicara and keadaan == Keadaan.DIAM:
			_cek_objek_baru(kaki)
	tujuan.y += sin(_t * (2.4 + 3.0 * _bahaya)) * 2.5
	var laju := kecepatan_ikut * (1.8 if keadaan == Keadaan.TEMU else 1.0) * (1.0 + _bahaya)
	global_position = global_position.lerp(tujuan, clampf(laju * delta, 0.0, 1.0))

	# --- tampilan per keadaan ---
	var dasar := 0.5 + 0.12 * sin(_t * 2.0)
	match keadaan:
		Keadaan.BICARA:
			dasar = 0.75 + 0.3 * absf(sin(_t * 9.0))
		Keadaan.TEMU:
			dasar = 0.95
		Keadaan.BAHAYA:
			dasar = 0.7 + 0.35 * absf(sin(_t * 7.0))
	if ada_musuh and keadaan != Keadaan.BAHAYA:
		dasar = maxf(dasar, 0.7 + 0.3 * absf(sin(_t * 7.0)))
	if _penuh > 0.0:
		_penuh -= delta
		dasar = 1.6
	cahaya.energy = lerpf(cahaya.energy, dasar * redup, 0.2)
	cahaya.color = WARNA_TENANG.lerp(WARNA_BAHAYA, _bahaya)
	if _kedip > 0.0:
		_kedip -= delta
		visible = fmod(_kedip, 0.16) > 0.07 or _kedip <= 0.0   # berkedip: memori terkunci bereaksi
	var terang := Color(1, 1, 1).lerp(Color(1.35, 1.35, 1.35), clampf((cahaya.energy - 0.5) * 1.5, 0.0, 1.0))
	badan.modulate = terang * Color(1, 1, 1).lerp(Color(1.5, 0.75, 0.6), _bahaya)
	badan.rotation = sin(_t * (1.3 + 4.0 * _bahaya)) * (0.08 + 0.06 * _bahaya)
	if cincin.visible:
		cincin.self_modulate = Color(1, 1, 1).lerp(Color(1.4, 0.6, 0.45), _bahaya)
		if _cincin_biasa:
			# cincin aksara tim: tampil lebih jelas, versi "nyala" saat bicara / menemukan sesuatu
			cincin.modulate.a = 0.75 + 0.25 * clampf(cahaya.energy - 0.5, 0.0, 1.0)
			var tex := _cincin_nyala if (_cincin_nyala and keadaan != Keadaan.DIAM) else _cincin_biasa
			if cincin.texture != tex:
				cincin.texture = tex
			if cincin.hframes > 1:
				_frame_cincin += delta * (8.0 if keadaan != Keadaan.DIAM else 4.0)
				cincin.frame = int(_frame_cincin) % cincin.hframes
		else:
			cincin.modulate.a = 0.28 + 0.25 * clampf(cahaya.energy - 0.4, 0.0, 1.0)
	if _gelang:
		_kilat_gelang = maxf(_kilat_gelang - delta * 2.2, 0.0)
		_gelang.energy = maxf(lerpf(_gelang.energy, (0.9 + 0.4 * sin(_t * 12.0)) if keadaan == Keadaan.BICARA else 0.0, 0.25), _kilat_gelang)
		_gelang.texture_scale = 0.35 + 0.15 * clampf(_kilat_gelang / 1.6, 0.0, 1.0)

# ---------------------------------------------------------------- TEMU
# Objek interaktif (grup "interaktif") yang belum pernah didatangi -> Nara terbang ke sana sebentar
func _cek_objek_baru(kaki: Vector2) -> void:
	for o in get_tree().get_nodes_in_group("interaktif"):
		if _sudah_ditemukan.has(o) or not (o is Node2D):
			continue
		var titik: Vector2 = o.global_position + (o.get_meta("titik_nara", Vector2(0, -60)) as Vector2)
		if absf(titik.x - kaki.x) < jarak_temu and absf(titik.y - kaki.y) < 140.0:
			_sudah_ditemukan[o] = true
			_titik_temu = titik
			_temu_sisa = 1.4
			keadaan = Keadaan.TEMU
			$SuaraTemu.play()
			return

# ---------------------------------------------------------------- BAHAYA
# Tim cukup memasukkan mutan / bahaya lingkungan ke grup "musuh" (add_to_group("musuh")).
func _cek_bahaya(kaki: Vector2) -> void:
	var terdekat: Node2D = null
	var jarak_min := jarak_bahaya
	for m in get_tree().get_nodes_in_group("musuh"):
		if m is Node2D and m.is_visible_in_tree():
			var d: float = (m as Node2D).global_position.distance_to(kaki)
			if d < jarak_min:
				jarak_min = d
				terdekat = m
	ada_musuh = terdekat != null
	if terdekat:
		if keadaan == Keadaan.DIAM or keadaan == Keadaan.TEMU:
			keadaan = Keadaan.BAHAYA
		if not _musuh_diperingatkan.has(terdekat):
			_musuh_diperingatkan[terdekat] = true
			bicara(terdekat.get_meta("peringatan_nara", "Hati-hati, Aksa. Ada pergerakan di dekat sini."), 2.4)
	elif keadaan == Keadaan.BAHAYA:
		keadaan = Keadaan.DIAM

# ---------------------------------------------------------------- PINDAI
## Gelombang pindai: menandai objek grup "interaktif" (dan "musuh") dalam radius.
func pindai() -> void:
	if _pindai_siap > 0.0 or _pemain == null:
		return
	_pindai_siap = jeda_pindai
	var asal := _kaki_pemain() + Vector2(0, -30)
	var g = GelombangPindai.new()
	g.radius_akhir = radius_pindai
	get_parent().add_child(g)
	g.global_position = asal
	if has_node("SuaraPindai"):
		$SuaraPindai.play()
	_penuh = 0.4
	var ketemu := 0
	for grup in ["interaktif", "musuh"]:
		for o in get_tree().get_nodes_in_group(grup):
			if o is Node2D and (o as Node2D).global_position.distance_to(asal) <= radius_pindai:
				ketemu += 1
				_tandai(o, asal, grup == "musuh")
	if ketemu == 0:
		bicara("Tidak ada yang menonjol di sekitar sini.", 2.0)

func _tandai(o: Node2D, asal: Vector2, musuh: bool) -> void:
	var tunda := o.global_position.distance_to(asal) / radius_pindai * 0.5    # ikut laju gelombang
	await (Engine.get_main_loop() as SceneTree).create_timer(tunda).timeout
	if not is_instance_valid(o):
		return
	if o.has_method("dipindai"):
		o.dipindai()
	var tanda := Label.new()
	tanda.text = "!" if musuh else "*"
	tanda.add_theme_font_size_override("font_size", 10)
	tanda.add_theme_color_override("font_color", WARNA_BAHAYA if musuh else Color(0.95, 0.82, 0.45))
	tanda.add_theme_color_override("font_outline_color", Color.BLACK)
	tanda.add_theme_constant_override("outline_size", 3)
	tanda.z_index = 70
	tanda.z_as_relative = false
	get_parent().add_child(tanda)
	tanda.global_position = o.global_position + (o.get_meta("titik_nara", Vector2(0, -60)) as Vector2) * 0.6 + Vector2(-4, -8)
	var tw := tanda.create_tween()
	tw.tween_property(tanda, "position:y", tanda.position.y - 6.0, 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(tanda, "position:y", tanda.position.y, 0.4).set_trans(Tween.TRANS_SINE)
	tw.set_loops(3)
	tw.finished.connect(tanda.queue_free)
	var kilat := o.create_tween()
	kilat.tween_property(o, "modulate", Color(1.6, 1.6, 1.6), 0.15)
	kilat.tween_property(o, "modulate", Color.WHITE, 0.5)

# ---------------------------------------------------------------- PETUNJUK BERTAHAP
# Objek memberi daftar petunjuk lewat meta "petunjuk" (Array[String]) dan boleh punya method sudah_selesai().
func _beri_petunjuk(kaki: Vector2) -> void:
	var terdekat: Node2D = null
	var jarak_min := jarak_petunjuk
	for o in get_tree().get_nodes_in_group("interaktif"):
		if not (o is Node2D) or not o.has_meta("petunjuk"):
			continue
		if o.has_method("sudah_selesai") and o.sudah_selesai():
			continue
		var d: float = absf((o as Node2D).global_position.x - kaki.x)
		if d < jarak_min and absf((o as Node2D).global_position.y - kaki.y) < 160.0:
			jarak_min = d
			terdekat = o
	if terdekat == null:
		return
	var daftar: Array = terdekat.get_meta("petunjuk")
	var ke: int = terdekat.get_meta("_petunjuk_ke", 0)
	if ke >= daftar.size():
		return
	terdekat.set_meta("_petunjuk_ke", ke + 1)
	bicara(daftar[ke], 3.0)

# ---------------------------------------------------------------- BICARA
## Antrekan kalimat. nama = "NARA" (default) atau nama lain bila Nara memutar rekaman.
func bicara(teks: String, durasi := 2.6, nama := "NARA") -> void:
	_antrian.append([nama, teks, durasi, false])
	if not _sedang_bicara:
		_putar_antrian()

## MISTERI: kalimat Nara terputus di tengah (memori terkunci). potong = 0..1 bagian kalimat yang sempat terucap.
func bicara_terpotong(teks: String, potong := 0.6) -> void:
	var n := maxi(1, int(teks.length() * potong))
	_antrian.append(["NARA", teks.substr(0, n) + "-", 1.2, true])
	if not _sedang_bicara:
		_putar_antrian()

func _putar_antrian() -> void:
	_sedang_bicara = true
	keadaan = Keadaan.BICARA
	$SuaraBuka.play()
	while _antrian.size() > 0:
		var item = _antrian.pop_front()
		var warna := Color(0.55, 0.92, 0.86) if item[0] == "NARA" else Color(0.95, 0.78, 0.42)
		var ikon: Texture2D = IKON if item[0] == "NARA" else null
		var g = Gelembung.tampil(get_parent(), global_position + Vector2(0, -20), item[0], item[1], item[2], warna, "mengambang", ikon)
		var terpotong: bool = item[3]
		while is_instance_valid(g):
			g.titik = global_position + Vector2(0, -20)
			await (Engine.get_main_loop() as SceneTree).process_frame
			if terpotong and is_instance_valid(g) and g.modulate.a >= 0.99:
				terpotong = false
				await (Engine.get_main_loop() as SceneTree).create_timer(item[1].length() / 38.0).timeout
				if has_node("SuaraGangguan"):
					$SuaraGangguan.play()
				berkedip(0.8)
				if is_instance_valid(g):
					g.queue_free()
				await (Engine.get_main_loop() as SceneTree).create_timer(0.9).timeout
	$SuaraTutup.play()
	_sedang_bicara = false
	keadaan = Keadaan.BAHAYA if ada_musuh else Keadaan.DIAM

## Nara terbang ke titik tertentu (misal untuk memproyeksikan rekaman), null = kembali mengikuti Aksa
func pindah_ke(titik) -> void:
	_tujuan_khusus = titik

## Kedipan singkat (reaksi misterius, mis. saat hologram menyebut 'rekonstruksi kesadaran')
func berkedip(lama := 1.0) -> void:
	_kedip = lama

## Menyala penuh beberapa detik (mis. setelah putusan benar di Balairung)
func menyala_penuh(lama := 4.0) -> void:
	_penuh = lama
	redup = 1.0

## Gelang di lengan Aksa menyala terang sesaat (mis. jaringan kota merespons Resonansi)
func kilat_gelang(kuat := 3.0) -> void:
	_kilat_gelang = kuat

## Posisi gelang (lengan Aksa) di dunia - untuk kamera sinematik
func posisi_gelang() -> Vector2:
	return _gelang.global_position if _gelang else global_position

## Hentikan semua kalimat yang masih antre (dipakai saat sinematik dilewati)
func hentikan_bicara() -> void:
	_antrian.clear()

func sibuk() -> bool:
	return _sedang_bicara
