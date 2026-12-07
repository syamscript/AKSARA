# MUTAN ADAPTIF (Bab 2 Adegan 3 & 5). Turunan mutan_kristal.gd (Bab 1). TANPA PERTARUNGAN (revisi dosen):
# pilihan pengguna "A · Silau Saber & Pola" (Dokumen/skema_mutan_adaptif.png).
#   - Gelombang Resonansi (dulu Sword Saber) mengenai mutan = SILAU (cahaya gelombang), bukan melukai: mutan terdorong mundur ±70 px.
#   - Silau BERULANG dari SISI yang sama (2×) -> kristal sisi itu MENGERAS (lapisan ungu): silau berikutnya dari sisi itu
#     TERTAHAN (sinyal `tertahan`). Naskah: "Jika pemain mengulang kombinasi serangan yang sama, lapisan kristal pada sisi
#     tubuh mutan mengeras. Serangan berikutnya tertahan."
#   - Mutan membaca ARAH HINDAR Aksa: dua kali menghindar ke arah sama -> terjangan berikutnya digeser ke arah itu
#     ("mengubah arah serangannya untuk menekan kebiasaan gerak Aksa").
#   - PUNGGUNG MENYALA (emas) sesaat setelah terjangan selesai / saat berbalik (bila `punggung_aktif`).
#     Silau punggung saat menyala 2× -> GOYAH (kehilangan kestabilan, pusing lama). Saat goyah, silau hanya mendorongnya.
#   - Goyah di dalam JERAT AKAR (jerat_akar.gd): 3 simpul penahan ditebas -> sangkar akar menutup -> mutan meredup,
#     menjadi debu energi yang terserap akar (naskah) -> `lenyap()`.
# Terkena terjangan: terdorong mundur, TANPA HP. Gambar: slot tim `frames_tim` = serigala kristal
# (Umum_Bab2/Gambar/Mutan, olahan Winter Canines - Admurin, lihat Kredit/CREDITS.md); tanpa frames_tim = siluet Bab 1.
extends "res://Bab1_GerbangKhatulistiwa/Umum_Bab1/mutan_kristal.gd"

signal disilau(sisi: int)
signal tertahan(sisi: int)
signal mengeras(sisi: int)
signal goyah
signal lenyap_selesai

const BUNYI_SILAU := preload("res://SFX/Combat/energy_hit_01.wav")
const BUNYI_TAHAN := preload("res://SFX/Combat/energy_hit_metal_02.wav")
const BUNYI_KERAS := preload("res://SFX/Environment/glass_crunch_02.wav")
const BUNYI_GOYAH := preload("res://SFX/Environment/glass_break_01.wav")
const BUNYI_LENYAP := preload("res://SFX/Resonansi/resonance_activate.wav")
const WARNA_KERAS := Color(0.75, 0.5, 1.4)
const WARNA_PUNGGUNG := Color(2.4, 1.9, 0.6)

@export var batas_ulang := 2               # silau dari sisi sama sebanyak ini -> sisi mengeras
@export var punggung_perlu := 2            # silau punggung untuk membuat goyah
@export var lama_goyah := 7.0
@export var lama_punggung := 1.8           # lama punggung menyala setelah terjangan
@export var geser_prediksi := 90.0

var punggung_aktif := false                # diaktifkan adegan (setelah dialog adaptasi)
var keras := {-1: false, 1: false}
var _hit := {-1: 0, 1: 0}
var _hit_punggung := 0
var _punggung := 0.0
var _hindar: Array[float] = []
var _arah_lalu := 0.0
var _lapisan := {}
var sedang_goyah := false
var sudah_lenyap := false

