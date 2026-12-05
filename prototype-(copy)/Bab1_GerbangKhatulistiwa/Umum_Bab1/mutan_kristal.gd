# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# MUTAN AWAL bertubuh kristal (Bab 1 Adegan 3-4). TANPA PERTARUNGAN (revisi dosen): mutan tidak bisa dilukai/dibunuh.
# Perilaku: TIDUR -> (bangkit) -> MENDEKAT ke Aksa (lambat) -> BERSIAP: kristal menyala makin terang (= akan menerjang)
#   -> MENERJANG lurus ke arah Aksa -> menabrak dinding: PUSING (di dalam zona kurung: kabel penahan bisa ditebas)
#   atau berhenti: PULIH -> MENDEKAT lagi. Zona tertutup -> TERKURUNG (kristal meredup).
# Terkena terjangan: Aksa terdorong mundur + kilat (player.dorong_mundur), TANPA HP.
# Menghindar (ketuk Shift) saat terjangan = lolos. PERFECT DODGE: menghindar saat kristal PALING TERANG
#   (jendela `jendela_sempurna`) -> waktu melambat sesaat, mutan pusing lebih lama bila menabrak dinding.
# Gambar: siluet "The Guard" (knekko, CC0; sama dengan Mutan Kota Bab 3), dicerahkan + pecahan "Hexagonal Gemstones"
#   (binarystep, CC0) yang warnanya digeser ke merah muda oleh alat_bantu/buat_gambar_bab1.py.
# SLOT TIM: `frames_tim` (SpriteFrames dengan animasi "diam", "jalan", "terjang") menggantikan siluet + kristal.
extends Node2D

signal mulai_bersiap
signal menerjang_dimulai
signal kena_aksa
signal dihindari(sempurna: bool)
signal pusing_dimulai(zona)
signal terkurung_signal(zona)

enum Keadaan { TIDUR, MENDEKAT, BERSIAP, MENERJANG, PUSING, PULIH, TERKURUNG, DIAM }

const TEX_DIAM := preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_diam.png")
const TEX_JALAN := [
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_1.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_2.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_3.png"),
	preload("res://Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/Gambar/mutan_jalan_4.png"),
]
const TEX_KRISTAL := preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/Gambar/kristal_mutan.png")
const BUNYI_SIAP := preload("res://SFX/Resonansi/resonance_note_1.wav")
const BUNYI_TERJANG := preload("res://SFX/Player/dash_02.wav")
const BUNYI_TABRAK := preload("res://SFX/Environment/glass_crunch_01.wav")
const BUNYI_GERAM := preload("res://SFX/Environment/metal_debris_01.wav")
const BUNYI_SEMPURNA := preload("res://SFX/UI/glitch_02.wav")
const WARNA_KRISTAL := Color(1.0, 0.85, 0.95)
const WARNA_NYALA := Color(1.8, 1.6, 0.7)
const WARNA_GAMBAR := Color(2.1, 1.75, 2.3)

@export var frames_tim: SpriteFrames
@export var lantai_y := 640.0
@export var x_min := -100000.0          # dinding kiri ruangan
@export var x_max := 100000.0           # dinding kanan ruangan
@export var kecepatan := 42.0
@export var jarak_siaga := 190.0        # mulai bersiap bila Aksa sedekat ini
@export var lama_siap := 0.95           # lama kristal menyala sebelum menerjang
@export var jendela_sempurna := 0.28    # detik terakhir BERSIAP (+ awal terjangan) = Perfect Dodge
@export var laju_terjang := 380.0
@export var lebih_terjang := 150.0      # terjangan melewati posisi Aksa sejauh ini
@export var lama_pusing := 3.2
@export var tambah_pusing_sempurna := 1.5
@export var skala := 1.1
@export var mulai_tidur := false

