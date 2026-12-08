# ARENA PERFECT REFLECT (Bab 2 Adegan 3 & 5). Keputusan tim 7 Des 2026 (pengganti Mutan Adaptif / serigala kristal).
# Prototipe yang disetujui: penanda "C · bar ritme" + pilihan arah setelah perfect.
#
# GILIRAN BERGANTIAN (serangan tidak pernah bertabrakan):
#   Peludah meludah (jalur UDARA) -> bola selesai (dipantulkan / mengenai Aksa) -> jeda -> Penerjang menerjang (jalur
#   TANAH) -> selesai -> jeda -> ulang. Mutan yang sudah tumbang dilewati.
# PERFECT REFLECT (tombol Gelombang Resonansi: [Klik Kiri]/[K]):
#   - Bar ritme di bawah kaki Aksa: garis putih bergerak mengikuti bola; ZONA KUNING di ujung = celah perfect
#     (JENDELA detik terakhir sebelum bola mengenai tubuh).
#   - Tekan di zona kuning = PERFECT: bola tertahan di depan telapak, permainan berhenti sejenak dan Aksa MEMILIH ARAH:
#     [W]/[↑] = ke Peludah, [A]/[D]/[←]/[→] = ke Penerjang (atau klik mutannya). WAKTU_PILIH detik, habis = ke Peludah.
#     HP terakhir Peludah TERLINDUNG selama Penerjang masih berdiri (Peludah satu-satunya sumber bola).
#   - Anti-spam: tekan di luar zona = perisai pulih JEDA detik (bar abu-abu); menekan lagi selama pulih menambah
#     PENALTI detik. Menekan terus-menerus membuat perisai tidak pernah siap saat bola tiba -> Aksa terkena.
#   - Terkena bola / terjangan: nyawa Aksa berkurang 1 (hati, sama seperti Fight Mode Bab 1); 0 = panel
#     AKSA TUMBANG -> Coba Lagi (nyawa penuh, mutan hidup lagi di posisi awal) / Kembali ke Menu.
# Penanda, panah pilihan & teks umpan balik digambar script (bukan aset).
extends Node2D

signal mutan_tumbang(m)
signal semua_tumbang
signal perfect
signal aksa_terkena
signal ulang                  # adegan mereset hitungan/progres kecil setelah "Coba Lagi"

const Spora := preload("res://Bab2_RimbaNiskala/Umum_Bab2/spora_peludah.gd")
const Hati = preload("res://Umum/UI/hati.gd")
const PilihanKalah = preload("res://Umum/UI/pilihan_kalah.gd")
const FONT := preload("res://Umum/Font/Silkscreen-Regular.ttf")
const BUNYI_PERFECT := preload("res://SFX/Combat/shield.wav")
const BUNYI_NADA := preload("res://SFX/Resonansi/resonance_note_5.wav")
const BUNYI_GAGAL := preload("res://SFX/UI/error_01.wav")
const BUNYI_PILIH := preload("res://SFX/UI/select_01.wav")
const BUNYI_KENA_AKSA := preload("res://SFX/Player/hurt_02.wav")
const BUNYI_PECAH := preload("res://SFX/Environment/glass_crunch_01.wav")

const JENDELA := 0.18          # celah perfect (detik terakhir sebelum bola mengenai Aksa)
const JEDA := 0.55             # perisai pulih setelah tekanan yang meleset
const PENALTI := 0.25          # tambahan pulih bila ditekan lagi saat pulih (anti-spam)
const TERBANG := 1.3           # lama bola spora terbang
const WAKTU_PILIH := 2.0       # waktu memilih arah setelah perfect
const LAMA_PANTUL := 0.42
const NYAWA_AWAL := 3          # nyawa Aksa per pertarungan (hati, sama seperti Fight Mode Bab 1)
const WARNA_ZONA := Color(1.0, 0.82, 0.3)
const WARNA_UDARA := Color(0.35, 0.7, 1.0)
const WARNA_TANAH := Color(1.0, 0.62, 0.15)

