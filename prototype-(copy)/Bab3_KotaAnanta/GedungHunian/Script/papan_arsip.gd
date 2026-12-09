# Tekan R di dekat papan untuk membaca catatan. (Jurnal: panggil sistem jurnal tim di _simpan_ke_jurnal.)
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")

@export var judul := "CATATAN EVAKUASI"
@export_multiline var isi := "Hari terakhir. Listrik Distrik Hunian dialihkan ke pusat kota. Terminal di ujung koridor dikunci. Seluruh warga menuju jalur bawah... jangan kembali."
var _dekat := false
var _terbaca := false
var _gelembung
var tombol := "baca"               # tombol petunjuk interaksi (dibaca PetunjukInteraksi)

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(0, -84))   # titik tempat Nara melayang saat "menemukan" objek ini
	set_meta("petunjuk", ["Papan itu mungkin menyimpan petunjuk. Dekati dan tekan %s." % PengaturanInput.teks("baca")])
	Aksi.pastikan()
	$AreaInteraksi.body_entered.connect(_masuk)
	$AreaInteraksi.body_exited.connect(_keluar)

func _masuk(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = true
		$PromptR.visible = false

func _keluar(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = false
		$PromptR.visible = false

func sedang_dekat() -> bool:
	return _dekat

func _unhandled_input(event: InputEvent) -> void:
	if Aksi.terkunci(self):
		return
	if _dekat and event.is_action_pressed("baca"):
		if is_instance_valid(_gelembung):
			return
		_gelembung = Gelembung.tampil(get_parent(), global_position + Vector2(0, -70), judul, isi, Percakapan.hitung_durasi(isi))
		if not _terbaca:
			_terbaca = true
			_simpan_ke_jurnal()
			_selesai_tujuan_arsip()

func _selesai_tujuan_arsip() -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == "Temukan Arsip Distrik":
		hud.selesai()
		await (Engine.get_main_loop() as SceneTree).create_timer(2.6).timeout
		if is_instance_valid(hud) and hud.tujuan_sekarang == "":
			hud.atur("Lanjutkan ke Alun-alun Arsip")

func _simpan_ke_jurnal() -> void:
	Arsip.catat_catatan("bab3_papan_evakuasi", judul, isi)

## Dipakai Nara untuk petunjuk bertahap: objek yang sudah selesai tidak diberi petunjuk lagi.
func sudah_selesai() -> bool:
	return _terbaca
