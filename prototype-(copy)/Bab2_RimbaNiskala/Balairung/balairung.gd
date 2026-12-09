# PROTOTIPE puzzle "THE LAST CONSENSUS: Sidang Lima Bayangan" (Balairung Lima Nadi, akhir Bab 2).
# Konsep puzzle perlu disetujui tim & masuk storyline.
#
# Aturan: tepat 2 dari 5 kesaksian benar. Pemain memilih gerbang (A-D) + 2 hologram yang jujur.
# Kesaksian Jagat tersembunyi sampai dibuka dengan Resonance Pulse (3 Pulse; tiap Pulse meredupkan Nara).
# Kontrol: E di dekat pilar = interogasi, E di konsol = putusan, R = tabel kesaksian Nara.
extends Node2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")
const Aksi = preload("res://Umum/Dialog/aksi_input.gd")
const IMG := "res://Bab2_RimbaNiskala/Balairung/Gambar/"
const LANTAI_Y := 256.0
const LEBAR := 1024.0

const NAMA := ["Adikara", "Kirana", "Wira", "Sena", "Jagat"]
const GELAR := {"Adikara": "Sang Ketua", "Kirana": "Sang Diplomat", "Wira": "Sang Insinyur", "Sena": "Sang Arsiparis", "Jagat": "Sang Penjaga"}
const WARNA := {"Adikara": Color("#e0b860"), "Kirana": Color("#f29ab0"), "Wira": Color("#f0a050"), "Sena": Color("#b49cf0"), "Jagat": Color("#d8f0f0")}
const GERBANG := ["A", "B", "C", "D"]

# Tiga set kesaksian, masing-masing punya tepat satu jawaban (sudah diverifikasi).
# Tanpa kesaksian Jagat, set 0 tampak menunjuk A (jebakan); Jagat membalik hitungannya ke D.
const SET := [
	{"jawaban": "D", "benar": ["Wira", "Jagat"], "k": {"Adikara": "AB", "Kirana": "BC", "Wira": "CD", "Sena": "ABC", "Jagat": "ACD"}},
	{"jawaban": "A", "benar": ["Adikara", "Kirana"], "k": {"Adikara": "AC", "Kirana": "ACD", "Wira": "BCD", "Sena": "BD", "Jagat": "BC"}},
	{"jawaban": "B", "benar": ["Kirana", "Wira"], "k": {"Adikara": "ACD", "Kirana": "BD", "Wira": "ABD", "Sena": "AC", "Jagat": "CD"}},
]
# Fragmen ingatan: tidak pernah palsu, tapi sengaja terpotong (set 0, dari rancangan).
const FRAGMEN := {
	"Adikara": "Sidang lama: mayoritas Majelis mendukung Gerbang A. [rekaman terpotong sebelum keputusan itu dibatalkan]",
	"Kirana": "Catatan perjanjian: 'Gerbang B adalah jalan tengah yang disepakati.' [nama penandatangan terhapus]",
	"Wira": "Jalur energi mengalir menuju Gerbang C... [fragmen berhenti sebelum aliran dialihkan]",
	"Sena": "Gerbang A, B, dan C pernah diuji. [catatan lanjutan tentang hasil uji tidak diperlihatkan]",
	"Jagat": "Kesaksianku: kunci berada di Gerbang A, C, atau D.",
}

var set_aktif := 0
var pulse := 3
var pulse_dipakai := 0
var jagat_terbuka := false
var salah := 0
var petunjuk := 0
var janji := {}              # "Kirana" -> "B" bila pemain menerima perjanjian
var _kirana_sudah_merayu := false
var _bayangan_kesadaran := false
var selesai := false
var _sibuk := false          # sedang adegan/dialog -> input dikunci