var peludah                    # mutan_peludah.gd
var penerjang                  # mutan_penerjang.gd (boleh null)
var pemain: CharacterBody2D
var berjalan := false
var ditahan := false           # adegan menahan giliran berikutnya (mis. dialog)
var hitung_perfect := 0
var hitung_terkena := 0
var hp_aksa := NYAWA_AWAL      # berkurang tiap terkena bola/terjangan; 0 = panel AKSA TUMBANG

var _tumbang := false
var _mulai_ke := 0             # penanda generasi giliran (cegah loop lama hidup lagi setelah Coba Lagi)
var _ui: CanvasLayer
var _hati: HBoxContainer

var _spora                     # spora_peludah.gd
var _jeda := 0.0
var _kilat := 0.0              # kilau bar saat perfect
var _pesan := ""
var _pesan_t := 0.0
var _pesan_warna := Color.WHITE
var _memilih := false
var _sisa_pilih := 0.0
var _pilihan: Array = []
var _t_mulai_pilih := 0
var _bar_a := 0.0
var _ofs_dada := Vector2(0, -34)

signal _dipilih(sasaran)

func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO
	z_index = 30
	z_as_relative = false
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_bangun_hp()

## peludah wajib; penerjang boleh null (Adegan 3).
func siapkan(p: CharacterBody2D, l, j) -> void:
	pemain = p
	peludah = l
	penerjang = j
	hp_aksa = NYAWA_AWAL
	_gambar_hp()
	for m in _semua():
		m.simpan_posisi()
		m.lenyap_selesai.connect(_saat_lenyap.bind(m))
	if penerjang and penerjang.has_signal("aksa_tertabrak"):
		penerjang.aksa_tertabrak.connect(_kena_terjang)

func _semua() -> Array:
	return [peludah, penerjang].filter(func(m): return m != null)

func _hidup() -> Array:
	return _semua().filter(func(m): return m.hidup())

func mulai() -> void:
	if berjalan:
		return
	berjalan = true
	_mulai_ke += 1
	for m in _semua():
		m.aktif = true
	_putaran(_mulai_ke)

func berhenti() -> void:
	berjalan = false
	for m in _semua():
		m.aktif = false

func _saat_lenyap(m) -> void:
	mutan_tumbang.emit(m)
	if _semua().all(func(x): return x.sudah_lenyap):
		berhenti()
		semua_tumbang.emit()

# ------------------------------------------------------------------ giliran
func _putaran(ke: int) -> void:
	await _tunggu(0.6)
	while berjalan and _mulai_ke == ke and not _hidup().is_empty():
		if peludah and peludah.hidup():
			await _giliran_ludah(ke)
			await _tunggu(0.9)
		if not berjalan or _mulai_ke != ke:
			break
		if penerjang and penerjang.hidup():
			await penerjang.terjang()
			await _tunggu(0.9)
		elif peludah and peludah.hidup():
			await _tunggu(0.5)

## Tunggu `d` detik (berhenti saat game dijeda) lalu tunggu selama adegan menahan giliran.
func _tunggu(d: float) -> void:
	await get_tree().create_timer(d, false).timeout
	while ditahan and berjalan:
		await get_tree().process_frame

func _kaki() -> Vector2:
	var s := pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)

func _giliran_ludah(ke: int) -> void:
	peludah.meludah()
	var mulut: Vector2 = await peludah.ludah_lepas
	if _mulai_ke != ke or not berjalan or not peludah.hidup():
		return
	var s = Spora.new()
	get_parent().add_child(s)
	_ofs_dada = _kaki() - pemain.global_position + Vector2(0, -34)
	s.luncur(mulut, pemain, _ofs_dada, TERBANG)
	_spora = s
	while is_instance_valid(s) and s.keadaan == Spora.Keadaan.LUNCUR and _mulai_ke == ke:
		if s.sisa() <= 0.0:
			_aksa_terkena(s)
			break
		await get_tree().process_frame
	while is_instance_valid(s) and s.keadaan == Spora.Keadaan.TAHAN and _mulai_ke == ke:
		await get_tree().process_frame
	while is_instance_valid(s) and s.keadaan == Spora.Keadaan.PANTUL and _mulai_ke == ke:
		await get_tree().process_frame
	_spora = null

