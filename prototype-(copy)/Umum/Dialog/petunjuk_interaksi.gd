# Petunjuk tombol aksi global: saat pemain dekat objek interaktif, tampilkan "[tombol] Interaksi"
# di tepi bawah layar (gaya sama dengan petunjuk_layar). Objek cukup ada di grup "interaktif"
# atau "petunjuk_aksi" dan punya sedang_dekat(); boleh punya `tombol` = "baca"/"pindai".
# Petunjuk lain disembunyikan selama petunjuk ini tampil supaya tidak bertumpuk.
extends Node

const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const NAMA_AKSI := {"interaksi": "Interaksi", "baca": "Membaca", "pindai": "Pindai"}

var _p: CanvasLayer
var _teks := ""
var _scene: Node
var _disembunyikan: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene != _scene:
		_scene = scene
		_teks = ""
		_disembunyikan.clear()
	var teks := _cari()
	if teks != _teks or (teks != "" and not is_instance_valid(_p)):
		_teks = teks
		_tutup()
		if teks != "" and scene != null:
			_p = PetunjukLayar.tampil(self, teks, false)
	if _teks == "":
		for n in _disembunyikan:
			if is_instance_valid(n):
				(n as CanvasLayer).visible = true
		_disembunyikan.clear()
		return
	for n in get_tree().get_nodes_in_group("petunjuk_layar"):
		if n != _p and (n as CanvasLayer).visible:
			(n as CanvasLayer).visible = false
			if n not in _disembunyikan:
				_disembunyikan.append(n)

func _cari() -> String:
	if get_tree().paused or Aksi.terkunci():
		return ""
	for grup in ["interaktif", "petunjuk_aksi"]:
		for o in get_tree().get_nodes_in_group(grup):
			if not is_instance_valid(o) or not (o is Node2D):
				continue
			var dekat: bool = o.sedang_dekat() if o.has_method("sedang_dekat") else bool(o.get("_dekat"))
			if dekat:
				var aksi := "interaksi"
				if o.get("tombol") != null:
					aksi = str(o.get("tombol"))
				return PengaturanInput.prompt(aksi, NAMA_AKSI.get(aksi, "Interaksi"))
	return ""

func _tutup() -> void:
	if is_instance_valid(_p):
		_p.tutup()
	_p = null