var _pemain: CharacterBody2D
var _nara
var _alya
var holo := {}               # nama -> AnimatedSprite2D
var lempeng_label := {}      # nama -> Label
var _dekat := ""             # nama pilar / "konsol" di dekat pemain
var _prompt: Sprite2D
var _gerbang: Sprite2D
var _daun: Sprite2D
var _konsol: Sprite2D
var _ui: CanvasLayer
var _menu: PanelContainer
var _tabel: PanelContainer
var _putusan: PanelContainer
var _spanduk: Label

func _ready() -> void:
	add_to_group("petunjuk_aksi")
	Aksi.pastikan()
	_bangun_ruang()
	_bangun_ui()
	await get_tree().process_frame
	_pemain = get_tree().current_scene.find_child("Player", true, false)
	_nara = get_tree().get_first_node_in_group("nara")
	_alya = get_tree().get_first_node_in_group("alya")
	var cam := _pemain.find_child("Camera2D", true, false) as Camera2D if _pemain else null
	if cam:
		cam.limit_left = -32
		cam.limit_right = int(LEBAR) + 32
		cam.limit_top = -120
		cam.limit_bottom = int(LANTAI_Y) + 70
	_pembukaan()

# ------------------------------------------------------------------ ruangan
func _sprite(tex: String, pos: Vector2, induk: Node = self) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(IMG + tex)
	s.position = pos
	induk.add_child(s)
	return s

func _ubin(tex: String, rect: Rect2, z := 0) -> void:
	var t := TextureRect.new()
	t.texture = load(IMG + tex)
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	t.position = rect.position
	t.size = rect.size
	t.z_index = z
	add_child(t)

func _dinding_padat(rect: Rect2) -> void:
	var b := StaticBody2D.new()
	var c := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = rect.size
	c.shape = r
	b.position = rect.get_center()
	b.add_child(c)
	add_child(b)