func _aksa_terkena(s) -> void:
	_tulis("TERLAMBAT" if _jeda <= 0.0 else "PERISAI BELUM PULIH", Color(1.0, 0.45, 0.45))
	_pemain_terkena(s.global_position.x)
	if is_instance_valid(s):
		s.pecah()

## Terjangan Mutan Penerjang kena Aksa (signal aksa_tertabrak).
func _kena_terjang(dari_x: float) -> void:
	_pemain_terkena(dari_x, 300.0)

## Berkurang 1 nyawa; 0 = panel kalah Coba Lagi / Kembali ke Menu.
func _pemain_terkena(dari_x: float, kuat := 220.0) -> void:
	if _tumbang:
		return
	hitung_terkena += 1
	_bunyi(BUNYI_KENA_AKSA, -6.0)
	if pemain.has_method("dorong_mundur"):
		pemain.dorong_mundur(dari_x, kuat)
	if pemain.has_method("kedip_merah"):
		pemain.kedip_merah()
	hp_aksa = maxi(hp_aksa - 1, 0)
	_gambar_hp()
	aksa_terkena.emit()
	if hp_aksa <= 0:
		_tumbang_aksa()

func _tumbang_aksa() -> void:
	if _tumbang:
		return
	_tumbang = true
	berhenti()
	_memilih = false
	if is_instance_valid(pemain):
		pemain.set("terkunci", true)
		if pemain.has_method("tumbang"):
			pemain.tumbang()
	var pilih: String = await PilihanKalah.tampilkan(self)
	if pilih == "menu":
		Engine.time_scale = 1.0
		get_tree().change_scene_to_file("res://Scene/opening.tscn")
		return
	# Coba Lagi: nyawa penuh, mutan hidup lagi di posisi awal; progres adaptasi tetap (seperti Bab 1).
	_tumbang = false
	hp_aksa = NYAWA_AWAL
	_gambar_hp()
	if is_instance_valid(_spora):
		_spora.queue_free()
	_spora = null
	_jeda = 0.0
	for m in _semua():
		m.pulihkan()
	ulang.emit()
	if is_instance_valid(pemain):
		pemain.set("terkunci", false)
		if pemain.has_method("bangkit"):
			pemain.bangkit()
	mulai()

# ------------------------------------------------------------------ tombol
func _unhandled_input(e: InputEvent) -> void:
	if not berjalan:
		return
	if _memilih:
		_input_pilih(e)
		return
	if not e.is_action_pressed("resonansi") or e.is_echo():
		return
	if pemain.get("terkunci"):
		return
	var s = _spora
	var meluncur: bool = is_instance_valid(s) and s.keadaan == Spora.Keadaan.LUNCUR
	if _jeda > 0.0:
		_jeda += PENALTI                          # anti-spam: menekan saat pulih memperpanjang pulih
		_tulis("TERLALU CEPAT", Color(0.75, 0.8, 0.85))
		return
	if meluncur and s.sisa() <= JENDELA:
		_perfect(s)
	elif meluncur:
		_jeda = JEDA
		_bunyi(BUNYI_GAGAL, -14.0)
		_tulis("TERLALU CEPAT", Color(0.75, 0.8, 0.85))

func _perfect(s) -> void:
	hitung_perfect += 1
	_kilat = 0.45
	_bunyi(BUNYI_PERFECT, -4.0)
	_bunyi(BUNYI_NADA, -8.0)
	_tulis("PERFECT!", WARNA_ZONA)
	var k := _kaki()
	var arah := signf((s.global_position as Vector2).x - k.x)
	if arah == 0.0:
		arah = 1.0
	s.tahan(k + Vector2(arah * 26.0, -36.0))
	pemain.set("terkunci", true)
	pemain.velocity.x = 0.0
	perfect.emit()
	peludah.saat_bola_ditahan()
	_pilihan = _hidup()
	# Peludah adalah satu-satunya sumber bola spora: HP terakhirnya terlindung selama Penerjang masih berdiri
	# (kalau Peludah tumbang lebih dulu, Penerjang tidak bisa dilukai lagi).
	if penerjang and penerjang.hidup() and peludah.hp <= 1:
		_pilihan.erase(peludah)
	_memilih = true
	_sisa_pilih = WAKTU_PILIH
	_t_mulai_pilih = Engine.get_process_frames()
	var sasaran = await _dipilih
	pemain.set("terkunci", false)
	_bunyi(BUNYI_PILIH, -8.0)
	_pantulkan(s, sasaran)

