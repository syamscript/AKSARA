# FIGHT MODE Bab 1: pertarungan mengetik memakai CombatManager (Script/Combat/combat_manager.gd).
# Keyboard: ketik huruf A-Z. Controller: tekan urutan arah panah D-Pad (gaya Ayo Dance).
# Tampilan mengikuti gaya prompt Bab 1 (kotak gelap, chip, teks krem): kata di tengah atas, nyawa Aksa (3 hati) di kanan atas; nyawa musuh tidak ditampilkan (mati di serangan ke-3).
# Dipakai Adegan 3 (latihan) & Adegan 4.
#   var hasil = await FightMode.buat(self).mulai(pemain, golem, {opsi})   -> true bila monster kalah
# Opsi: kata_bertahan ("TANGKIS"), kata_serang (["PUKUL", "HANTAM"]), hp_monster (3), hp_pemain (3), durasi (3.0),
#       tanpa_kalah (false = kalah -> ulangi monster yang sama),
#       gerak_hindar (true = saat kata bertahan berhasil Aksa mundur sesaat lalu maju lagi; dipakai untuk HINDAR).
# Selama Fight Mode, input mengetik tidak memicu tombol lain.
extends CanvasLayer


const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const PapanArah = preload("res://Script/Combat/papan_arah.gd")
const BUNYI_BENAR := preload("res://SFX/UI/dialog_blip_01.wav")
const BUNYI_SALAH := preload("res://SFX/UI/error_02.wav")
const WARNA_TEKS := Color(0.96, 0.91, 0.68)
const WARNA_TOMBOL := Color(0.45, 0.92, 0.88)
const WARNA_BENAR := Color(0.45, 1.0, 0.55)
const GerakAman = preload("res://Umum/Gerak/gerak_aman.gd")
const JARAK_HINDAR := 56.0             # px mundur saat HINDAR berhasil (opsi gerak_hindar)
const KAMERA_TURUN := 40.0
const SCENE_MENU := "res://Scene/opening.tscn"
const FONT_JUDUL := preload("res://Umum/Font/pixelify_judul.tres")   # font judul AKSARA di menu

var manager: CombatManager
var aktif := false
var gagal_pertama := true
var _pemain: CharacterBody2D
var _monster: Node2D
var _kam: Camera2D
var _kam_y := 0.0
var _opsi := {}
var _kotak: PanelContainer
var _kata: RichTextLabel
var _waktu: ColorRect
var _waktu_latar: ColorRect
var _hp_aksa: HBoxContainer
var _baris_aksa: Control
var _salah_t := 0.0
var _hasil_terakhir := true
var _menghindar := false
var _papan_arah
var _info_papan_arah: Label
var _sumbu_netral := true

static func buat(induk: Node) -> CanvasLayer:
	var f = load("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/fight_mode.gd").new()
	f.layer = 46
	induk.get_tree().current_scene.add_child(f)
	return f

func _ready() -> void:
	add_to_group("dialog_otomatis")      # selama Fight Mode aktif, gelembung dialog tetap hilang otomatis
	manager = CombatManager.new()
	manager.baca_keyboard = false
	add_child(manager)
	manager.turn_started.connect(func(_t, _p, _w) -> void:
		_sumbu_netral = true
		_gambar_kata())
	manager.typed_changed.connect(func(_i) -> void:
		_gambar_kata())
	manager.input_error.connect(func(_a, _b) -> void:
		_salah_t = 0.25
		_bunyi(BUNYI_SALAH, -16.0)
		if _papan_arah != null:
			_papan_arah.salah()
		_gambar_kata())
	manager.hp_changed.connect(func(_p, _m) -> void: _gambar_hp())
	manager.word_resolved.connect(func(ok, _f, _w) -> void: _hasil_terakhir = ok)
	manager.word_resolved.connect(_selesai_kata)
	_bangun_ui()
	PengaturanInput.mode_berubah.connect(func(_m: String) -> void: _tampilkan_papan_arah(aktif))
	visible = false

