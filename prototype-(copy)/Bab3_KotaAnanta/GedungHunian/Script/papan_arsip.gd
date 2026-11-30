# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Tekan R di dekat papan untuk membaca catatan. (Jurnal: panggil sistem jurnal tim di _simpan_ke_jurnal.)
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")

@export var judul := "CATATAN EVAKUASI"
@export_multiline var isi := "Hari terakhir. Listrik Distrik Hunian dialihkan ke pusat kota. Terminal di ujung koridor dikunci. Seluruh warga menuju jalur bawah... jangan kembali."
var _dekat := false
var _terbaca := false
var _gelembung

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(0, -84))   # titik tempat Nara melayang saat "menemukan" objek ini
	set_meta("petunjuk", ["Papan itu mungkin menyimpan petunjuk. Dekati dan tekan R."])
	Aksi.pastikan()
	$AreaInteraksi.body_entered.connect(_masuk)
	$AreaInteraksi.body_exited.connect(_keluar)

func _masuk(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = true
		$PromptR.visible = true

func _keluar(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = false
		$PromptR.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _dekat and event.is_action_pressed("baca"):
		if is_instance_valid(_gelembung):
			return
		_gelembung = Gelembung.tampil(get_parent(), global_position + Vector2(0, -70), judul, isi, 4.5)
		if not _terbaca:
			_terbaca = true
			_simpan_ke_jurnal()

func _simpan_ke_jurnal() -> void:
	pass  # TODO tim: tambahkan ke menu jurnal (GDD bagian 9a)

## Dipakai Nara untuk petunjuk bertahap: objek yang sudah selesai tidak diberi petunjuk lagi.
func sudah_selesai() -> bool:
	return _terbaca
