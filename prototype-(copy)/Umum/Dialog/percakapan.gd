# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Memutar percakapan saat gameplay.
# Percakapan 2 baris atau lebih MENGUNCI gerak Aksa (Player.terkunci) sampai selesai; komentar 1 baris tidak mengunci.
#   await Percakapan.putar(self, ["SISTEM KOTA|Selamat datang...", "ALYA|...", "AKSA|...", "NARA|..."], {"SISTEM KOTA": $PengerasSuara})
# Pembicara: AKSA (kepala pemain), ALYA (grup "alya"), NARA (grup "nara"), atau nama lain yang ada di `sumber`
# (Node2D; meta "kepala" = offset gelembung, meta "warna" = warna nama, meta "gaya" = "bubble"/"mengambang").
extends RefCounted

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const WARNA_AKSA := Color(0.62, 0.82, 1.0)

static func putar(induk: Node, baris: Array, sumber := {}) -> void:
	var tree := induk.get_tree()
	var nara = tree.get_first_node_in_group("nara")
	var alya = tree.get_first_node_in_group("alya")
	var pemain := tree.current_scene.find_child("Player", true, false) as Node2D
	# tunggu percakapan lain selesai agar gelembung tidak bertumpuk
	while (nara and nara.sibuk()) or (alya and alya.sedang_bicara()):
		await tree.process_frame
	var kunci: bool = baris.size() >= 2 and pemain != null and "terkunci" in pemain and not pemain.terkunci
	if kunci:
		pemain.terkunci = true
	for item in baris:
		var p: PackedStringArray = String(item).split("|", true, 1)
		var nama := p[0]
		var teks := p[1] if p.size() > 1 else ""
		var durasi := clampf(teks.length() / 30.0, 1.6, 3.6)
		match nama:
			"ALYA":
				if alya:
					await alya.bicara(teks, durasi)
			"NARA":
				if nara:
					nara.bicara(teks, durasi)
					while nara.sibuk():
						await tree.process_frame
			"AKSA":
				if pemain:
					var aksa := pemain.get_node_or_null("Aksa") as Node2D
					var kepala := func() -> Vector2: return (aksa.global_position if aksa else pemain.global_position) + Vector2(0, -34)
					await _gelembung(tree, induk, kepala, "AKSA", teks, durasi, WARNA_AKSA, "bubble")
			_:
				var n = sumber.get(nama)
				if n is Node2D:
					var titik := func() -> Vector2: return n.global_position + (n.get_meta("kepala", Vector2(0, -40)) as Vector2)
					await _gelembung(tree, induk, titik, nama, teks, durasi, n.get_meta("warna", Color(0.45, 0.9, 0.85)), n.get_meta("gaya", "bubble"))
		await tree.create_timer(0.15).timeout
	if kunci and is_instance_valid(pemain):
		pemain.terkunci = false

static func _gelembung(tree: SceneTree, induk: Node, titik: Callable, nama: String, teks: String, durasi: float, warna: Color, gaya: String) -> void:
	var g = Gelembung.tampil(induk, titik.call(), nama, teks, durasi, warna, gaya)
	while is_instance_valid(g):
		g.titik = titik.call()
		await tree.process_frame