## Mulai pertarungan; selesai (await) saat monster kalah. Kalah = ulangi otomatis (kecuali tanpa_kalah).
func mulai(pemain: CharacterBody2D, monster: Node2D, opsi := {}) -> bool:
	_pemain = pemain
	_monster = monster
	_opsi = opsi
	manager.kata_bertahan = opsi.get("kata_bertahan", "DEFENSE")
	var serang: Array[String] = []
	for k in opsi.get("kata_serang", ["PUKUL", "HANTAM"]):
		serang.append(str(k))
		
	manager.kata_serang = serang
	manager.hp_monster_maks = opsi.get("hp_monster", 3)
	manager.hp_pemain_maks = opsi.get("hp_pemain", 3)
	manager.phase_duration = opsi.get("durasi", 1.0)
	manager.tanpa_kalah = opsi.get("tanpa_kalah", false)
	manager.tanpa_kalah = false
	_pemain.set("terkunci", true)              # huruf A/D dll. tidak boleh menggerakkan Aksa
	_pasang_pukulan()
	if _pemain.has_method("bangkit"):
		_pemain.bangkit()
	_pemain.velocity = Vector2.ZERO
	_hadapkan()
	_kam = _pemain.get_node_or_null("Camera2D") as Camera2D
	if _kam:
		_kam_y = _kam.position.y
		create_tween().tween_property(_kam, "position:y", _kam_y + KAMERA_TURUN, 0.35)
	visible = true
	await _pemberitahuan()                     # peringatan dulu, input ketik baru aktif setelahnya
	aktif = true
	_tampilkan_papan_arah(true)

	while true:
		manager.start_combat()
		_gambar_hp()
		var menang: bool = await manager.combat_ended
		if menang:
			break
		# kalah: Aksa terdesak, lalu ulangi lawan yang sama (tanpa kehilangan kemajuan adegan)
		aktif = false
		if _pemain.has_method("tumbang"):
			_pemain.tumbang()
		var pilihan: String = await _pilihan_kalah()
		if pilihan == "menu":
			_pemain.set("mode_fight", false)
			Engine.time_scale = 1.0
			var tree := get_tree()                        # simpan: node ini keluar dari tree saat scene diganti
			tree.change_scene_to_file(SCENE_MENU)
			while true:                                   # adegan ini akan dibuang bersama scene lama
				await tree.process_frame
		if _pemain.has_method("bangkit"):
			_pemain.bangkit()
		aktif = true
		_tampilkan_papan_arah(true)
	aktif = false
	visible = false
	if is_instance_valid(_kam):
		create_tween().tween_property(_kam, "position:y", _kam_y, 0.35)
	if is_instance_valid(_monster) and _monster.has_method("tumbang"):
		if is_instance_valid(_pemain):
			_pemain.set("mode_fight", false)
		_monster.tumbang()
	_tampilkan_papan_arah(false)
	return true