func _ready() -> void:
	# lantai_y / x_min / x_max ditulis dalam koordinat wilayah: tambahkan geser WilayahKolam (peta bersambung)
	var w := get_parent() as Node2D
	while w and not w.name.begins_with("Wilayah") and w.get_parent() is Node2D:
		w = w.get_parent() as Node2D
	if w and w.name.begins_with("Wilayah"):
		lantai_y += w.global_position.y
		x_min += w.global_position.x
		x_max += w.global_position.x
	super._ready()
	add_to_group("bisa_ditebas")
	add_to_group("mutan_adaptif")
	set_meta("titik_tebas", Vector2(0, -30))
	for s in [-1, 1]:
		var l := Sprite2D.new()
		l.texture = TEX_KRISTAL
		l.scale = Vector2(0.55, 0.95) * skala
		# lapisan keras di dada / pinggul (tubuh serigala memanjang) atau di bahu siluet Bab 1
		l.position = (Vector2(s * 36.0, -34.0) if _anim else Vector2(s * 15.0, -26.0)) * skala
		l.rotation = s * (0.5 if _anim else 0.25)
		l.modulate = Color(WARNA_KERAS, 0.0)
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		l.material = m
		add_child(l)
		_lapisan[s] = l

# ------------------------------------------------------------------ Gelombang Resonansi
## Dipanggil gelombang_resonansi.gd saat gelombang mengenai mutan (grup "bisa_ditebas").
func ditebas(_saber) -> void:
	if sudah_lenyap or keadaan in [Keadaan.TERKURUNG, Keadaan.TIDUR]:
		return
	if _pemain == null:
		return
	var sisi := int(signf(_x_aksa() - global_position.x))
	if sisi == 0:
		sisi = 1
	if sedang_goyah:
		# di dalam jerat yang siap: tebasan diteruskan ke simpul penahan jerat (tidak mendorong mutan keluar)
		for j in get_tree().get_nodes_in_group("jerat_akar"):
			if j.boleh() and j.berisi_x(global_position.x):
				j.ditebas(_saber)
				return
		_dorong(sisi, 60.0)                  # goyah: silau hanya mendorong (untuk memasukkan ke jerat)
		_bunyi(BUNYI_SILAU, -10.0)
		return
	var dari_punggung := sisi != int(signf(_arah)) and _punggung > 0.0
	if dari_punggung and punggung_aktif:
		_hit_punggung += 1
		_bunyi(BUNYI_SILAU, -6.0)
		_dorong(sisi, 50.0)
		disilau.emit(sisi)
		if _hit_punggung >= punggung_perlu:
			_jadi_goyah()
		return
	if keras[sisi]:
		_bunyi(BUNYI_TAHAN, -6.0)
		_kilat_lapisan(sisi)
		tertahan.emit(sisi)
		return
	_hit[sisi] += 1
	_hit[-sisi] = 0
	_bunyi(BUNYI_SILAU, -6.0)
	silau(70.0)
	disilau.emit(sisi)
	if _hit[sisi] >= batas_ulang:
		keras[sisi] = true
		_bunyi(BUNYI_KERAS, -6.0)
		create_tween().tween_property(_lapisan[sisi], "modulate:a", 1.0, 0.4)
		mengeras.emit(sisi)

