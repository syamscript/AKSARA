# Layar teks Prolog (gaya "layar hitam / novel teks"): baris muncul satu per satu dengan efek mesin tik,
# nama tokoh berwarna, baris lama meredup. Dipakai Prolog Adegan 1-2 (prolog_inti.gd).
#
# Format entri naskah (Array[String]):
#   "#TEKS"              kartu judul di tengah layar (halaman dikosongkan dulu)
#   "~TEKS"              arahan/narasi (abu-abu, miring, dalam kurung siku)
#   "NAMA|TEKS"          dialog; "NAMA|TEKS|(catatan)" menambah catatan cara bicara di samping nama
#   "!musik:KUNCI"       putar musik (lihat MUSIK) / "!musik:henti"
#   "!bunyi:KUNCI"       efek suara (lihat BUNYI)
#   "!kilat:merah|putih" kilatan layar
#   "!halaman"           halaman baru
#   "!jeda:DETIK"        jeda
# Kendali: [E] / [Enter] / klik = lanjut (saat mengetik: tampilkan baris penuh). Tahan [E] = lewati (sinematik.gd).
extends CanvasLayer

signal selesai

const FONT_TEKS := preload("res://Umum/Font/PixelifySans.ttf")
const FONT_NAMA := preload("res://Umum/Font/PixelifySans.ttf")
const BLIP := [preload("res://SFX/UI/dialog_blip_01.wav"), preload("res://SFX/UI/dialog_blip_02.wav")]

const MUSIK := {
	"architect": "res://AKSARA_Musik/AKSARA_Musik/BGM/boss_architect.ogg",
	"lagu": "res://AKSARA_Musik/AKSARA_Musik/BGM/bab0_prolog_saranjana.ogg",
}
const BUNYI := {
	"tetes": "res://SFX/Resonansi/resonance_note_5.wav",
	"langkah": "res://SFX/Player/footstep_concrete_01.wav",
	"pintu": "res://SFX/Environment/blast_door.wav",
	"nada": "res://SFX/Resonansi/resonance_activate.wav",
	"aksara": "res://SFX/Resonansi/resonance_note_3.wav",
	"pindai": "res://SFX/Interaction/scanner_sweep.wav",
	"tangis": "res://SFX/Resonansi/resonance_note_5.wav",
	"relay": "res://SFX/UI/glitch_02.wav",
	"potong": "res://SFX/Environment/electric_zap_01.wav",
	"runtuh": "res://SFX/Environment/rubble_fall_01.wav",
	"tembak": "res://SFX/Combat/enemy_shot_01.wav",
	"sapu": "res://SFX/Combat/energy_hit_metal_01.wav",
	"desis": "res://SFX/Interaction/door_open_01.wav",
	"bilah": "res://SFX/Combat/energy_swing_02.wav",
	"lift": "res://SFX/Environment/blast_door.wav",
}
const WARNA_NAMA := {
	"RATRI": Color("f0c878"), "DIRGA": Color("96d2ff"), "SEKAR": Color("ffa0be"), "ARON": Color("8cf0c8"),
	"WULAN": Color("c8a8ff"), "BIMO": Color("ffb070"), "SAGARA": Color("f5e6b4"), "SISTEM": Color("ff5a5a"),
	"LOG": Color("8ab8c0"),
}
const WARNA_TEKS := Color(0.88, 0.9, 0.93)
const WARNA_NARASI := Color(0.62, 0.68, 0.74)
const KECEPATAN := 42.0          # huruf per detik
const TINGGI_HALAMAN := 236.0
const LEBAR := 464.0
const BATAS_TAP := 0.35          # [E] ditahan lebih lama dari ini = untuk melewati, bukan lanjut

var musik: AudioStreamPlayer
var _halaman: VBoxContainer
var _petunjuk: Label
var _latar: ColorRect
var _berhenti := false
var _lanjut := false
var _tekan_e := -1.0


func _ready() -> void:
	layer = 20
	_latar = ColorRect.new()
	_latar.color = Color(0.024, 0.031, 0.047)
	_latar.size = Vector2(576, 324)
	_latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_latar)
	_halaman = VBoxContainer.new()
	_halaman.position = Vector2(56, 40)
	_halaman.size = Vector2(LEBAR, TINGGI_HALAMAN)
	_halaman.add_theme_constant_override("separation", 7)
	add_child(_halaman)
	_petunjuk = Label.new()
	_petunjuk.text = "%s lanjut" % PengaturanInput.teks("lanjut")
	_petunjuk.position = Vector2(440, 296)
	_petunjuk.size = Vector2(120, 10)
	_petunjuk.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_petunjuk.add_theme_font_override("font", FONT_NAMA)
	_petunjuk.add_theme_font_size_override("font_size", 11)
	_petunjuk.add_theme_color_override("font_color", Color(0.45, 0.5, 0.55))
	_petunjuk.visible = false
	add_child(_petunjuk)
	musik = AudioStreamPlayer.new()
	musik.volume_db = -60.0
	add_child(musik)


## Atur kepekatan latar (dipakai saat video/parallax latar prolog aktif).
func atur_alpha_latar(alpha: float) -> void:
	if _latar != null:
		_latar.color.a = clampf(alpha, 0.0, 1.0)


## Hentikan pemutaran (dipakai saat pemain menahan [E] untuk melewati).
func hentikan() -> void:
	_berhenti = true
	_lanjut = true


