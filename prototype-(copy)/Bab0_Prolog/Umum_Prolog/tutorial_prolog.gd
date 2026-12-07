# Tutorial kontrol Prolog (Prolog = bab pertama pemain). Prompt muncul SEKALI di tempat tombol itu pertama dibutuhkan,
# lalu hilang setelah tombol dipakai. Disembunyikan selama dialog/sinematik (pemain terkunci) atau saat adegan sedang
# menampilkan prompt lain. "[A/D] Bergerak" dan "[E] Interaksi" = teks naskah; lainnya BUKAN dari naskah.
# Bersembunyi di ceruk dan [Shift] Menghindar diajarkan langsung oleh Adegan 4.
extends Node

const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")

@export var aktif := true
@export var x_lompat := 1330.0           # sebelum tumpukan brankar (x 1430)
@export var x_lompat_ganda := 2190.0     # sebelum reruntuhan ventilasi (x 2304, tinggi 3 tile)
@export var x_ventilasi := 2304.0

var selesai := {}
var _p
var _id := ""
var _pemain: CharacterBody2D
var _x0 := 0.0
var _ditekan := {}

func _ready() -> void:
	Aksi.pastikan()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D

func _kx() -> float:
	return _pemain.global_position.x + 70.0

func _process(_delta: float) -> void:
	if not aktif or _pemain == null:
		return
	for a in ["lompat", "interaksi"]:
		if Input.is_action_just_pressed(a):
			_ditekan[a] = true
	if get_tree().paused:
		if _p and is_instance_valid(_p):
			_p.sembunyi(true)
		return
	var kx := _kx()
	var berikut := _pilih(kx)
	var lain := false
	for n in get_tree().get_nodes_in_group("petunjuk_layar"):
		if n != _p:
			lain = true
	if berikut != _id:
		_tutup()
		_id = berikut
		_ditekan.clear()
		_x0 = kx
		if _id != "":
			_p = PetunjukLayar.tampil(self, _teks(_id), false)
	if _p and is_instance_valid(_p):
		_p.sembunyi(_pemain.terkunci or lain)

func _pilih(kx: float) -> String:
	var a3 := get_tree().current_scene.get_node_or_null("Adegan3")
	# 1. bergerak: setelah Aksa bangun dan kendali diberikan
	if not selesai.has("gerak"):
		if _id == "gerak" and absf(kx - _x0) > 90.0:
			selesai["gerak"] = true
		elif _id == "gerak" or (a3 and a3.kendali and not _pemain.terkunci):
			return "gerak"
	# 2. [E] interaksi: saat prompt E pertama terlihat di kamar observasi
	if not selesai.has("interaksi"):
		if _id == "interaksi" and _ditekan.has("interaksi"):
			selesai["interaksi"] = true
		elif a3 and a3.pintu_terbuka:
			selesai["interaksi"] = true
		else:
			for n in ["Kamar/ObjekKaca", "Kamar/Terminal", "Kamar/ObjekPanel"]:
				var o := get_tree().current_scene.get_node_or_null(n)
				if o and (o.get_node("Prompt") as CanvasItem).visible:
					return "interaksi"
	# 3. melompat: sebelum tumpukan brankar
	if not selesai.has("lompat"):
		if _id == "lompat" and _ditekan.has("lompat"):
			selesai["lompat"] = true
		elif kx >= x_lompat and kx < 1500.0:
			return "lompat"
		elif kx >= 1500.0:
			selesai["lompat"] = true
	# 4. lompat ganda: sebelum reruntuhan setinggi 3 tile (jalan masuk ventilasi)
	if not selesai.has("ganda"):
		if _id == "ganda" and (_pemain.jump_count >= 2 or kx > x_ventilasi + 20.0):
			selesai["ganda"] = true
		elif kx >= x_lompat_ganda and kx <= x_ventilasi + 20.0:
			return "ganda"
		elif kx > x_ventilasi + 20.0:
			selesai["ganda"] = true
	return ""

func _teks(id: String) -> String:
	match id:
		"gerak": return "%s Bergerak" % PengaturanInput.teks("gerak")
		"interaksi": return PengaturanInput.prompt("interaksi", "Interaksi")
		"lompat": return PengaturanInput.prompt("lompat", "Melompat")
		"ganda": return "%s lagi di udara: Lompat Ganda" % PengaturanInput.teks("lompat")
	return ""

func _tutup() -> void:
	if _p and is_instance_valid(_p):
		_p.tutup()
	_p = null