func _dorong(sisi: int, jarak: float) -> void:
	var ke := _batasi(global_position.x - sisi * jarak)
	create_tween().tween_property(self, "global_position:x", ke, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _kilat_lapisan(sisi: int) -> void:
	var l: Sprite2D = _lapisan[sisi]
	var tw := create_tween()
	tw.tween_property(l, "modulate", Color(1.6, 1.3, 2.0, 1.0), 0.08)
	tw.tween_property(l, "modulate", Color(WARNA_KERAS, 1.0), 0.3)

func _jadi_goyah() -> void:
	sedang_goyah = true
	_hit_punggung = 0
	_punggung = 0.0
	keadaan = Keadaan.PUSING
	_sisa = lama_goyah
	zona_sekarang = null
	_bunyi(BUNYI_GOYAH, -6.0)
	goyah.emit()

## Mutan di dalam jerat sedang goyah?
func bisa_dijerat() -> bool:
	return sedang_goyah and keadaan == Keadaan.PUSING and not sudah_lenyap

## Sangkar akar menutup: mutan meredup -> debu energi terserap akar (naskah) -> hilang.
func lenyap(lama := 2.2) -> void:
	if sudah_lenyap:
		return
	sudah_lenyap = true
	keadaan = Keadaan.TERKURUNG
	aktif = false
	remove_from_group("bisa_ditebas")
	_bunyi(BUNYI_LENYAP, -8.0)
	var debu := CPUParticles2D.new()
	debu.texture = load("res://Umum/Cahaya/cahaya_radial.tres")
	debu.amount = 40
	debu.lifetime = 1.6
	debu.one_shot = true
	debu.explosiveness = 0.3
	debu.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	debu.emission_rect_extents = Vector2(18, 20)
	debu.direction = Vector2(0, 1)
	debu.spread = 40.0
	debu.gravity = Vector2(0, 60)
	debu.initial_velocity_min = 10.0
	debu.initial_velocity_max = 40.0
	debu.scale_amount_min = 0.03
	debu.scale_amount_max = 0.07
	debu.color = Color(0.5, 1.0, 0.85, 0.9)
	debu.position = Vector2(0, -26)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	debu.material = m
	add_child(debu)
	debu.emitting = true
	var tw := create_tween()
	tw.tween_property(self, "_terang", 0.0, lama * 0.5)
	tw.parallel().tween_property(self, "modulate", Color(0.4, 1.0, 0.85, 0.0), lama)
	await tw.finished
	lenyap_selesai.emit()

## Pilar akar (grup "pilar_akar", Adegan 5) menahan gerak & terjangan mutan; Aksa bisa melompatinya.
func _dinding(terjang := false) -> Array:
	var d: Array = super._dinding(terjang)
	for p in get_tree().get_nodes_in_group("pilar_akar"):
		d.append((p as Node2D).global_position.x)
	return d

# ------------------------------------------------------------------ belajar dari arah hindar
func _saat_aksa_menghindar() -> void:
	super._saat_aksa_menghindar()
	if _pemain == null or absf(_x_aksa() - global_position.x) > 260.0:
		return
	var a: float = _pemain.get("_hindar_arah") if _pemain.get("_hindar_arah") != null else 0.0
	_hindar.append(signf(a))
	if _hindar.size() > 3:
		_hindar.pop_front()

func _prediksi() -> float:
	if _hindar.size() >= 2 and _hindar[-1] == _hindar[-2] and _hindar[-1] != 0.0:
		return _hindar[-1]
	return 0.0

func _mulai_terjang(x: float) -> void:
	var p := _prediksi()
	if p != 0.0 and (keras[-1] or keras[1]):
		x += p * geser_prediksi             # menekan kebiasaan arah hindar Aksa
	super._mulai_terjang(x)

func _akhiri_terjang(menabrak: bool) -> void:
	super._akhiri_terjang(menabrak)
	if punggung_aktif and not sedang_goyah:
		_punggung = lama_punggung

func _physics_process(delta: float) -> void:
	if sudah_lenyap:
		return
	super._physics_process(delta)
	if _punggung > 0.0:
		_punggung = maxf(_punggung - delta, 0.0)
	# berbalik arah saat mendekat = "mengubah posisi" -> punggung menyala sebentar
	if punggung_aktif and keadaan == Keadaan.MENDEKAT and _arah != _arah_lalu and _arah_lalu != 0.0:
		_punggung = maxf(_punggung, 0.9)
	_arah_lalu = _arah
	if sedang_goyah and keadaan != Keadaan.PUSING:
		sedang_goyah = false               # pulih tanpa dijerat: bisa diulang
	_tampilan_adaptif()

func _tampilan_adaptif() -> void:
	if _punggung > 0.0:
		var d := 0.5 + 0.5 * sin(_t * 14.0)
		for k in _kristal:
			k.modulate = WARNA_PUNGGUNG.lerp(Color(1.4, 1.2, 0.6), d)
		_cahaya.color = Color(1.0, 0.85, 0.35)
		_cahaya.energy = 0.9 + 0.5 * d
		if _anim:
			_anim.modulate = Color(1, 1, 1).lerp(WARNA_PUNGGUNG, 0.35 + 0.25 * d)
	elif sedang_goyah:
		for k in _kristal:
			k.modulate = Color(0.7, 0.75, 0.9)
		_cahaya.energy = 0.25 + 0.15 * sin(_t * 5.0)
		if _gambar:
			_gambar.rotation = sin(_t * 5.0) * 0.14
		if _anim:
			_anim.rotation = sin(_t * 5.0) * 0.1
			_anim.modulate = Color(0.8, 0.85, 1.0)
	elif _anim:
		_anim.rotation = 0.0
		_anim.modulate = Color.WHITE

func punggung_menyala() -> bool:
	return _punggung > 0.0