var keadaan := Keadaan.DIAM
var aktif := false                       # mengejar Aksa
var zona_sekarang: Node = null
var _pemain: CharacterBody2D
var _t := 0.0
var _sisa := 0.0
var _arah := -1.0
var _target_x := 0.0
var _sudah_kena := false
var _sempurna := false
var _frame := 0.0
var _gambar: Sprite2D
var _anim: AnimatedSprite2D
var _kristal: Array[Sprite2D] = []
var _kristal_dasar: Array[Vector2] = []
var _cahaya: PointLight2D
var _terang := 0.25                      # 0..1 cahaya kristal

func _ready() -> void:
	add_to_group("mutan_kristal")
	# Tidak masuk grup "musuh": peringatan Nara diatur adegan supaya dialog tetap persis naskah.
	z_index = 19
	z_as_relative = false
	if frames_tim:
		_anim = AnimatedSprite2D.new()
		_anim.sprite_frames = frames_tim
		_anim.offset = Vector2(0, -frames_tim.get_frame_texture("diam", 0).get_height() / 2.0)
		_anim.scale = Vector2(skala, skala)
		add_child(_anim)
	else:
		_gambar = Sprite2D.new()
		_gambar.texture = TEX_DIAM
		_gambar.offset = Vector2(0, -27)
		_gambar.scale = Vector2(skala, skala)
		_gambar.modulate = WARNA_GAMBAR          # siluet dicerahkan supaya terlihat di ruang gelap
		add_child(_gambar)
		for p in [Vector2(-9, -42), Vector2(-3, -52), Vector2(5, -47)]:     # punggung & bahu (hadap kanan)
			var k := Sprite2D.new()
			k.texture = TEX_KRISTAL
			k.scale = Vector2(0.45, 0.45) * skala
			k.position = p * skala
			k.rotation = p.x * 0.05
			var m := CanvasItemMaterial.new()
			m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			k.material = m
			add_child(k)
			_kristal.append(k)
			_kristal_dasar.append(p * skala)
	_cahaya = PointLight2D.new()
	_cahaya.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	_cahaya.color = Color(1, 0.75, 0.6)
	_cahaya.position = Vector2(0, -42)
	_cahaya.texture_scale = 0.8
	add_child(_cahaya)
	global_position.y = lantai_y
	if mulai_tidur:
		tidur()
	_hubung_pemain.call_deferred()

func _hubung_pemain() -> void:
	_pemain = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D if get_tree().current_scene else null
	if _pemain and _pemain.has_signal("menghindar_dimulai"):
		_pemain.menghindar_dimulai.connect(_saat_aksa_menghindar)

# ------------------------------------------------------------------ API adegan
func tidur() -> void:
	keadaan = Keadaan.TIDUR
	aktif = false
	modulate = Color(0.35, 0.3, 0.4, 0.0)

## Bangkit dari bayang-bayang (memudar masuk, kristal berpendar)
func bangkit(lama := 1.2) -> void:
	keadaan = Keadaan.DIAM
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color.WHITE, lama)
	_bunyi(BUNYI_GERAM, -14.0)

func kejar(ya := true) -> void:
	aktif = ya
	if ya and keadaan in [Keadaan.DIAM, Keadaan.TIDUR]:
		keadaan = Keadaan.MENDEKAT

func diam() -> void:
	aktif = false
	if keadaan != Keadaan.TERKURUNG:
		keadaan = Keadaan.DIAM

## Kilat bilah Sword Saber: mutan silau & mundur
func silau(jarak := 70.0) -> void:
	var arah := signf(global_position.x - _x_aksa()) if _pemain else 1.0
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", _batasi(global_position.x + arah * jarak), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	keadaan = Keadaan.PULIH
	_sisa = 1.4

# --- ditambah dengan bantuan AI (Claude): reaksi visual tempur ketik ---
## Serangan visual singkat (tanpa HP / logika terjang): maju ke arah Aksa lalu kembali.
func serang_visual(jarak := 26.0) -> void:
	var arah := _arah
	if _pemain:
		arah = signf(_x_aksa() - global_position.x)
	var x0 := global_position.x
	_bunyi(BUNYI_GERAM, -12.0)
	var tw := create_tween()
	tw.tween_property(self, "global_position:x", x0 + arah * jarak, 0.12)
	tw.tween_property(self, "global_position:x", x0, 0.2)