## Kalah: panel "AKSA TUMBANG" dengan pilihan Coba Lagi / Kembali ke Menu (teks BUKAN dari naskah).
func _pilihan_kalah() -> String:
	_tampilkan_papan_arah(false)
	if Engine.has_meta("dialog_otomatis"):
		await get_tree().create_timer(0.5).timeout       # uji otomatis: langsung coba lagi
		return "coba"
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	if is_instance_valid(_kotak):
		_kotak.visible = false                       # kotak "Ketik" disembunyikan selama panel tampil
	var redup := ColorRect.new()                      # latar layar penuh: gelap kemerahan di belakang panel
	redup.color = Color(0.05, 0.01, 0.02, 0.72)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	redup.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(redup)
	redup.modulate.a = 0.0
	create_tween().tween_property(redup, "modulate:a", 1.0, 0.4)
	var latar := PanelContainer.new()
	var gaya_panel := _gaya(Color(0.03, 0.05, 0.08, 0.94))
	gaya_panel.border_color = Color(0.95, 0.4, 0.35, 0.9)
	gaya_panel.set_border_width_all(1)
	gaya_panel.content_margin_left = 16
	gaya_panel.content_margin_right = 16
	gaya_panel.content_margin_top = 10
	gaya_panel.content_margin_bottom = 10
	latar.add_theme_stylebox_override("panel", gaya_panel)
	var wadah := VBoxContainer.new()
	wadah.alignment = BoxContainer.ALIGNMENT_CENTER
	wadah.add_theme_constant_override("separation", 8)
	var judul := _label("AKSA TUMBANG", 14, Color(0.98, 0.55, 0.5))
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_override("font", FONT_JUDUL)
	judul.add_theme_font_size_override("font_size", 22)
	wadah.add_child(judul)
	var baris := HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 12)
	var hasil := [""]
	var btn_coba := _tombol_pilihan("Coba Lagi", Color(0.45, 1.0, 0.8, 0.9))
	var btn_menu := _tombol_pilihan("Kembali ke Menu", Color(0.55, 0.92, 0.86, 0.85))
	btn_coba.pressed.connect(func() -> void: hasil[0] = "coba")
	btn_menu.pressed.connect(func() -> void: hasil[0] = "menu")
	baris.add_child(btn_coba)
	baris.add_child(btn_menu)
	wadah.add_child(baris)
	latar.add_child(wadah)
	tengah.add_child(latar)
	add_child(tengah)
	tengah.modulate.a = 0.0
	create_tween().tween_property(tengah, "modulate:a", 1.0, 0.4)
	# Fokus di panel, bukan tombol: Spasi/Enter (kebiasaan memajukan dialog / lompat) dulu langsung
	# memicu "Coba Lagi" sehingga panel hilang sebelum pemain sempat memilih. Panah = pindah fokus.
	latar.focus_mode = Control.FOCUS_ALL
	latar.focus_neighbor_left = latar.get_path_to(btn_coba)
	latar.focus_neighbor_top = latar.get_path_to(btn_coba)
	latar.focus_neighbor_right = latar.get_path_to(btn_menu)
	latar.focus_neighbor_bottom = latar.get_path_to(btn_menu)
	latar.grab_focus()
	while hasil[0] == "":
		await get_tree().process_frame
	tengah.queue_free()
	redup.queue_free()
	if is_instance_valid(_kotak):
		_kotak.visible = true
	return hasil[0]

func _tombol_pilihan(teks: String, warna_tepi: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", FONT_JUDUL)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.96))
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.04, 0.07, 0.1, 0.9)
	gaya.border_color = warna_tepi
	gaya.set_border_width_all(1)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 12
	gaya.content_margin_right = 12
	gaya.content_margin_top = 5
	gaya.content_margin_bottom = 5
	var sorot := gaya.duplicate() as StyleBoxFlat
	sorot.bg_color = Color(0.09, 0.16, 0.22, 0.95)
	b.add_theme_stylebox_override("normal", gaya)
	b.add_theme_stylebox_override("hover", sorot)
	b.add_theme_stylebox_override("focus", sorot)
	b.add_theme_stylebox_override("pressed", sorot)
	return b

