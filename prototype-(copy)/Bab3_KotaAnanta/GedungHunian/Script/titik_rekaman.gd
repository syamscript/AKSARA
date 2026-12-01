# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Titik rekaman kota (Bab 3, Adegan 2-3): Nara terbang ke sini dan memproyeksikan rekaman,
# hologram warga (Echo Kota) muncul dan berbicara, Alya menanggapi, lalu rekaman padam.
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")

@export var baris: Array[String] = [
	# BUKAN dari naskah (sementara). Baris pengumuman & komentar Alya sudah dipakai di Adegan 2 (pengeras suara).
	"ECHO|SISTEM KOTA|Perhatian... seluruh warga Distrik Hunian... menuju jalur... bawah. Jangan... kembali.",
	"NARA||Rekaman otomatis kota. Sistemnya masih berjalan, tapi tidak ada lagi yang mendengarkan.",
]
var _sudah := false
var _t := 0.0

@onready var hologram: AnimatedSprite2D = $Hologram

func _ready() -> void:
	$AreaPemicu.body_entered.connect(_masuk)
	hologram.visible = false
	hologram.set_meta("kepala", Vector2(0, -46))
	hologram.set_meta("warna", Color(0.45, 0.9, 0.85))
	hologram.set_meta("gaya", "bubble")

func _process(delta: float) -> void:
	if hologram.visible:
		_t += delta
		var kedip := 0.55 if randf() < 0.06 else 1.0
		hologram.self_modulate.a = (0.6 + 0.25 * absf(sin(_t * 6.0))) * kedip

func _masuk(b: Node) -> void:
	if _sudah or not Aksi.pemain(b):
		return
	_sudah = true
	var nara = get_tree().get_first_node_in_group("nara")
	var alya = get_tree().get_first_node_in_group("alya")
	# tunggu percakapan lain selesai agar gelembung tidak bertumpuk
	while (nara and nara.sibuk()) or (alya and alya.sedang_bicara()):
		await (Engine.get_main_loop() as SceneTree).process_frame
	if nara:
		nara.pindah_ke(global_position + Vector2(-34, -70))
		await (Engine.get_main_loop() as SceneTree).create_timer(0.7).timeout
	# proyeksi muncul
	hologram.modulate.a = 0.0
	hologram.visible = true
	await create_tween().tween_property(hologram, "modulate:a", 1.0, 0.5).finished
	var daftar: Array = []
	var sumber := {}
	for item in baris:
		var p := item.split("|")
		if p.size() >= 3:
			var pembicara: String = p[1] if p[0] == "ECHO" and p[1] != "" else p[0]
			daftar.append("%s|%s" % [pembicara, p[2]])
			if p[0] == "ECHO":
				sumber[pembicara] = hologram
	await Percakapan.putar(self, daftar, sumber)
	await create_tween().tween_property(hologram, "modulate:a", 0.0, 1.0).finished
	hologram.visible = false
	if nara:
		# Sisa data rekaman distrik (tanpa membocorkan misteri pantulan anak di Adegan 3)
		nara.bicara_terpotong("Sisa log evakuasi terputus sebelum sampai ke arsip uta", 0.88)
		nara.bicara("Sumber siaran ini berasal dari alun-alun di depan. Mungkin arsip lengkapnya ada di sana.", 3.2)
		while nara.sibuk():
			await (Engine.get_main_loop() as SceneTree).process_frame
		nara.pindah_ke(null)