## Terkena serangan: kedip merah + terpental sedikit lalu kembali.
func kena(jarak := 22.0) -> void:
	var arah := -_arah
	if _pemain:
		arah = signf(global_position.x - _x_aksa())
	var x0 := global_position.x
	if _gambar:
		var tw := create_tween()
		tw.tween_property(_gambar, "modulate", Color(2.6, 0.55, 0.65), 0.06)
		tw.tween_property(_gambar, "modulate", WARNA_GAMBAR, 0.25)
	_bunyi(BUNYI_TABRAK, -12.0)
	var tw2 := create_tween()
	tw2.tween_property(self, "global_position:x", x0 + arah * jarak, 0.1)
	tw2.tween_property(self, "global_position:x", x0, 0.25)

## Kalah: berhenti bergerak, miring, lalu memudar (encounter yang menghapus node).
func tumbang() -> void:
	aktif = false
	set_physics_process(false)
	_bunyi(BUNYI_TABRAK, -6.0)
	var tw := create_tween()
	tw.tween_property(self, "rotation", 0.5 * _arah, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "modulate", Color(0.7, 0.55, 0.7, 0.0), 0.6).set_delay(0.2)

## Terjangan yang diatur adegan (sinematik), ke x tertentu
func terjang_ke(x: float) -> void:
	_mulai_terjang(x)

func sedang_pusing() -> bool:
	return keadaan == Keadaan.PUSING

func kurung(z: Node) -> void:
	keadaan = Keadaan.TERKURUNG
	aktif = false
	zona_sekarang = z
	terkurung_signal.emit(z)

# ------------------------------------------------------------------ logika
func _x_aksa() -> float:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position.x