## Peringatan di layar sesaat sebelum pertarungan dimulai (teks BUKAN dari naskah).
func _pemberitahuan() -> void:
	var tengah := CenterContainer.new()
	tengah.set_anchors_preset(Control.PRESET_FULL_RECT)
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	var gaya := _gaya(Color(0.02, 0.03, 0.05, 0.92))
	gaya.border_color = Color(0.95, 0.55, 0.4, 0.9)
	gaya.set_border_width_all(1)
	gaya.content_margin_left = 14
	gaya.content_margin_right = 14
	gaya.content_margin_top = 8
	gaya.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", gaya)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	var judul := _label("PERTARUNGAN DIMULAI", 14, Color(0.98, 0.7, 0.45))
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.add_theme_font_override("font", FONT_JUDUL)
	v.add_child(judul)
	var sub := _label("Bersiaplah menekan panah, Aksa" if PengaturanInput.apakah_controller() else "Bersiaplah mengetik, Aksa", 8, WARNA_TEKS)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	panel.add_child(v)
	tengah.add_child(panel)
	add_child(tengah)
	tengah.modulate.a = 0.0
	create_tween().tween_property(tengah, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(4.0).timeout
	await create_tween().tween_property(tengah, "modulate:a", 0.0, 0.4).finished
	tengah.queue_free()

func _pasang_pukulan() -> void:
	_pemain.set("terkunci", true)              # huruf A/D dll. tidak boleh menggerakkan Aksa
	_pemain.set("mode_fight", true)            # pose diam selama bertarung = animasi "fight"
	if _pemain.has_method("bangkit"):
		_pemain.bangkit()

func hentikan() -> void:
	aktif = false
	_tampilkan_papan_arah(false)
	if is_instance_valid(_kam):
		_kam.position.y = _kam_y
	manager.hentikan()
	visible = false

func _process(delta: float) -> void:
	if not visible:
		return
	_waktu.size.x = 150.0 * manager.get_time_ratio()
	_waktu.color = Color(1.0, 0.45, 0.35) if manager.get_time_ratio() < 0.3 else WARNA_TOMBOL
	if _salah_t > 0.0:
		_salah_t -= delta
		if _salah_t <= 0.0:
			_gambar_kata()

func _input(e: InputEvent) -> void:
	if not aktif:
		return
	# Mode controller: D-Pad / stik kiri mengetik urutan arah panah (bukan huruf).
	if PengaturanInput.apakah_controller():
		var arah := ""
		if e is InputEventJoypadButton and e.pressed:
			match e.button_index:
				JOY_BUTTON_DPAD_UP:
					arah = "atas"
				JOY_BUTTON_DPAD_DOWN:
					arah = "bawah"
				JOY_BUTTON_DPAD_LEFT:
					arah = "kiri"
				JOY_BUTTON_DPAD_RIGHT:
					arah = "kanan"
		elif e is InputEventJoypadMotion:
			arah = _arah_sumbu(e)
		if arah != "":
			get_viewport().set_input_as_handled()
			var sebelum := manager.typed_index
			manager.type_arah(arah)
			if manager.typed_index > sebelum:
				_bunyi(BUNYI_BENAR, -20.0)
		return
	if e is InputEventKey and e.pressed and not e.echo and e.unicode > 0:
		var c := String.chr(e.unicode).to_upper()
		if c >= "A" and c <= "Z":
			get_viewport().set_input_as_handled()
			var sebelum := manager.typed_index
			manager.type_character(c)
			if manager.typed_index > sebelum:
				_bunyi(BUNYI_BENAR, -20.0)

## Ubah gerakan stik kiri menjadi satu arah per dorongan (butuh netral dulu
## sebelum arah berikutnya, agar tidak mengetik berulang saat stik ditahan).
func _arah_sumbu(e: InputEventJoypadMotion) -> String:
	if e.axis != JOY_AXIS_LEFT_X and e.axis != JOY_AXIS_LEFT_Y:
		return ""
	if absf(e.axis_value) < 0.35:
		_sumbu_netral = true
		return ""
	if not _sumbu_netral:
		return ""
	_sumbu_netral = false
	if e.axis == JOY_AXIS_LEFT_X:
		return "kanan" if e.axis_value > 0.0 else "kiri"
	return "bawah" if e.axis_value > 0.0 else "atas"

# ------------------------------------------------------------------ hasil tiap kata
func _selesai_kata(berhasil: bool, fase: int, kata: String) -> void:
	if fase == CombatManager.Phase.DEFEND:
		if berhasil:
			if _opsi.get("gerak_hindar", false):
				_hindar_mundur()
			else:
				_aksi_pemain("block", 0.35, false)
			_serang_monster()
		else:
			_serang_monster()
			_kena_pemain()
	elif berhasil:
		var anim_serang := "kick" if kata == "HANTAM" else "punch"
		_aksi_pemain(anim_serang, 0.36, true)
		if is_instance_valid(_monster) and _monster.has_method("kena"):
			_monster.kena()
	else:
		_serang_monster()
		_kena_pemain()
	if not berhasil and manager.tanpa_kalah and gagal_pertama:
		gagal_pertama = false
		var nara = get_tree().get_first_node_in_group("nara")
		if nara:
			var pesan := "Tekan panahnya berurutan sebelum garis waktunya habis, Aksa." if PengaturanInput.apakah_controller() else "Ketik hurufnya berurutan sebelum garis waktunya habis, Aksa."
			nara.bicara(pesan, 3.2)   # BUKAN dari naskah

## HINDAR berhasil: Aksa melompat mundur menjauhi musuh (tetap menghadap musuh), sesaat, lalu maju lagi ke tempat semula.
func _hindar_mundur() -> void:
	if not (is_instance_valid(_pemain) and is_instance_valid(_monster)) or _menghindar:
		return
	_menghindar = true
	var x0 := _pemain.global_position.x
	var arah := -signf(_monster.global_position.x - (x0 + 70.0))   # menjauhi musuh
	if arah == 0.0:
		arah = -1.0
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D   # bayangan transparan seperti dash [Shift]
	var dx := GerakAman.dx_aman(_pemain, JARAK_HINDAR * arah)      # jangan menembus dinding
	var tw := _pemain.create_tween()
	tw.tween_property(_pemain, "global_position:x", x0 + dx, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if aksa:
		tw.parallel().tween_property(aksa, "modulate:a", 0.45, 0.08)
	tw.tween_interval(0.16)
	if aksa:
		tw.tween_property(aksa, "modulate:a", 1.0, 0.08)
	tw.tween_property(_pemain, "global_position:x", x0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_menghindar = false

func _aksi_pemain(nama: String, lama: float, maju: bool) -> void:
	if is_instance_valid(_pemain) and _pemain.has_method("mainkan_aksi"):
		_pemain.mainkan_aksi(nama, lama, maju)

func _serang_monster() -> void:
	if is_instance_valid(_monster) and _monster.has_method("serang_visual"):
		_monster.serang_visual()   

func _kena_pemain() -> void:
	_aksi_pemain("hit", 0.35, false)
	if is_instance_valid(_pemain) and _pemain.has_method("kedip_merah"):
		_pemain.kedip_merah()

func _hadapkan() -> void:
	if not (is_instance_valid(_pemain) and is_instance_valid(_monster)):
		return
	var kanan := _monster.global_position.x > _pemain.global_position.x + 70.0
	_pemain.set("facing", "kanan" if kanan else "kiri")
	var aksa := _pemain.get_node_or_null("Aksa") as AnimatedSprite2D
	if aksa:
		aksa.flip_h = not kanan
	if _monster.has_method("hadap"):
		_monster.hadap(-1.0 if kanan else 1.0)


# ------------------------------------------------------------------ tampilan
func _bangun_ui() -> void:
	var akar := Control.new()
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(akar)
	# nyawa Aksa: pojok kanan atas, 3 hati piksel (nyawa musuh sengaja tidak ditampilkan)
	var hp := PanelContainer.new()
	hp.add_theme_stylebox_override("panel", _gaya(Color(0.02, 0.03, 0.05, 0.78)))
	hp.anchor_left = 1.0
	hp.anchor_right = 1.0
	hp.offset_right = -8.0
	hp.offset_top = 8.0
	hp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(hp)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	hp.add_child(v)
	var judul := _label("FIGHT MODE", 7, Color(0.95, 0.82, 0.45))
	v.add_child(judul)
	_baris_aksa = _baris_hp("AKSA")
	_hp_aksa = _baris_aksa.get_child(1)
	v.add_child(_baris_aksa)
	# kata: tengah atas, di bawah bilah sinematik (tidak menutupi tokoh di lantai)
	_kotak = PanelContainer.new()
	_kotak.add_theme_stylebox_override("panel", _gaya(Color(0.02, 0.03, 0.05, 0.85)))
	_kotak.anchor_left = 0.5
	_kotak.anchor_right = 0.5
	_kotak.offset_top = 46.0
	_kotak.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_kotak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(_kotak)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 3)
	_kotak.add_child(isi)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 6)
	isi.add_child(h)
	_kata = RichTextLabel.new()
	_kata.bbcode_enabled = true
	_kata.fit_content = true
	_kata.autowrap_mode = TextServer.AUTOWRAP_OFF
	_kata.scroll_active = false
	_kata.custom_minimum_size = Vector2(84, 0)
	_kata.add_theme_font_size_override("normal_font_size", 14)
	_kata.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_kata)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(150, 3)
	isi.add_child(bar)
	_waktu_latar = ColorRect.new()
	_waktu_latar.color = Color(0.2, 0.22, 0.24)
	_waktu_latar.size = Vector2(150, 3)
	bar.add_child(_waktu_latar)
	_waktu = ColorRect.new()
	_waktu.color = WARNA_TOMBOL
	_waktu.size = Vector2(150, 3)
	bar.add_child(_waktu)
	_bangun_papan_arah(akar)