func _bangun_ruang() -> void:
	_ubin("dinding.png", Rect2(0, -320, LEBAR, LANTAI_Y + 320), -10)
	_ubin("lantai_atas.png", Rect2(-64, LANTAI_Y, LEBAR + 128, 32), 0)
	_ubin("lantai_isi.png", Rect2(-64, LANTAI_Y + 32, LEBAR + 128, 160), 0)
	_ubin("lantai_isi.png", Rect2(-64, -340, LEBAR + 128, 244), 0)
	_ubin("lantai_isi.png", Rect2(-400, -340, 336, LANTAI_Y + 500), 0)
	_ubin("lantai_isi.png", Rect2(LEBAR, -340, 400, LANTAI_Y + 500), 0)
	_dinding_padat(Rect2(-64, LANTAI_Y, LEBAR + 128, 128))      # lantai
	_dinding_padat(Rect2(-64, -128, 64, LANTAI_Y + 128))        # dinding kiri
	_dinding_padat(Rect2(LEBAR + 40, -128, 64, LANTAI_Y + 128))  # ujung lorong
	_dinding_padat(Rect2(-64, -160, LEBAR + 128, 64))           # plafon
	# lima pilar + hologram + lempeng kesaksian
	for i in NAMA.size():
		var n: String = NAMA[i]
		var x := 300.0 + i * 110.0
		var pil := _sprite("pilar.png", Vector2(x, LANTAI_Y - 64))
		pil.z_index = -5
		var lemp := _sprite("lempeng.png", Vector2(x, LANTAI_Y - 150))
		lemp.z_index = -4
		var lab := Label.new()
		lab.add_theme_font_size_override("font_size", 8)
		lab.add_theme_color_override("font_color", WARNA[n])
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.position = Vector2(x - 24, LANTAI_Y - 162)
		lab.size = Vector2(48, 24)
		lab.z_index = 5
		add_child(lab)
		lempeng_label[n] = lab
		var nm := Label.new()
		nm.text = n.to_upper()
		nm.add_theme_font_size_override("font_size", 6)
		nm.add_theme_color_override("font_color", WARNA[n])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.position = Vector2(x - 30, LANTAI_Y - 186)
		nm.size = Vector2(60, 10)
		add_child(nm)
		var a := AnimatedSprite2D.new()
		var fr := SpriteFrames.new()
		fr.add_animation("diam")
		fr.set_animation_speed("diam", 6)
		var k := 1
		while ResourceLoader.exists(IMG + "holo_%s_%d.png" % [n.to_lower(), k]):
			fr.add_frame("diam", load(IMG + "holo_%s_%d.png" % [n.to_lower(), k]))
			k += 1
		fr.set_animation_speed("diam", 10 if k > 6 else 5)
		a.sprite_frames = fr
		a.animation = "diam"
		a.play()
		a.position = Vector2(x, LANTAI_Y - 31)
		a.modulate.a = 0.0
		a.z_index = 3
		add_child(a)
		holo[n] = a
		_area(n, Vector2(x, LANTAI_Y - 30), Vector2(70, 60))
	# gerbang + konsol putusan
	# lorong di balik gerbang: pemandangan Kota Ananta (terlihat saat gerbang terbuka)
	var lorong := _sprite("lorong_ananta.png", Vector2(930, LANTAI_Y - 72))
	lorong.z_index = -8
	var sinar := PointLight2D.new()
	sinar.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	sinar.color = Color(0.4, 0.95, 0.85)
	sinar.energy = 0.0
	sinar.texture_scale = 2.4
	sinar.position = Vector2(930, LANTAI_Y - 70)
	sinar.name = "SinarLorong"
	add_child(sinar)
	_gerbang = _sprite("gerbang_tutup.png", Vector2(930, LANTAI_Y - 96))
	_gerbang.z_index = -6
	_daun = _sprite("daun_gerbang.png", Vector2(930, LANTAI_Y - 66))
	_daun.z_index = -5
	_konsol = _sprite("konsol_mati.png", Vector2(840, LANTAI_Y - 48))
	_konsol.z_index = -5
	_konsol.scale = Vector2(0.5, 0.5)
	for i in 4:
		var g := Label.new()
		g.text = GERBANG[i]
		g.add_theme_font_size_override("font_size", 10)
		g.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
		g.position = Vector2(880 + i * 26, LANTAI_Y - 212)
		add_child(g)
	_dinding_padat(Rect2(960, -128, 64, LANTAI_Y + 128))        # gerbang tertutup = penghalang
	_area("konsol", Vector2(840, LANTAI_Y - 30), Vector2(60, 60))
	_prompt = Sprite2D.new()
	_prompt.texture = load("res://Umum/Dialog/prompt_E.png")
	_prompt.visible = false
	_prompt.z_index = 20
	add_child(_prompt)

func _area(nama: String, pos: Vector2, ukuran: Vector2) -> void:
	var ar := Area2D.new()
	ar.collision_layer = 0
	ar.collision_mask = 1
	ar.position = pos
	var c := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = ukuran
	c.shape = r
	ar.add_child(c)
	add_child(ar)
	ar.body_entered.connect(_masuk_area.bind(nama))
	ar.body_exited.connect(_keluar_area.bind(nama))

func _masuk_area(b: Node, nama: String) -> void:
	if Aksi.pemain(b):
		_dekat = nama

func _keluar_area(b: Node, nama: String) -> void:
	if Aksi.pemain(b) and _dekat == nama:
		_dekat = ""

func sedang_dekat() -> bool:
	return _dekat != "" and not _sibuk and not _ui_terbuka() and not selesai

func _process(_d: float) -> void:
	var tampil := _dekat != "" and not _sibuk and not _ui_terbuka() and not selesai
	_prompt.visible = false
	if tampil:
		var x: float = 840.0 if _dekat == "konsol" else holo[_dekat].position.x
		_prompt.position = Vector2(x, LANTAI_Y - (110.0 if _dekat == "konsol" else 128.0))
	if _nara and not selesai:
		_nara.redup = 0.35 + 0.65 * (pulse / 3.0)      # E19: Pulse tersisa terlihat dari cahaya Nara