func mainkan(naskah: Array) -> void:
	for e in naskah:
		if _berhenti:
			break
		var s: String = e
		if s.begins_with("#"):
			await _kartu_judul(s.substr(1))
		elif s.begins_with("~"):
			await _baris("", s.substr(1), "", true)
		elif s.begins_with("!"):
			await _perintah(s.substr(1))
		else:
			var p := s.split("|")
			await _baris(p[0], p[1], p[2] if p.size() > 2 else "", false)
	selesai.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed):
		_lanjut = true
	elif event.is_action_pressed("interaksi") and not event.is_echo():
		_tekan_e = Time.get_ticks_msec() / 1000.0
	elif event.is_action_released("interaksi") and _tekan_e >= 0.0:
		if Time.get_ticks_msec() / 1000.0 - _tekan_e < BATAS_TAP:
			_lanjut = true
		_tekan_e = -1.0


func _tunggu(d: float) -> void:
	await get_tree().create_timer(d, false).timeout


func _tunggu_lanjut() -> void:
	_lanjut = false
	_petunjuk.visible = true
	while not _lanjut:
		_petunjuk.modulate.a = 0.55 + 0.45 * sin(Time.get_ticks_msec() / 220.0)
		await get_tree().process_frame
	_petunjuk.visible = false
	_lanjut = false


func _kosongkan() -> void:
	if _halaman.get_child_count() == 0:
		return
	var tw := create_tween()
	tw.tween_property(_halaman, "modulate:a", 0.0, 0.3)
	await tw.finished
	for c in _halaman.get_children():
		c.queue_free()
	await get_tree().process_frame
	_halaman.modulate.a = 1.0


func _kartu_judul(teks: String) -> void:
	await _kosongkan()
	var l := Label.new()
	l.text = teks
	l.size = Vector2(576, 324)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", FONT_NAMA)
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color(0.75, 0.88, 0.9))
	l.modulate.a = 0.0
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.9)
	await tw.finished
	await _tunggu(1.6)
	tw = create_tween()
	tw.tween_property(l, "modulate:a", 0.0, 0.8)
	await tw.finished
	l.queue_free()


func _perintah(p: String) -> void:
	var bagian := p.split(":")
	var kunci: String = bagian[1] if bagian.size() > 1 else ""
	match bagian[0]:
		"halaman":
			await _kosongkan()
		"jeda":
			await _tunggu(float(kunci))
		"bunyi":
			_bunyi(load(BUNYI[kunci]))
		"musik":
			if kunci == "henti":
				create_tween().tween_property(musik, "volume_db", -60.0, 1.5)
			else:
				musik.stream = load(MUSIK[kunci])
				musik.volume_db = -40.0
				musik.play()
				create_tween().tween_property(musik, "volume_db", -12.0, 2.0)
		"kilat":
			_kilat(Color(1, 0.25, 0.2, 0.75) if kunci == "merah" else Color(1, 1, 1, 0.9))


func _bunyi(s: AudioStream, db := -8.0) -> void:
	var a := AudioStreamPlayer.new()
	a.stream = s
	a.volume_db = db
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)


func _kilat(w: Color) -> void:
	var r := ColorRect.new()
	r.color = w
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.6)
	tw.tween_callback(r.queue_free)


func _baris(nama: String, teks: String, catatan: String, narasi: bool) -> void:
	# baris lama meredup
	for c in _halaman.get_children():
		c.modulate.a = 1.0
	var kotak := HBoxContainer.new()
	kotak.add_theme_constant_override("separation", 8)
	var isi := RichTextLabel.new()
	isi.bbcode_enabled = true
	isi.fit_content = true
	isi.scroll_active = false
	isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	isi.add_theme_font_override("normal_font", FONT_TEKS)
	isi.add_theme_font_override("italics_font", FONT_TEKS)
	isi.add_theme_font_size_override("normal_font_size", 11)
	isi.add_theme_font_size_override("italics_font_size", 11)
	if narasi:
		isi.add_theme_color_override("default_color", WARNA_NARASI)
		isi.text = "[lb]" + teks.replace("[", "[lb]") + "]"
	else:
		var kepala := nama.split(" ")[0]
		var lbl := Label.new()
		lbl.custom_minimum_size = Vector2(92, 0)
		lbl.text = nama + ("\n" + catatan if catatan != "" else "")
		lbl.add_theme_font_override("font", FONT_NAMA)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", WARNA_NAMA.get(kepala, Color(0.8, 0.85, 0.9)))
		kotak.add_child(lbl)
		isi.add_theme_color_override("default_color", WARNA_NAMA["SISTEM"] if kepala == "SISTEM" else WARNA_TEKS)
		isi.text = teks.replace("[", "[lb]")
	kotak.add_child(isi)
	isi.visible_characters = 0
	# halaman penuh -> halaman baru
	await get_tree().process_frame
	_halaman.add_child(kotak)
	await get_tree().process_frame
	if _halaman.get_combined_minimum_size().y > TINGGI_HALAMAN and _halaman.get_child_count() > 1:
		_halaman.remove_child(kotak)
		await _kosongkan()
		_halaman.add_child(kotak)
	# efek mesin tik
	var total := isi.get_total_character_count()
	var t := 0.0
	var tampil := 0
	_lanjut = false
	while tampil < total and not _lanjut:
		t += get_process_delta_time() * (KECEPATAN * (1.6 if narasi else 1.0) * float(Engine.get_meta("kecepatan_teks", 1.0)))
		var baru := mini(total, int(t))
		if not narasi and baru / 3 != tampil / 3:
			_bunyi(BLIP[randi() % 2], -22.0)
		tampil = baru
		isi.visible_characters = tampil
		await get_tree().process_frame
	isi.visible_characters = -1
	if _berhenti:
		return
	await _tunggu_lanjut()
