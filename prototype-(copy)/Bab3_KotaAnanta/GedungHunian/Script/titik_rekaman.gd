# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Titik rekaman kota (Bab 3, Adegan 2-3): Nara terbang ke sini dan memproyeksikan rekaman,
# hologram warga (Echo Kota) muncul dan berbicara, Alya menanggapi, lalu rekaman padam.
extends Node2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")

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

func _process(delta: float) -> void:
	if hologram.visible:
		_t += delta
		var kedip := 0.55 if randf() < 0.06 else 1.0
		hologram.self_modulate.a = (0.6 + 0.25 * absf(sin(_t * 6.0))) * kedip

func _masuk(b: Node) -> void:
	if _sudah or not (b is CharacterBody2D and b.name == "Player"):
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
	for item in baris:
		var p := item.split("|")
		match p[0]:
			"ECHO":
				var g = Gelembung.tampil(get_parent(), hologram.global_position + Vector2(0, -46), p[1], p[2], 3.6, Color(0.45, 0.9, 0.85), "bubble")
				while is_instance_valid(g):
					await (Engine.get_main_loop() as SceneTree).process_frame
			"ALYA":
				if alya:
					await alya.bicara(p[2], 3.0)
			"NARA":
				if nara:
					nara.bicara(p[2], 3.2)
					while nara.sibuk():
						await (Engine.get_main_loop() as SceneTree).process_frame
	await create_tween().tween_property(hologram, "modulate:a", 0.0, 1.0).finished
	hologram.visible = false
	if nara:
		# MISTERI (storyline Bab 3 Adegan 3): Nara menangkap sinyal lain lalu memotong kalimatnya sendiri
		nara.bicara_terpotong("Ada sinyal lain yang tersimpan di rekaman ini... sinyal seorang anak ke", 0.85)
		nara.bicara("Gangguan visual dari proyeksi yang rusak. Jangan terlalu lama di sini.", 2.8)
		while nara.sibuk():
			await (Engine.get_main_loop() as SceneTree).process_frame
		nara.pindah_ke(null)