# ------------------------------------------------------------------ UI
func _panel(lebar: float) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.08, 0.92)
	sb.border_color = Color(0.35, 0.8, 0.75, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 8; sb.content_margin_right = 8; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(lebar, 0)
	p.visible = false
	_ui.add_child(p)
	return p

func _bangun_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 40
	add_child(_ui)
	_menu = _panel(220)
	_menu.position = Vector2(178, 70)
	_tabel = _panel(300)
	_tabel.position = Vector2(138, 40)
	_putusan = _panel(300)
	_putusan.position = Vector2(138, 40)
	_spanduk = Label.new()
	_spanduk.add_theme_font_size_override("font_size", 12)
	_spanduk.add_theme_color_override("font_color", Color(0.95, 0.8, 0.45))
	_spanduk.add_theme_color_override("font_outline_color", Color.BLACK)
	_spanduk.add_theme_constant_override("outline_size", 3)
	_spanduk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_spanduk.size = Vector2(576, 40)
	_spanduk.position = Vector2(0, 18)
	_ui.add_child(_spanduk)

func _ui_terbuka() -> bool:
	return _menu.visible or _tabel.visible or _putusan.visible

func _kunci_pemain(kunci: bool) -> void:
	if _pemain:
		_pemain.set_physics_process(not kunci)
		if kunci:
			_pemain.velocity = Vector2.ZERO

func _isi(panel: PanelContainer, judul: String) -> VBoxContainer:
	for c in panel.get_children():
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	panel.add_child(v)
	var j := Label.new()
	j.text = judul
	j.add_theme_font_size_override("font_size", 9)
	j.add_theme_color_override("font_color", Color(0.55, 0.92, 0.86))
	v.add_child(j)
	return v

func _tombol(v: VBoxContainer, teks: String, aksi: Callable, aktif := true) -> Button:
	var b := Button.new()
	b.text = teks
	b.add_theme_font_size_override("font_size", 8)
	b.disabled = not aktif
	b.pressed.connect(aksi)
	v.add_child(b)
	return b

func _teks(v: Container, teks: String, ukuran := 8, warna := Color(0.9, 0.92, 0.95)) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	if not (v is GridContainer):
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(260, 0)
	v.add_child(l)
	return l

func tutup_ui() -> void:
	_menu.visible = false
	_tabel.visible = false
	_putusan.visible = false
	_kunci_pemain(false)

func _unhandled_input(e: InputEvent) -> void:
	if selesai or _sibuk:
		return
	if e.is_action_pressed("baca"):
		if _tabel.visible:
			tutup_ui()
		else:
			buka_tabel()
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("interaksi") and not _ui_terbuka() and _dekat != "":
		if _dekat == "konsol":
			buka_putusan()
		else:
			buka_menu(_dekat)
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("pause") and _ui_terbuka():
		tutup_ui()

# ------------------------------------------------------------------ dialog
func _ucap_holo(n: String, teks: String, dur := 3.0) -> void:
	var g = Gelembung.tampil(self, holo[n].global_position + Vector2(0, -40), n.to_upper(), teks, dur, WARNA[n], "bubble")
	while is_instance_valid(g):
		await get_tree().process_frame

func _ucap_nara(teks: String, dur := 3.0) -> void:
	if _nara == null:
		return
	_nara.bicara(teks, dur)
	await get_tree().process_frame
	while _nara.sibuk():
		await get_tree().process_frame

func _ucap_alya(teks: String, dur := 3.0) -> void:
	if _alya:
		await _alya.bicara(teks, dur)

func _kesaksian_teks(n: String) -> String:
	if n == "Jagat" and not jagat_terbuka:
		return "?"
	var s: String = SET[set_aktif]["k"][n]
	return " / ".join(Array(s.split("")))

func _perbarui_lempeng() -> void:
	for n in NAMA:
		lempeng_label[n].text = _kesaksian_teks(n)

# ------------------------------------------------------------------ alur
func _pembukaan() -> void:
	_sibuk = true
	_kunci_pemain(true)
	# kamera sinematik: perlihatkan seluruh balairung saat Majelis muncul
	var cam_sin := Camera2D.new()
	cam_sin.position = Vector2(LEBAR / 2.0, 90)
	cam_sin.zoom = Vector2(0.6, 0.6)
	add_child(cam_sin)
	cam_sin.make_current()
	await get_tree().create_timer(0.8).timeout
	for n in NAMA:
		create_tween().tween_property(holo[n], "modulate:a", 1.0, 0.5)
		await get_tree().create_timer(0.35).timeout
	await _ucap_holo("Adikara", "Kami Majelis Penjaga Balairung Lima Nadi. Gerbang ini hanya terbuka bagi yang mampu membedakan kebenaran dan kepentingan.", 3.4)
	for n in NAMA:
		if n == "Jagat":
			await _ucap_holo(n, "...", 1.5)
		else:
			var s: String = SET[set_aktif]["k"][n]
			await _ucap_holo(n, "Kunci berada di Gerbang " + " atau ".join(Array(s.split(""))) + ".", 2.4)
	_perbarui_lempeng()
	_spanduk.text = "THE LAW OF FIVE\nTepat dua dari lima kesaksian benar."
	await get_tree().create_timer(2.5).timeout
	_spanduk.text = ""
	var cam_p := _pemain.find_child("Camera2D", true, false) as Camera2D
	if cam_p:
		cam_p.make_current()
	cam_sin.queue_free()
	await _ucap_nara("Aku mencatat semua kesaksian. Tekan %s untuk melihat tabelnya." % PengaturanInput.teks("baca"), 2.8)
	await _ucap_nara("Aku bisa mencatat, tapi aku tidak bisa menilai mereka untukmu.", 2.8)     # E18
	await _ucap_alya("Jagat tidak mengatakan apa pun... Apa itu juga bagian dari permainannya?", 2.8)
	_sibuk = false
	_kunci_pemain(false)

# E17: tabel kesaksian (papan catatan Nara, bukan jawaban)
func buka_tabel() -> void:
	_kunci_pemain(true)
	var v := _isi(_tabel, "TABEL KESAKSIAN - catatan Nara   (R untuk menutup)")
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	v.add_child(grid)
	for h in ["", "A", "B", "C", "D", "Pulse?"]:
		_teks(grid, h, 8, Color(0.95, 0.8, 0.45))
	for n in NAMA:
		_teks(grid, n, 8, WARNA[n])
		for g in GERBANG:
			var isi := "?"
			if not (n == "Jagat" and not jagat_terbuka):
				isi = "O" if SET[set_aktif]["k"][n].contains(g) else "-"
			_teks(grid, isi)
		_teks(grid, "dibuka" if (n == "Jagat" and jagat_terbuka) else ("tersembunyi" if n == "Jagat" else "-"), 7, Color(0.6, 0.7, 0.75))
	_teks(v, "Aturan: tepat 2 dari 5 kesaksian benar.   Resonance Pulse tersisa: %d / 3" % pulse, 8, Color(0.75, 0.9, 0.88))
	if janji.size() > 0:
		var daftar: PackedStringArray = []
		for k in janji.keys():
			if not k.begins_with("_tolak_"):
				daftar.append("%s (Gerbang %s)" % [k, janji[k]])
		if daftar.size() > 0:
			_teks(v, "Janji Aksa: " + ", ".join(daftar), 7, Color(0.95, 0.65, 0.6))
	_tabel.visible = true

func buka_menu(n: String) -> void:
	_kunci_pemain(true)
	var v := _isi(_menu, "%s - %s" % [n.to_upper(), GELAR[n]])
	var pertama := _tombol(v, "Dengar kesaksian", _pilih_menu.bind("dengar", n))
	_tombol(v, "Gunakan Resonance Pulse (sisa %d)" % pulse, _pilih_menu.bind("pulse", n), pulse > 0)
	if n in ["Kirana", "Wira"] and not janji.has(n) and not janji.has("_tolak_" + n):
		_tombol(v, "Dengarkan tawaran perjanjian", _pilih_menu.bind("tawaran", n))
	_tombol(v, "Tutup", tutup_ui)
	_menu.visible = true
	pertama.grab_focus.call_deferred()

func _pilih_menu(aksi: String, n: String) -> void:
	tutup_ui()
	match aksi:
		"dengar": dengar(n)
		"pulse": gunakan_pulse(n)
		"tawaran": tawaran(n)
		"terima": terima_janji(n)
		"tolak": janji["_tolak_" + n] = true

func dengar(n: String) -> void:
	_sibuk = true
	if n == "Jagat" and not jagat_terbuka:
		await _ucap_holo(n, "...", 1.5)
		await _ucap_nara("Jagat tidak mau bersaksi. Mungkin ingatannya bisa dibuka dengan Resonansi.", 2.8)
	else:
		var s: String = SET[set_aktif]["k"][n]
		await _ucap_holo(n, "Kunci berada di Gerbang " + " atau ".join(Array(s.split(""))) + ".", 2.4)
		if n == "Adikara":
			await _ucap_holo(n, "A adalah pilihan paling aman. Lebih banyak kesaksian mendukungnya.", 2.8)
		elif n == "Wira":
			await _ucap_holo(n, "Secara teknis, Gerbang C adalah pilihan paling masuk akal.", 2.6)
		elif n == "Kirana" and not _kirana_sudah_merayu:
			_kirana_sudah_merayu = true          # E22: Kirana mencoba memanipulasi Nara
			await _ucap_holo(n, "AI-mu bisa membuka fragmen tanpa Pulse... jika kau mengizinkanku terhubung dengannya.", 3.2)
			await _ucap_nara("Tidak. Dia ingin masuk ke jaringanku, bukan membantumu.", 2.6)
	_sibuk = false

func gunakan_pulse(n: String) -> void:
	if pulse <= 0:
		return
	_sibuk = true
	pulse -= 1
	pulse_dipakai += 1
	var bunyi := AudioStreamPlayer.new()
	bunyi.stream = load("res://SFX/Interaction/resonance_charge_01.wav")
	add_child(bunyi)
	bunyi.play()
	create_tween().tween_property(holo[n], "modulate", Color(2, 2, 2, 1), 0.2)
	await get_tree().create_timer(0.3).timeout
	create_tween().tween_property(holo[n], "modulate", Color(1, 1, 1, 1), 0.4)
	if n == "Jagat":
		jagat_terbuka = true
		var s: String = SET[set_aktif]["k"]["Jagat"]
		_perbarui_lempeng()
		await _ucap_holo(n, "Baik. Kesaksianku: kunci berada di Gerbang " + " atau ".join(Array(s.split(""))) + ".", 3.0)
	else:
		var fr: String = FRAGMEN[n] if set_aktif == 0 else "Fragmen ingatan terpotong... hanya sebagian yang diperlihatkan."
		await _ucap_holo(n, "[Fragmen] " + fr, 3.6)
	if not _bayangan_kesadaran:                  # E21: bayangan rahasia Nara
		_bayangan_kesadaran = true
		await _ucap_holo("Sena", "Kau mengira kami rekaman? Kami rekonstruksi kesadaran.", 2.6)
		if _nara:
			_nara.berkedip()
		await get_tree().create_timer(1.0).timeout
		await _ucap_holo("Jagat", "Pendampingmu tampak mengenal tempat ini.", 2.4)
		await get_tree().create_timer(0.8).timeout
		await _ucap_alya("Nara...?", 1.4)
	_sibuk = false

func tawaran(n: String) -> void:
	_kunci_pemain(true)
	var g := "B" if n == "Kirana" else "C"
	var v := _isi(_menu, "PERJANJIAN - " + n.to_upper())
	if n == "Kirana":
		_teks(v, "\"Berjanjilah memilih Gerbang B. Sebagai gantinya kuberikan satu fragmen tanpa Pulse.\"")
	else:
		_teks(v, "\"Dukung teoriku: pilih Gerbang C. Akan kubuka satu fragmen tanpa Pulse.\"")
	var t := _tombol(v, "Terima (berjanji memilih %s)" % g, _pilih_menu.bind("terima", n))
	_tombol(v, "Tolak", _pilih_menu.bind("tolak", n))
	_menu.visible = true
	t.grab_focus.call_deferred()

func terima_janji(n: String) -> void:
	janji[n] = "B" if n == "Kirana" else "C"
	_sibuk = true
	await _ucap_holo(n, "Bijak. Aku akan mengingat janjimu.", 2.0)
	var fr: String = FRAGMEN[n] if set_aktif == 0 else "Fragmen ingatan terpotong... hanya sebagian yang diperlihatkan."
	await _ucap_holo(n, "[Fragmen] " + fr, 3.6)
	_sibuk = false

# ------------------------------------------------------------------ putusan
var _pilih_gerbang := ""
var _pilih_holo: Array = []

func buka_putusan() -> void:
	_kunci_pemain(true)
	_pilih_gerbang = ""
	_pilih_holo = []
	var v := _isi(_putusan, "PUTUSAN AKHIR")
	_teks(v, "Gerbang mana yang menyimpan inti akses?")
	var hg := HBoxContainer.new()
	v.add_child(hg)
	var grup := ButtonGroup.new()
	for g in GERBANG:
		var b := Button.new()
		b.text = "  " + g + "  "
		b.toggle_mode = true
		b.button_group = grup
		b.add_theme_font_size_override("font_size", 9)
		b.pressed.connect(_pilih_gerbang_set.bind(g))
		hg.add_child(b)
	_teks(v, "Dua hologram mana yang kesaksiannya benar?")
	var hh := HBoxContainer.new()
	v.add_child(hh)
	for n in NAMA:
		var c := CheckBox.new()
		c.text = n
		c.add_theme_font_size_override("font_size", 8)
		c.toggled.connect(_centang.bind(n, c))
		hh.add_child(c)
	var hb := HBoxContainer.new()
	v.add_child(hb)
	var ok := Button.new()
	ok.text = "Putuskan"
	ok.add_theme_font_size_override("font_size", 9)
	ok.pressed.connect(_tekan_putuskan)
	hb.add_child(ok)
	var batal := Button.new()
	batal.text = "Batal"
	batal.add_theme_font_size_override("font_size", 9)
	batal.pressed.connect(tutup_ui)
	hb.add_child(batal)
	_putusan.visible = true
	hg.get_child(0).grab_focus.call_deferred()

func _tekan_putuskan() -> void:
	if _pilih_gerbang != "" and _pilih_holo.size() == 2:
		tutup_ui()
		putuskan(_pilih_gerbang, _pilih_holo.duplicate())

func _pilih_gerbang_set(g: String) -> void:
	_pilih_gerbang = g

func _centang(on: bool, n: String, c: CheckBox) -> void:
	if on:
		if _pilih_holo.size() >= 2:
			c.set_pressed_no_signal(false)
			return
		_pilih_holo.append(n)
	else:
		_pilih_holo.erase(n)

func putuskan(gerbang: String, dua: Array) -> void:
	_sibuk = true
	_kunci_pemain(true)
	var s: Dictionary = SET[set_aktif]
	var benar: bool = gerbang == s["jawaban"] and dua.size() == 2 and s["benar"].has(dua[0]) and s["benar"].has(dua[1])
	_konsol.texture = load(IMG + ("konsol_aktif.png" if benar else "konsol_mati.png"))
	var bunyi := AudioStreamPlayer.new()
	bunyi.stream = load("res://SFX/Interaction/" + ("resonance_success.wav" if benar else "resonance_fail.wav"))
	add_child(bunyi)
	bunyi.play()
	if not benar:
		salah += 1
		_spanduk.text = "GERBANG MENOLAK KEPUTUSAN"
		await get_tree().create_timer(1.6).timeout
		_spanduk.text = ""
		await _pengkhianatan(gerbang)
		if salah == 1:                           # E20: petunjuk bertahap
			petunjuk = 1
			await _ucap_nara("Aturannya tepat dua. Bukan 'paling banyak'.", 2.8)
		elif salah == 2:
			petunjuk = 2
			await _ucap_nara("Coba hitung kesaksian yang benar untuk tiap gerbang, satu per satu.", 3.0)
			await _acak_ulang()
		else:
			await _acak_ulang()
		_sibuk = false
		_kunci_pemain(false)
		return
	await _pengkhianatan(gerbang)
	selesai = true
	var nilai := "PERFECT VERDICT" if (salah == 0 and petunjuk == 0) else ("CLEAR" if salah <= 1 else "ORDINARY CLEAR")
	_spanduk.text = nilai
	for n in s["benar"]:
		create_tween().tween_property(lempeng_label[n], "modulate", Color(2.2, 2.2, 2.2), 0.4)
	await _ucap_holo(s["benar"][1], "Kau memilih kami?", 1.8)
	await get_tree().create_timer(0.3).timeout
	_gerbang.texture = load(IMG + "gerbang_buka.png")
	create_tween().tween_property(get_node("SinarLorong"), "energy", 0.9, 1.6)
	var tw := create_tween()
	tw.tween_property(_daun, "position:y", _daun.position.y - 120.0, 1.4)
	tw.parallel().tween_property(_daun, "modulate:a", 0.0, 1.4)
	for c in get_children():
		if c is StaticBody2D and c.position.x > 960.0 and c.position.x < 1000.0:
			c.queue_free()
	if _nara:
		_nara.menyala_penuh()                    # E23
	await _ucap_nara("Aksa... jalur energi mulai stabil.", 2.6)
	await _ucap_holo("Jagat", "Jangan pernah membawa kepercayaan ke tempat yang hanya membutuhkan penalaran.", 3.4)
	await _ucap_alya("Jadi sejak awal mereka sengaja membuat kita saling mencurigai?", 2.8)
	if pulse_dipakai <= 1:
		_spanduk.text = nilai + "\nBonus: fragmen arsip Kota Ananta ditemukan"
	_sibuk = false
	_kunci_pemain(false)

func _pengkhianatan(gerbang: String) -> void:
	for n in janji.keys():
		if n.begins_with("_tolak_"):
			continue
		if janji[n] != gerbang:
			await _ucap_holo(n, "Kau berjanji memilih Gerbang %s. Ternyata kau sama saja dengan yang lain." % janji[n], 2.8)
	var sisa := {}
	for k in janji.keys():
		if k.begins_with("_tolak_"):
			sisa[k] = true
	janji = sisa

func _acak_ulang() -> void:
	set_aktif = (set_aktif + 1) % SET.size()
	jagat_terbuka = false
	pulse = max(pulse, 1)                         # minimal 1 Pulse agar kesaksian Jagat tetap bisa dibuka
	_spanduk.text = "Kesaksian diacak ulang"
	for n in NAMA:
		create_tween().tween_property(holo[n], "modulate:a", 0.2, 0.3)
	await get_tree().create_timer(0.6).timeout
	_perbarui_lempeng()
	for n in NAMA:
		create_tween().tween_property(holo[n], "modulate:a", 1.0, 0.3)
	_spanduk.text = ""
	await _ucap_holo("Adikara", "Kesaksian baru telah dibekukan. Hitung lagi, jika kau mampu.", 2.6)