func _input_pilih(e: InputEvent) -> void:
	if Engine.get_process_frames() == _t_mulai_pilih:
		return
	var ke = null
	if e.is_action_pressed("lompat") or e.is_action_pressed("ui_up"):
		ke = peludah
	elif e.is_action_pressed("kiri") or e.is_action_pressed("kanan"):
		ke = penerjang
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var p := get_global_mouse_position()
		var dekat := INF
		for m in _pilihan:
			var d: float = p.distance_to(m.titik_kena())
			if d < 70.0 and d < dekat:
				dekat = d
				ke = m
		if ke == null and _pilihan.size() == 1:
			ke = _pilihan[0]
	elif e.is_action_pressed("resonansi") and _pilihan.size() == 1:
		ke = _pilihan[0]
	if ke and ke in _pilihan:
		get_viewport().set_input_as_handled()
		_pilih(ke)

func _pilih(m) -> void:
	if not _memilih:
		return
	_memilih = false
	_dipilih.emit(m)

func _pantulkan(s, m) -> void:
	var dari: Vector2 = s.global_position
	s.pantul(m, m.titik_kena() - m.global_position, LAMA_PANTUL)
	if m == penerjang:
		await get_tree().create_timer(LAMA_PANTUL * 0.45, false).timeout
		if m.coba_hindar():
			_tulis("DIHINDARI", WARNA_TANAH)
			var arah: Vector2 = ((m.titik_kena() as Vector2) - dari).normalized()
			s.lepas_ke((s.global_position as Vector2) + arah * 260.0, 0.45)
			await get_tree().create_timer(0.45, false).timeout
			_bunyi(BUNYI_PECAH, -10.0)
			s.pecah()
			return
		await get_tree().create_timer(LAMA_PANTUL * 0.55, false).timeout
	else:
		await get_tree().create_timer(LAMA_PANTUL, false).timeout
	if not is_instance_valid(s):
		return
	if m.has_method("terima_pantulan_dari"):
		if not m.terima_pantulan_dari(dari):
			_tulis("TERTAHAN", Color(0.8, 0.6, 1.0))
	else:
		m.terima_pantulan()
	s.pecah()

# ------------------------------------------------------------------ tampilan
func _process(delta: float) -> void:
	_ui.visible = berjalan or _tumbang
	_jeda = maxf(_jeda - delta, 0.0)
	_kilat = maxf(_kilat - delta, 0.0)
	_pesan_t = maxf(_pesan_t - delta, 0.0)
	if _memilih:
		_sisa_pilih -= delta
		if _sisa_pilih <= 0.0:
			_pilih(peludah if peludah in _pilihan else _pilihan[0])
	var tampil := is_instance_valid(_spora) or _memilih or _kilat > 0.0
	_bar_a = move_toward(_bar_a, 1.0 if tampil else 0.0, delta * 5.0)
	queue_redraw()

func _tulis(t: String, w: Color) -> void:
	_pesan = t
	_pesan_t = 0.9
	_pesan_warna = w

## Nyawa Aksa: panel pojok kanan atas, 3 hati piksel (sama seperti Fight Mode Bab 1).
func _bangun_hp() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 45
	_ui.visible = false
	add_child(_ui)
	var akar := Control.new()
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(akar)
	var hp := PanelContainer.new()
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.02, 0.03, 0.05, 0.78)
	gaya.set_corner_radius_all(3)
	gaya.content_margin_left = 7
	gaya.content_margin_right = 7
	gaya.content_margin_top = 4
	gaya.content_margin_bottom = 4
	hp.add_theme_stylebox_override("panel", gaya)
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
	var judul := Label.new()
	judul.text = "AKSA"
	judul.add_theme_font_size_override("font_size", 7)
	judul.add_theme_color_override("font_color", Color(0.96, 0.91, 0.68))
	judul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(judul)
	_hati = HBoxContainer.new()
	_hati.add_theme_constant_override("separation", 3)
	v.add_child(_hati)
	_gambar_hp()