func _kaki_aksa_y() -> float:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position.y + (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y

func _dinding(terjang := false) -> Array:
	var d := [x_min, x_max]
	for z in get_tree().get_nodes_in_group("zona_kurung"):
		d.append_array(z.dinding_mutan(terjang))
	return d

## Batas gerak dari posisi sekarang ke `ke` (berhenti 10 px sebelum dinding pertama yang dilewati)
func _batasi(ke: float, terjang := false) -> float:
	var x := global_position.x
	for w in _dinding(terjang):
		if ke > x and w > x + 1.0 and w < ke + 10.0:
			ke = w - 10.0
		elif ke < x and w < x - 1.0 and w > ke - 10.0:
			ke = w + 10.0
	return ke

func _physics_process(delta: float) -> void:
	_t += delta
	if _pemain == null:
		return
	var ax := _x_aksa()
	match keadaan:
		Keadaan.MENDEKAT:
			_arah = signf(ax - global_position.x) if absf(ax - global_position.x) > 2.0 else _arah
			var jarak := absf(ax - global_position.x)
			if not aktif:
				keadaan = Keadaan.DIAM
			elif jarak < jarak_siaga and absf(_kaki_aksa_y() - lantai_y) < 90.0:
				_mulai_bersiap()
			else:
				var ke := _batasi(global_position.x + _arah * kecepatan * delta)
				global_position.x = ke
				_frame += delta * 6.0
		Keadaan.BERSIAP:
			_sisa -= delta
			_terang = clampf(1.0 - _sisa / lama_siap, 0.0, 1.0)
			_arah = signf(ax - global_position.x) if absf(ax - global_position.x) > 2.0 else _arah
			if _sisa <= 0.0:
				_mulai_terjang(ax + _arah * lebih_terjang)
		Keadaan.MENERJANG:
			_sisa += delta
			var langkah := laju_terjang * delta
			var ke := _batasi(global_position.x + _arah * langkah, true)
			var terhenti := absf(ke - (global_position.x + _arah * langkah)) > 0.5
			global_position.x = ke
			_cek_kena(ax)
			var lubang = _lubang_di(global_position.x)
			if lubang:
				_jatuh_ke(lubang)
			elif terhenti:
				_akhiri_terjang(true)
			elif (_arah > 0.0 and global_position.x >= _target_x) or (_arah < 0.0 and global_position.x <= _target_x):
				_akhiri_terjang(false)
		Keadaan.PUSING:
			_sisa -= delta
			if _sisa <= 0.0:
				var z = zona_sekarang
				if z and z.mutan_pusing == self:
					z.mutan_pusing = null
				zona_sekarang = null
				keadaan = Keadaan.PULIH
				_sisa = 0.6
				if z and z.jenis == "lubang":
					_naik_dari(z)
		Keadaan.PULIH:
			_sisa -= delta
			_terang = lerpf(_terang, 0.25, 0.1)
			if _sisa <= 0.0:
				keadaan = Keadaan.MENDEKAT if aktif else Keadaan.DIAM
		Keadaan.TERKURUNG:
			_terang = lerpf(_terang, 0.06, 0.02)
			if zona_sekarang:
				var tengah: float = zona_sekarang.global_position.x + zona_sekarang.lebar / 2.0
				global_position.x = lerpf(global_position.x, tengah, 0.01)
		_:
			_terang = lerpf(_terang, 0.25, 0.05)
	_tampilan()

func _mulai_bersiap() -> void:
	keadaan = Keadaan.BERSIAP
	_sisa = lama_siap
	_bunyi(BUNYI_SIAP, -10.0)
	mulai_bersiap.emit()

func _mulai_terjang(x: float) -> void:
	keadaan = Keadaan.MENERJANG
	_arah = signf(x - global_position.x) if absf(x - global_position.x) > 1.0 else _arah
	_target_x = x
	_sisa = 0.0
	_sudah_kena = false
	_terang = 1.0
	_bunyi(BUNYI_TERJANG, -6.0)
	menerjang_dimulai.emit()

func _cek_kena(ax: float) -> void:
	if _sudah_kena or _pemain == null:
		return
	if absf(ax - global_position.x) > 22.0 or _kaki_aksa_y() < lantai_y - 62.0:
		return
	_sudah_kena = true
	if _pemain.get("menghindar"):
		dihindari.emit(_sempurna)
		return
	if _pemain.has_method("dorong_mundur"):
		_pemain.dorong_mundur(global_position.x, 300.0)
	kena_aksa.emit()

func _akhiri_terjang(menabrak: bool) -> void:
	_terang = 0.6
	if menabrak:
		_bunyi(BUNYI_TABRAK, -6.0)
		keadaan = Keadaan.PUSING
		_sisa = lama_pusing + (tambah_pusing_sempurna if _sempurna else 0.0)
		zona_sekarang = null
		for z in get_tree().get_nodes_in_group("zona_kurung"):
			if not z.tertutup and z.berisi_x(global_position.x):
				zona_sekarang = z
				z.mutan_pusing = self
				break
		if zona_sekarang == null:
			_sisa = 1.2                  # menabrak dinding biasa: pusing sebentar
		pusing_dimulai.emit(zona_sekarang)
	else:
		keadaan = Keadaan.PULIH
		_sisa = 0.9
	_sempurna = false

func _saat_aksa_menghindar() -> void:
	if _pemain == null or absf(_x_aksa() - global_position.x) > 200.0:
		return
	var tepat := (keadaan == Keadaan.BERSIAP and _sisa <= jendela_sempurna) or (keadaan == Keadaan.MENERJANG and _sisa <= 0.12)
	if tepat and not _sempurna:
		_sempurna = true
		_bunyi(BUNYI_SEMPURNA, -8.0)
		WaktuLambat.mulai(get_tree(), 0.3, 0.8)

func _tampilan() -> void:
	var hadap_kiri := _arah < 0.0
	var getar := Vector2.ZERO
	if keadaan == Keadaan.BERSIAP:
		getar = Vector2(randf_range(-1, 1), 0) * (1.0 + 2.0 * _terang)
	if _gambar:
		_gambar.flip_h = hadap_kiri          # sprite bawaan menghadap kanan (sama dengan mutan_kota.gd)
		_gambar.position = getar
		match keadaan:
			Keadaan.MENDEKAT:
				_gambar.texture = TEX_JALAN[int(_frame) % 4]
			Keadaan.MENERJANG:
				_gambar.texture = TEX_JALAN[1]
				_gambar.rotation = 0.18 * _arah
			_:
				_gambar.texture = TEX_DIAM
				_gambar.rotation = 0.0
		if keadaan == Keadaan.PUSING:
			_gambar.rotation = sin(_t * 9.0) * 0.08
	elif _anim:
		_anim.flip_h = hadap_kiri
		var nama := "jalan" if keadaan == Keadaan.MENDEKAT else ("terjang" if keadaan == Keadaan.MENERJANG else "diam")
		if _anim.sprite_frames.has_animation(nama) and _anim.animation != nama:
			_anim.play(nama)
	var w := Color(WARNA_KRISTAL).lerp(WARNA_NYALA, _terang)
	if keadaan == Keadaan.BERSIAP and _sisa <= jendela_sempurna:
		w = Color(2.2, 2.0, 1.2)       # paling terang: saat Perfect Dodge
	for i in _kristal.size():
		var k := _kristal[i]
		k.modulate = w
		var d := _kristal_dasar[i]
		k.position = Vector2(d.x * (-1.0 if hadap_kiri else 1.0), d.y) + getar
		k.rotation = d.x * 0.05 * (-1.0 if hadap_kiri else 1.0)
	_cahaya.energy = 0.15 + 1.1 * _terang
	_cahaya.color = Color(1, 0.75, 0.6).lerp(Color(1, 0.95, 0.5), _terang)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = s
	p.volume_db = db
	p.max_distance = 700.0
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

## Waktu melambat untuk Perfect Dodge (memakai timer yang mengabaikan time_scale)
class WaktuLambat:
	static var _aktif := false
	static func mulai(tree: SceneTree, skala_waktu: float, lama_nyata: float) -> void:
		if _aktif:
			return
		_aktif = true
		Engine.time_scale = skala_waktu
		var lapis := CanvasLayer.new()
		lapis.layer = 29
		var r := ColorRect.new()
		r.color = Color(0.5, 0.85, 1.0, 0.18)
		r.size = Vector2(576, 324)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lapis.add_child(r)
		tree.current_scene.add_child(lapis)
		await tree.create_timer(lama_nyata, true, false, true).timeout
		Engine.time_scale = 1.0
		_aktif = false
		if is_instance_valid(lapis):
			lapis.queue_free()

# ------------------------------------------------------------------ sel lubang (Adegan 4)
func _lubang_di(x: float):
	for z in get_tree().get_nodes_in_group("zona_kurung"):
		if z.jenis == "lubang" and not z.tertutup and x > z.global_position.x + 14.0 and x < z.global_position.x + z.lebar - 14.0:
			return z
	return null

func _jatuh_ke(z: Node) -> void:
	keadaan = Keadaan.PUSING
	zona_sekarang = z
	z.mutan_pusing = self
	_sisa = lama_pusing + (tambah_pusing_sempurna if _sempurna else 0.0) + 0.4
	_sempurna = false
	_terang = 0.6
	var tengah: float = z.global_position.x + z.lebar / 2.0
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "global_position:y", lantai_y + z.kedalaman, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "global_position:x", tengah, 0.28)
	_bunyi(BUNYI_TABRAK, -6.0)
	pusing_dimulai.emit(z)

## Pulih di dasar lubang: memanjat keluar di sisi yang JAUH dari Aksa, lalu mengejar lagi
func _naik_dari(z: Node) -> void:
	var kiri: float = z.global_position.x - 16.0
	var kanan: float = z.global_position.x + z.lebar + 16.0
	var keluar := kiri if (_pemain and _x_aksa() > z.global_position.x + z.lebar / 2.0) else kanan
	_sisa = 1.0
	var tw := create_tween()
	tw.tween_property(self, "global_position", Vector2(keluar, lantai_y), 0.7).set_trans(Tween.TRANS_SINE)
