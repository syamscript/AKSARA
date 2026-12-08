# Fragmen arsip opsional: benda arsip kecil yang melayang. Dekati lalu tekan R untuk membaca.
# Gambar: `ikon` = ikon fragmen buatan tim (Umum/Arsip/Gambar/Fragmen/fragmen_1..9.png, 32x32); kosong = kristal lama.
# Sesudah dibaca: kristal meredup, muncul catatan "FRAGMEN ARSIP n/3" (per bab) di pojok kanan atas.
# Origin node = titik di lantai; kristal melayang di atasnya.
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Arsip = preload("res://Umum/Arsip/arsip.gd")
const BUNYI := preload("res://SFX/Interaction/archive_pickup.wav")

@export var id := "fragmen"
@export var judul := "FRAGMEN ARSIP"
@export_multiline var isi := ""
@export var bab := "bab3"          # penghitung per bab ("bab1", "bab3")
@export var ikon: Texture2D        # ikon fragmen tim (kosong = kristal bawaan)
var tombol := "baca"               # tombol petunjuk interaksi (dibaca PetunjukInteraksi)

var _dekat := false
var _gelembung
var _t := 0.0

@onready var kristal: Sprite2D = $Kristal
@onready var cahaya: PointLight2D = $Cahaya

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(-30, -70))
	set_meta("petunjuk", ["Ada fragmen arsip di dekat sini. Dekati dan tekan %s untuk membacanya." % PengaturanInput.teks("baca")])
	Aksi.pastikan()
	if ikon:
		kristal.texture = ikon
	$Area.body_entered.connect(func(b: Node) -> void: if Aksi.pemain(b): _atur_dekat(true))
	$Area.body_exited.connect(func(b: Node) -> void: if Aksi.pemain(b): _atur_dekat(false))
	if Arsip.sudah(id):
		_redup()

func _atur_dekat(ya: bool) -> void:
	_dekat = ya
	$PromptR.visible = ya
	$PromptR.modulate.a = 0.0


func sedang_dekat() -> bool:
	return _dekat

func _process(delta: float) -> void:
	_t += delta
	kristal.position.y = -26.0 + sin(_t * 2.2) * 2.0

func _unhandled_input(e: InputEvent) -> void:
	if Aksi.terkunci(self):
		return
	if not _dekat or not e.is_action_pressed("baca") or is_instance_valid(_gelembung):
		return
	var durasi: float = Percakapan.hitung_durasi(isi)
	_gelembung = Gelembung.tampil(get_parent(), global_position + Vector2(0, -60), judul, isi, durasi)
	if not Arsip.sudah(id):
		Arsip.catat_bab(id, bab)
		Arsip.catat(id, judul, isi)
		var n: int = Arsip.jumlah_bab(bab)
		var s := AudioStreamPlayer.new()
		s.stream = BUNYI
		s.volume_db = -6.0
		add_child(s)
		s.play()
		_redup()
		_toast("FRAGMEN ARSIP  %d/%d   %s Jurnal" % [n, Arsip.total_bab(bab), PengaturanInput.teks("jurnal")])

func sudah_selesai() -> bool:
	return Arsip.sudah(id)

func _redup() -> void:
	create_tween().tween_property(kristal, "modulate", Color(0.55, 0.65, 0.6, 0.6), 0.6)
	create_tween().tween_property(cahaya, "energy", 0.1, 0.6)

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
	get_tree().root.add_child(lapis)
	var tw := lapis.create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lapis.queue_free)
