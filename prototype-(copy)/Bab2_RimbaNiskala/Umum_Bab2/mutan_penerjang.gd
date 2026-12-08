# MUTAN PENERJANG (Bab 2 Adegan 5). Keputusan tim 7 Des 2026 (pengganti serigala kristal).
# Jalur TANAH: memberi tanda (kepala bergetar, "!" dan garis lintasan) lalu menerjang lurus melewati posisi Aksa sampai
# ujung ruang. [Shift] Menghindar / melompat = lolos; terkena = nyawa Aksa berkurang 1 (lihat arena_reflect.gd).
# 3 HP, hanya berkurang oleh bola spora yang dipantulkan Aksa. Saat HP tersisa 1, ia MENGHINDAR SEKALI dari pantulan.
# Gambar: Mushroom dari Monsters Creatures Fantasy (Luiz Melo, CC0) - penerjang_*.png.
extends "res://Bab2_RimbaNiskala/Umum_Bab2/mutan_reflect.gd"

signal terjang_selesai
signal aksa_tertabrak(dari_x: float)     # arena mengurangi nyawa Aksa

const TEX_DIAM := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_diam.png")
const TEX_LARI := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_lari.png")
const TEX_SERANG := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_serang.png")
const TEX_KENA := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_kena.png")
const TEX_TUMBANG := preload("res://Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_tumbang.png")
const BUNYI_SIAP := preload("res://SFX/Environment/metal_debris_01.wav")
const BUNYI_TERJANG := preload("res://SFX/Player/dash_02.wav")
const BUNYI_TABRAK := preload("res://SFX/Player/hurt_01.wav")
const BUNYI_HINDAR := preload("res://SFX/Player/jump_02.wav")
const WARNA_TANDA := Color(1.0, 0.62, 0.15)

@export var lama_siap := 0.75           # tanda sebelum menerjang
@export var laju := 430.0
@export var lebih := 170.0              # terjangan melewati posisi Aksa sejauh ini (atau sampai ujung ruang)
@export var jarak_tanda := 190.0        # lebih jauh dari ini: berjalan mendekat dulu sebelum memberi tanda

var sudah_hindar := false
var menerjang := false
var _siap := 0.0                        # > 0 = sedang memberi tanda
var _x_akhir := 0.0
var _sudah_tabrak := false
var _ofs_x := 4.5

func _ready() -> void:
	super._ready()
	_tinggi_hp = -84.0
	_anim.offset = Vector2(_ofs_x, -26)
	_anim.play("diam")
	hadap = -1.0

func _buat_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	strip(sf, "diam", TEX_DIAM, 80, 52, 6.0, true)
	strip(sf, "lari", TEX_LARI, 80, 52, 16.0, true)
	strip(sf, "serang", TEX_SERANG, 80, 52, 14.0, false)
	strip(sf, "kena", TEX_KENA, 80, 52, 12.0, false)
	strip(sf, "tumbang", TEX_TUMBANG, 80, 52, 8.0, false)
	return sf

func _process(delta: float) -> void:
	_anim.offset.x = -_ofs_x if hadap < 0.0 else _ofs_x
	if _siap > 0.0:
		_siap -= delta
		_anim.position.x = sin(_siap * 70.0) * 1.5                 # bergetar sebelum menerjang
	else:
		_anim.position.x = 0.0
	if menerjang:
		global_position.x = move_toward(global_position.x, _x_akhir, laju * delta)
		var k := kaki_aksa()
		if not _sudah_tabrak and absf(k.x - global_position.x) < 30.0 and k.y > global_position.y - 34.0:
			if not _pemain.get("menghindar"):
				_sudah_tabrak = true
				_bunyi(BUNYI_TABRAK, -6.0)
				aksa_tertabrak.emit(global_position.x - hadap * 40.0)
		if is_equal_approx(global_position.x, _x_akhir):
			menerjang = false
	elif hidup() and aktif and _siap <= 0.0 and _anim.animation in ["diam", "lari"]:
		hadap = signf(kaki_aksa().x - global_position.x) if absf(kaki_aksa().x - global_position.x) > 4.0 else hadap
	super._process(delta)

## Satu terjangan penuh (tanda -> lari -> berhenti di ujung). Menunggu sampai selesai.
func terjang() -> void:
	if not hidup():
		return
	# terlalu jauh (di luar layar): berjalan mendekat dulu supaya tandanya terlihat
	_anim.play("lari")
	_anim.speed_scale = 0.6
	while hidup() and absf(kaki_aksa().x - global_position.x) > jarak_tanda:
		hadap = signf(kaki_aksa().x - global_position.x)
		global_position.x = clampf(global_position.x + hadap * 120.0 * get_process_delta_time(), x_min + 36.0, x_max - 36.0)
		await get_tree().process_frame
	_anim.speed_scale = 1.0
	if not hidup():
		return
	hadap = signf(kaki_aksa().x - global_position.x)
	if hadap == 0.0:
		hadap = -1.0
	_bunyi(BUNYI_SIAP, -10.0, 1.3)
	_anim.play("serang")
	_anim.pause()
	_anim.frame = 1
	_siap = lama_siap
	await get_tree().create_timer(lama_siap, false).timeout
	if not hidup():
		return
	var k := kaki_aksa()
	_x_akhir = clampf(k.x + hadap * lebih, x_min + 36.0, x_max - 36.0)
	if absf(_x_akhir - global_position.x) < 120.0:
		_x_akhir = clampf(global_position.x + hadap * 260.0, x_min + 36.0, x_max - 36.0)
	_sudah_tabrak = false
	_bunyi(BUNYI_TERJANG, -6.0, 0.8)
	_anim.play("lari")
	menerjang = true
	while menerjang and hidup():
		await get_tree().process_frame
	if hidup():
		_anim.play("diam")
	terjang_selesai.emit()

## Dipanggil arena sesaat sebelum bola pantulan tiba. HP 1 & belum pernah: melompat menghindar (true).
func coba_hindar() -> bool:
	if hp != 1 or sudah_hindar or not hidup():
		return false
	sudah_hindar = true
	_bunyi(BUNYI_HINDAR, -6.0)
	var ke := clampf(global_position.x + hadap * -70.0, x_min + 36.0, x_max - 36.0)
	var y0 := global_position.y
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", ke, 0.45)
	tw.parallel().tween_method(func(u: float): global_position.y = y0 - sin(u * PI) * 46.0, 0.0, 1.0, 0.45)
	return true

func terima_pantulan() -> bool:
	var ok := super.terima_pantulan()
	if hp > 0:
		_main_kena.call_deferred()
	return ok

func _main_kena() -> void:
	_anim.play("kena")
	await _anim.animation_finished
	if hidup() and not menerjang:
		_anim.play("diam")

func _animasi_tumbang() -> void:
	menerjang = false
	_anim.play("tumbang")
	await _anim.animation_finished

func _pulihkan_khusus() -> void:
	menerjang = false
	_siap = 0.0
	_sudah_tabrak = false
	sudah_hindar = false
	_anim.play("diam")

func _draw() -> void:
	super._draw()
	if _siap > 0.0 and hidup():
		# tanda terjangan (digambar script): "!" dan garis lintasan di tanah
		var a := 0.6 + 0.4 * sin(_siap * 30.0)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(-4, _tinggi_hp - 6.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(WARNA_TANDA, a))
		var x := 24.0
		while x < 300.0:
			draw_line(Vector2(hadap * x, -3), Vector2(hadap * (x + 10.0), -3), Color(WARNA_TANDA, a * 0.8), 2.0)
			x += 18.0