func _gambar_hp() -> void:
	if _hati == null:
		return
	for c in _hati.get_children():
		c.queue_free()
	for i in NYAWA_AWAL:
		var h := Hati.new()
		h.penuh = i < hp_aksa
		_hati.add_child(h)

func _draw() -> void:
	if pemain == null:
		return
	var k := _kaki()
	# --- bar ritme (penanda C) di bawah kaki Aksa
	if _bar_a > 0.01:
		var lebar := 76.0
		var r := Rect2(k.x - lebar / 2.0, k.y + 6.0, lebar, 5.0)
		var a := _bar_a
		draw_rect(r.grow(1.0), Color(0.02, 0.03, 0.04, 0.8 * a))
		draw_rect(r, Color(0.16, 0.2, 0.22, 0.9 * a))
		var zona := lebar * JENDELA / TERBANG
		var zw := WARNA_ZONA if _jeda <= 0.0 else Color(0.45, 0.45, 0.45)
		if _kilat > 0.0:
			zw = Color(1.6, 1.4, 0.7)
		draw_rect(Rect2(r.end.x - zona, r.position.y, zona, r.size.y), Color(zw, a))
		var s = _spora
		if is_instance_valid(s) and s.keadaan == Spora.Keadaan.LUNCUR:
			var u := clampf(float(s.t) / float(s.lama), 0.0, 1.0)
			var x := r.position.x + lebar * u
			draw_rect(Rect2(x - 1.0, r.position.y - 3.0, 2.0, r.size.y + 6.0), Color(1, 1, 1, a))
		if _jeda > 0.0:
			# perisai pulih: bar meredup + garis abu-abu yang menyusut
			draw_rect(r, Color(0.05, 0.05, 0.06, 0.55 * a))
			draw_rect(Rect2(r.position.x, r.end.y + 2.0, lebar * minf(_jeda / JEDA, 1.0), 2.0), Color(0.7, 0.7, 0.72, a))
		if _memilih:
			draw_rect(Rect2(r.position.x, r.end.y + 2.0, lebar * maxf(_sisa_pilih, 0.0) / WAKTU_PILIH, 2.0), Color(0.5, 1.0, 0.85, a))
	# --- pilihan arah setelah perfect
	if _memilih and is_instance_valid(_spora):
		var asal: Vector2 = _spora.global_position
		if peludah.hidup() and not peludah in _pilihan:
			var pt: Vector2 = peludah.titik_kena() + Vector2(-40, -34)
			draw_string(FONT, pt + Vector2(1, 1), "TERLINDUNG", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.8))
			draw_string(FONT, pt, "TERLINDUNG", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.7, 0.7, 0.75))
		for m in _pilihan:
			var udara: bool = m == peludah
			var w := WARNA_UDARA if udara else WARNA_TANAH
			_panah(asal, m.titik_kena(), w)
			var label := "↑ PELUDAH" if udara else "← → PENERJANG"
			var pos: Vector2 = m.titik_kena() + Vector2(-34, -34 if udara else -70)
			draw_string(FONT, pos + Vector2(1, 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.8))
			draw_string(FONT, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, w)
	# --- teks umpan balik di atas kepala Aksa
	if _pesan_t > 0.0:
		var a2 := minf(_pesan_t / 0.3, 1.0)
		var lebar_t := FONT.get_string_size(_pesan, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var p := k + Vector2(-lebar_t / 2.0, -78.0 - (0.9 - _pesan_t) * 10.0)
		draw_string(FONT, p + Vector2(1, 1), _pesan, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0, 0, 0, 0.8 * a2))
		draw_string(FONT, p, _pesan, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(_pesan_warna, a2))

func _panah(a: Vector2, b: Vector2, w: Color) -> void:
	var arah := (b - a).normalized()
	var panjang := a.distance_to(b) - 22.0
	var t := 10.0
	while t < panjang - 8.0:
		draw_line(a + arah * t, a + arah * minf(t + 9.0, panjang - 8.0), Color(w, 0.9), 2.0)
		t += 15.0
	var ujung := a + arah * panjang
	var n := Vector2(-arah.y, arah.x)
	draw_colored_polygon(PackedVector2Array([ujung + arah * 8.0, ujung + n * 5.0, ujung - n * 5.0]), w)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
