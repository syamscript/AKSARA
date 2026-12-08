# Terminal Resonansi: tekan E di dekatnya -> aktif -> nyalakan lampu satu per satu, kapsul, lalu buka pintu.
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const BUNYI_AKTIF := preload("res://SFX/Resonansi/resonance_activate.wav")

@export var awalan_lampu := "Lampu"          # node saudara yang namanya diawali ini = lampu target
@export var awalan_kapsul := "Kapsul"
@export var pintu_target: NodePath = ^"../PintuUnit07"
@export var jeda_lampu := 0.22

var aktif := false
var _dekat := false
var _sudah_disapa := false
var _suara: AudioStreamPlayer

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(0, -112))   # titik tempat Nara melayang saat "menemukan" objek ini
	set_meta("petunjuk", ["Terminal itu masih terkunci. Dekati dan gunakan Resonansimu, tombol E.", "Lambang merah berarti belum ada energi. Resonansimu bisa menyalakannya."])
	Aksi.pastikan()
	_suara = AudioStreamPlayer.new()
	_suara.volume_db = -6.0
	add_child(_suara)
	$AreaInteraksi.body_entered.connect(_masuk)
	$AreaInteraksi.body_exited.connect(_keluar)

func _keluar(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = false
		$PromptE.visible = false

func _masuk(b: Node) -> void:
	if not Aksi.pemain(b):
		return
	_dekat = true
	$PromptE.visible = false
	if not aktif and not _sudah_disapa:
		_sudah_disapa = true
		_nara("Terminal ini terkunci. Coba gunakan Resonansimu, Aksa.  %s" % PengaturanInput.teks("interaksi"))

func sedang_dekat() -> bool:
	return _dekat and not aktif

func _unhandled_input(event: InputEvent) -> void:
	if Aksi.terkunci(self):
		return
	if _dekat and not aktif and event.is_action_pressed("interaksi"):
		aktifkan()

func aktifkan() -> void:
	aktif = true
	$PromptE.visible = false
	$Mati.visible = false
	$Aktif.visible = true
	_suara.stream = BUNYI_AKTIF
	_suara.play()
	var nara = get_tree().get_first_node_in_group("nara")
	if nara:
		nara.kilat_gelang(2.2)
	var kilat := create_tween()
	modulate = Color(1.8, 1.8, 1.8)
	kilat.tween_property(self, "modulate", Color.WHITE, 0.4)
	await (Engine.get_main_loop() as SceneTree).create_timer(0.4).timeout
	# kumpulkan target dulu (daftar anak bisa berubah selama menunggu, mis. gelembung teks dibuat/dihapus)
	var lampu: Array = []
	var kapsul: Array = []
	for c in get_parent().get_children():
		if c.name.begins_with(awalan_lampu) and c.has_method("nyalakan"):
			lampu.append(c)
		elif c.name.begins_with(awalan_kapsul) and c.has_method("nyalakan"):
			kapsul.append(c)
	for c in lampu:
		if is_instance_valid(c):
			c.nyalakan()
			await (Engine.get_main_loop() as SceneTree).create_timer(jeda_lampu).timeout
	for c in kapsul:
		if is_instance_valid(c):
			c.nyalakan()
	var pintu := get_node_or_null(pintu_target)
	if pintu and pintu.has_method("buka"):
		pintu.buka()
	await _nara("Jaringan distrik merespons Resonansimu. Sesuatu terbuka di lantai atas.")
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud and hud.tujuan_sekarang == "Temukan Arsip Distrik":
		hud.selesai()
		await (Engine.get_main_loop() as SceneTree).create_timer(2.6).timeout
		if is_instance_valid(hud) and hud.tujuan_sekarang == "":
			hud.atur("Lanjutkan ke Alun-alun Arsip")

func _nara(teks: String) -> void:
	await Percakapan.putar(self, ["NARA|" + teks])

## Dipakai Nara untuk petunjuk bertahap: objek yang sudah selesai tidak diberi petunjuk lagi.
func sudah_selesai() -> bool:
	return aktif