func _baris_hp(nama: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	var l := _label(nama, 7, WARNA_TEKS)
	l.custom_minimum_size = Vector2(30, 0)
	h.add_child(l)
	var kotak := HBoxContainer.new()
	kotak.add_theme_constant_override("separation", 3)
	h.add_child(kotak)
	return h

func _gambar_hp() -> void:
	_isi_hp(_hp_aksa, manager.player_hp, manager.hp_pemain_maks, Color(0.95, 0.35, 0.35))


func _isi_hp(wadah: HBoxContainer, isi: int, maks: int, warna: Color) -> void:
	for c in wadah.get_children():
		c.queue_free()
	for i in maks:
		var hati := Hati.new()
		hati.penuh = i < isi
		hati.warna = warna
		wadah.add_child(hati)

## Hati piksel 9x8 untuk nyawa Aksa (digambar dengan kode, tanpa aset).
class Hati extends Control:
	const POLA := [
		".XX...XX.",
		"XXXX.XXXX",
		"XXXXXXXXX",
		"XXXXXXXXX",
		".XXXXXXX.",
		"..XXXXX..",
		"...XXX...",
		"....X....",
	]
	var penuh := true
	var warna := Color(0.95, 0.3, 0.3)
	func _init() -> void:
		custom_minimum_size = Vector2(9, 8)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var isi := warna if penuh else Color(0.22, 0.2, 0.2)
		for y in POLA.size():
			var baris: String = POLA[y]
			for x in baris.length():
				if baris[x] == "X":
					draw_rect(Rect2(x, y, 1, 1), isi)
		if penuh:
			draw_rect(Rect2(2, 1, 1, 1), Color(1, 0.85, 0.85))   # kilau kecil

func _gambar_kata() -> void:
	_perbarui_arah()
	if manager.phase == CombatManager.Phase.FINISHED or manager.target_word == "":
		_kata.text = ""
		return
	var w := manager.target_word
	if manager.phase == CombatManager.Phase.TRANSITION:
		# jeda antar giliran: label tetap milik giliran yang baru selesai; warna sesuai hasilnya
		var warna := WARNA_BENAR if _hasil_terakhir else Color(1.0, 0.35, 0.31)
		_kata.text = "[center][color=#%s]%s[/color][/center]" % [warna.to_html(false), w]
		return
	if _salah_t > 0.0:
		_kata.text = "[center][color=#ff5a50]%s[/color][/center]" % w
		return
	var i := manager.indeks_tampilan()
	_kata.text = "[center][color=#%s]%s[/color][color=#%s]%s[/color][/center]" % [
		WARNA_BENAR.to_html(false), w.substr(0, i), WARNA_TEKS.to_html(false), w.substr(i)]

func _bangun_papan_arah(akar: Control) -> void:
	_info_papan_arah = _label("D-Pad kiri/kanan: tekan panah", 6, Color(0.7, 0.8, 0.85))
	_info_papan_arah.position = Vector2(168, 222)
	_info_papan_arah.size = Vector2(240, 10)
	_info_papan_arah.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_papan_arah.visible = false
	akar.add_child(_info_papan_arah)

	_papan_arah = PapanArah.new()
	_papan_arah.position = Vector2(168, 234)
	_papan_arah.size = Vector2(240, 26)
	_papan_arah.visible = false
	akar.add_child(_papan_arah)

func _perbarui_arah() -> void:
	if _papan_arah == null or manager == null:
		return
	if manager.phase == CombatManager.Phase.FINISHED or manager.target_word.is_empty():
		_papan_arah.atur([])
		return
	_papan_arah.atur(manager.daftar_arah(), manager.typed_index)

func _tampilkan_papan_arah(tampil: bool) -> void:
	if _papan_arah == null:
		return
	var controller := PengaturanInput.apakah_controller()
	_papan_arah.visible = tampil and controller
	if _info_papan_arah != null:
		_info_papan_arah.visible = tampil and controller
	if _papan_arah.visible:
		_perbarui_arah()

func _label(t: String, ukuran: int, warna: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _gaya(warna: Color) -> StyleBoxFlat:
	var g := StyleBoxFlat.new()
	g.bg_color = warna
	g.set_corner_radius_all(3)
	g.content_margin_left = 7
	g.content_margin_right = 7
	g.content_margin_top = 4
	g.content_margin_bottom = 4
	return g

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
