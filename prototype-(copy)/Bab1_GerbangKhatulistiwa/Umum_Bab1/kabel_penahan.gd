# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# KOTAK KABEL PENAHAN: kabel yang menahan rana/jeruji zona kurung. Ditebas Sword Saber (grup "bisa_ditebas").
# Pengganti "serangan kombinasi 3 hit" (revisi dosen): 3 tebasan memutus 3 kabel -> rana jatuh.
# Kabel hanya bisa diputus saat ada mutan PUSING di dalam zona (kalau tidak: bilah memantul + percikan, tidak putus).
# Gambar: kotak = `tekstur_kotak` (lemari listrik, Rough Industrial Combat Props, Reactorcore, CC0); kabel = garis digambar script.
extends Node2D

signal putus                 # semua kabel putus
signal ditolak               # ditebas saat belum boleh
signal satu_putus(sisa)

const BUNYI_PUTUS := [preload("res://SFX/Combat/energy_hit_metal_01.wav"), preload("res://SFX/Combat/energy_hit_metal_02.wav")]
const BUNYI_TOLAK := preload("res://SFX/Environment/metal_clang_01.wav")

@export var jumlah := 3
@export var tinggi_kabel := 120.0            # panjang kabel ke atas (ke balok rana)
@export var lebar_kotak := 22.0
@export var tekstur_kotak: Texture2D

var zona: Node = null
var sisa := 3
var _kilat := 0.0
var _goyang := 0.0

func _ready() -> void:
	add_to_group("bisa_ditebas")
	set_meta("titik_tebas", Vector2(0, -30))
	sisa = jumlah

func boleh() -> bool:
	return zona != null and zona.boleh_ditebas()

func ditebas(_saber) -> void:
	if sisa <= 0:
		return
	if not boleh():
		_goyang = 0.25
		_bunyi(BUNYI_TOLAK, -10.0)
		ditolak.emit()
		queue_redraw()
		return
	sisa -= 1
	_kilat = 0.25
	_bunyi(BUNYI_PUTUS[sisa % 2], -4.0)
	satu_putus.emit(sisa)
	if sisa <= 0:
		remove_from_group("bisa_ditebas")
		putus.emit()
	queue_redraw()

func _process(delta: float) -> void:
	if _kilat > 0.0 or _goyang > 0.0:
		_kilat = maxf(_kilat - delta, 0.0)
		_goyang = maxf(_goyang - delta, 0.0)
		queue_redraw()
	elif boleh() and sisa > 0:
		queue_redraw()             # denyut "siap ditebas"

func _draw() -> void:
	var gy := sin(Time.get_ticks_msec() * 0.06) * 1.5 if _goyang > 0.0 else 0.0
	# kabel (yang putus menggantung pendek)
	for i in jumlah:
		var x := -lebar_kotak / 2.0 + 5.0 + i * (lebar_kotak - 10.0) / maxf(1.0, jumlah - 1)
		var utuh := i >= jumlah - sisa
		var warna := Color(0.85, 0.75, 0.3) if utuh else Color(0.45, 0.4, 0.3)
		if utuh:
			draw_line(Vector2(x, -tinggi_kabel), Vector2(x + gy, -40), warna, 2.0)
		else:
			draw_line(Vector2(x, -tinggi_kabel), Vector2(x, -tinggi_kabel + 22), warna, 2.0)
			draw_line(Vector2(x, -54), Vector2(x + 2, -40), warna, 2.0)
	# kotak
	var siap := boleh() and sisa > 0
	var dasar := Color(0.3, 0.34, 0.38)
	if siap:
		dasar = dasar.lerp(Color(0.35, 0.8, 0.5), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012))
	if tekstur_kotak:
		var ts := tekstur_kotak.get_size()
		draw_texture(tekstur_kotak, Vector2(-ts.x / 2.0 + gy, -14.0 - ts.y), Color.WHITE.lerp(dasar * 2.0, 0.35 if siap else 0.0))
	else:
		draw_rect(Rect2(-lebar_kotak / 2.0 + gy, -42, lebar_kotak, 26), dasar)
		draw_rect(Rect2(-lebar_kotak / 2.0 + gy, -42, lebar_kotak, 26), Color(0.12, 0.13, 0.15), false, 1.5)
	for i in jumlah:
		var lampu := Color(0.3, 1, 0.5) if i < sisa else Color(0.9, 0.25, 0.2)
		draw_rect(Rect2(-lebar_kotak / 2.0 + 4 + i * 6 + gy, -20, 3, 3), lampu)
	if _kilat > 0.0:
		draw_circle(Vector2(0, -44), 10.0 * _kilat * 4.0, Color(0.6, 0.9, 1.0, _kilat * 3.0))

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
