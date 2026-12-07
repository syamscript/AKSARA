# Tutorial kontrol Bab 1. Bila pemain datang dari Prolog (Engine.meta "prolog_selesai"), kontrol dasar dilewati.
# Prompt muncul SEKALI di tempat tombol itu pertama dibutuhkan, lalu hilang setelah tombol dipakai.
# Disembunyikan selama dialog/sinematik (pemain terkunci) atau saat adegan sedang menampilkan prompt lain.
# Semua teks di sini BUKAN dari naskah, kecuali "[E] Interaksi" (naskah Adegan 2).
# Posisi (kaki Aksa, x dunia): lihat Dokumen/AUDIT_BAB1.md bagian "Tutorial kontrol".
extends Node

const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")

@export var aktif := true
@export var x_awal_koridor := 1150.0
@export var x_lompat := 1470.0          # sebelum tumpukan brankar (x 1600)
@export var x_lompat_ganda := 1650.0    # sebelum lubang (x 1760..1856)
@export var x_lari := 2280.0            # lorong kabel memercik, sesudah terminal
@export var x_lari_lewat := 2760.0
@export var lama_jurnal := 6.0

var selesai := {}                        # id -> true
var _p                                   # PetunjukLayar yang sedang tampil
var _id := ""
var _pemain: CharacterBody2D
var _x0 := 0.0
var _lari_t := 0.0
var _jurnal_t := 0.0
var _ditekan := {}                       # aksi -> true sejak prompt tampil

func _ready() -> void:
	Aksi.pastikan()
	process_mode = Node.PROCESS_MODE_ALWAYS      # tetap jalan saat jurnal/jeda membekukan game
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D
	# Datang dari Prolog: kontrol dasar sudah diajarkan di sana (Bab0_Prolog/Umum_Prolog/tutorial_prolog.gd).
	# Yang tetap diajarkan di Bab 1: lari, baca fragmen, jurnal.
	if Engine.has_meta("prolog_selesai"):
		for id in ["gerak", "lompat", "ganda", "interaksi"]:
			selesai[id] = true

func _catat_tombol() -> void:
	for a in ["lompat", "interaksi", "baca", "jurnal"]:
		if Input.is_action_just_pressed(a):
			_ditekan[a] = true

func _kx() -> float:
	return _pemain.global_position.x + 70.0

func _process(delta: float) -> void:
	if not aktif or _pemain == null:
		return
	_catat_tombol()
	if _id == "jurnal" and get_tree().paused:
		_ditekan["jurnal"] = true                  # jurnal terbuka (membekukan game)
	if get_tree().paused:
		if _p and is_instance_valid(_p):
			_p.sembunyi(true)
		return
	var kx := _kx()
	var berikut := _pilih(kx, delta)
	# prompt adegan lain sedang tampil -> tutorial mengalah
	var lain := false
	for n in get_tree().get_nodes_in_group("petunjuk_layar"):
		if n != _p:
			lain = true
	var sembunyi: bool = _pemain.terkunci or lain
	if berikut != _id:
		_tutup()
		_id = berikut
		_ditekan.clear()
		_x0 = kx
		if _id != "":
			_p = PetunjukLayar.tampil(self, _teks(_id), false)
	if _p and is_instance_valid(_p):
		_p.sembunyi(sembunyi)

## Langkah aktif berdasarkan posisi & keadaan; "" = tidak ada.
func _pilih(kx: float, delta: float) -> String:
	# 1. bergerak: setelah kendali diberikan di Adegan 1
	if not selesai.has("gerak"):
		if _id == "gerak" and absf(kx - _x0) > 90.0:
			selesai["gerak"] = true
		elif _id == "gerak" or (kx < x_awal_koridor and not _pemain.terkunci):
			return "gerak"
		elif kx >= x_awal_koridor:
			selesai["gerak"] = true
	# 2. melompat: sebelum tumpukan brankar
	if not selesai.has("lompat"):
		if _id == "lompat" and _ditekan.has("lompat"):
			selesai["lompat"] = true
		elif kx >= x_lompat and kx < x_lompat_ganda + 10.0:
			return "lompat"
		elif kx >= x_lompat_ganda + 10.0:
			selesai["lompat"] = true
	# 3. lompat ganda: sebelum lubang
	if not selesai.has("ganda"):
		if _id == "ganda" and (_pemain.jump_count >= 2 or kx > 1880.0):
			selesai["ganda"] = true
		elif kx >= x_lompat_ganda and kx <= 1880.0:
			return "ganda"
		elif kx > 1880.0:
			selesai["ganda"] = true
	# 4. [E] di terminal (teks naskah)
	var term := get_tree().current_scene.get_node_or_null("Koridor/Terminal")
	var a2 := get_tree().current_scene.get_node_or_null("Adegan2")
	if not selesai.has("interaksi") and term:
		if (a2 and a2.terminal_selesai) or (_id == "interaksi" and _ditekan.has("interaksi")):
			selesai["interaksi"] = true
		elif (term.get_node("Prompt") as CanvasItem).visible:
			return "interaksi"
	# 5. berlari: lorong kabel memercik
	if not selesai.has("lari"):
		if _id == "lari":
			if Input.is_action_pressed("lari") and absf(_pemain.velocity.x) > 150.0:
				_lari_t += delta
			if _lari_t > 0.35 or kx > x_lari_lewat:
				selesai["lari"] = true
			else:
				return "lari"
		elif kx >= x_lari and kx < x_lari_lewat:
			return "lari"
		elif kx >= x_lari_lewat:
			selesai["lari"] = true
	# 6. [R] baca fragmen, lalu [J] jurnal
	var frag := get_tree().current_scene.get_node_or_null("Koridor/Fragmen1")
	if not selesai.has("baca") and frag:
		if Arsip.jumlah_bab("bab1") > 0:
			selesai["baca"] = true
			_jurnal_t = lama_jurnal
		elif (frag.get_node("PromptR") as CanvasItem).visible:
			return "baca"
	if selesai.has("baca") and not selesai.has("jurnal"):
		_jurnal_t -= delta
		if (_id == "jurnal" and _ditekan.has("jurnal")) or _jurnal_t <= 0.0:
			selesai["jurnal"] = true
		else:
			return "jurnal"
	return ""

func _teks(id: String) -> String:
	match id:
		"gerak": return "%s Bergerak" % PengaturanInput.teks("gerak")
		"lompat": return PengaturanInput.prompt("lompat", "Melompat")
		"ganda": return "%s lagi di udara: Lompat Ganda" % PengaturanInput.teks("lompat")
		"interaksi": return PengaturanInput.prompt("interaksi", "Interaksi")
		"lari": return "Tahan %s Berlari" % PengaturanInput.teks("lari")
		"baca": return PengaturanInput.prompt("baca", "Baca fragmen arsip")
		"jurnal": return PengaturanInput.prompt("jurnal", "Buka Jurnal")
	return ""

func _tutup() -> void:
	if _p and is_instance_valid(_p):
		_p.tutup()
	_p = null
