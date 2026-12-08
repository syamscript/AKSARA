# Terkunci sampai buka() dipanggil (oleh terminal). Setelah terbuka, E = masuk (sementara: Nara berkomentar).
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const BUNYI_ARSIP := preload("res://SFX/Interaction/archive_pickup.wav")

@export_multiline var komentar_masuk := "Unit 07... ruangan ini kosong. Meja makannya masih tertata, seperti ditinggal tiba-tiba."
@export var id_fragmen := "bab3_unit07"
@export var judul_fragmen := "CATATAN PENGHUNI UNIT 07"
@export_multiline var isi_fragmen := "Jadwal evakuasi ditunda lagi. Petugas arsip datang menjemput berkas keluarga tadi malam, tetapi tidak menjelaskan ke mana kami harus pergi. Kunci meja kutinggalkan di laci."
var terbuka := false
var _dekat := false
var _diperiksa := false
var _sibuk := false
var _gelembung
var _suara: AudioStreamPlayer

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(0, -112))   # titik tempat Nara melayang saat "menemukan" objek ini
	set_meta("petunjuk", ["Pintu ini terkunci tanpa daya. Mungkin ada sumber listrik di lantai bawah."])
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	$AreaInteraksi.body_entered.connect(_masuk)
	$AreaInteraksi.body_exited.connect(_keluar)

func _masuk(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = true
		$PromptE.visible = false

func _keluar(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = false
		$PromptE.visible = false

func sedang_dekat() -> bool:
	return _dekat and terbuka and not _sibuk

func buka() -> void:
	if terbuka:
		return
	terbuka = true
	$KusenMati.visible = false
	$KusenAktif.visible = true
	PintuGeser.buka($DaunPintu, 0.9)
	$PromptE.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if Aksi.terkunci(self) or _sibuk:
		return
	if terbuka and _dekat and event.is_action_pressed("interaksi"):
		_periksa_unit()

func _periksa_unit() -> void:
	if is_instance_valid(_gelembung):
		return
	if not _diperiksa:
		_sibuk = true
		_diperiksa = true
		_suara.stream = BUNYI_ARSIP
		_suara.play()
		if not Arsip.catatan.has(id_fragmen):
			# jadi CATATAN jurnal, bukan fragmen (Bab 3 dibatasi 3 fragmen)
			Arsip.catat_catatan(id_fragmen, judul_fragmen, isi_fragmen)
			_toast("CATATAN TERSIMPAN   %s Jurnal" % PengaturanInput.teks("jurnal"))
		_gelembung = Gelembung.tampil(get_parent(), global_position + Vector2(0, -86), judul_fragmen, isi_fragmen, Percakapan.hitung_durasi(isi_fragmen))
		while is_instance_valid(_gelembung):
			await (Engine.get_main_loop() as SceneTree).process_frame
		await Percakapan.putar(self, [
			"NARA|" + komentar_masuk,
			"ALYA|Ada catatan kecil di dekat pintu. Mereka bahkan tidak sempat membawa barang-barangnya.",
			"AKSA|Setidaknya catatan mereka masih tersimpan di sini.",
		])
		_sibuk = false
	else:
		_gelembung = Gelembung.tampil(get_parent(), global_position + Vector2(0, -86), judul_fragmen, isi_fragmen, Percakapan.hitung_durasi(isi_fragmen))

func _toast(teks: String) -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 40
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", Color(0.6, 1.0, 0.75))
	l.anchor_left = 1.0
	l.anchor_right = 1.0
	l.offset_left = -220
	l.offset_right = -12
	l.offset_top = 12
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lapis.add_child(l)
	(Engine.get_main_loop() as SceneTree).root.add_child(lapis)
	var tw := lapis.create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lapis.queue_free)

## Dipakai Nara untuk petunjuk bertahap: objek yang sudah selesai tidak diberi petunjuk lagi.
func sudah_selesai() -> bool:
	return terbuka
