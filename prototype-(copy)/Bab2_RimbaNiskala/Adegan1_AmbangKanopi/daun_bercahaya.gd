# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Daun bercahaya Rimba Niskala (Bab 2 Adegan 1): menutup perlahan saat seseorang mendekat, membuka lagi setelah ditinggal.
# Naskah: "Alya ... mengangkat tangan untuk menyentuh salah satu daun bercahaya. Daun itu menutup perlahan saat jarinya mendekat."
# Gambar: tanaman "koral" dari Legacy-Fantasy (aset tim), menutup = sprite dipendekkan dari pangkal & meredup (slot animasi tim).
extends Node2D

@export var lama_tutup := 1.6
@export var buka_lagi := 5.0          # detik setelah ditinggal; 0 = tetap tertutup

var tertutup := false
var _ada := 0
var _sisa_buka := 0.0
var _skala_asli := Vector2.ONE
var _y_asli := 0.0
var _energi_asli := 0.9

@onready var batang: Sprite2D = $Batang
@onready var cahaya: PointLight2D = $Cahaya

func _ready() -> void:
	_skala_asli = batang.scale
	_y_asli = batang.position.y
	_energi_asli = cahaya.energy
	var area := get_node_or_null("Area") as Area2D
	if area:
		area.body_entered.connect(func(b: Node) -> void:
			if _orang(b):
				_ada += 1
				tutup())
		area.body_exited.connect(func(b: Node) -> void:
			if _orang(b):
				_ada = maxi(_ada - 1, 0)
				_sisa_buka = buka_lagi)

func _orang(b: Node) -> bool:
	return b.name == "Player" or b.is_in_group("alya")

func _process(delta: float) -> void:
	if tertutup and _ada == 0 and buka_lagi > 0.0 and _sisa_buka > 0.0:
		_sisa_buka -= delta
		if _sisa_buka <= 0.0:
			buka()
	if not tertutup:
		cahaya.energy = _energi_asli * (0.85 + 0.15 * sin(Time.get_ticks_msec() / 600.0))

func tutup(lama := -1.0) -> void:
	if tertutup:
		return
	tertutup = true
	_atur(Vector2(_skala_asli.x * 0.72, _skala_asli.y * 0.5), Color(0.55, 0.75, 0.7), _energi_asli * 0.25, lama if lama > 0.0 else lama_tutup)

func buka(lama := 1.2) -> void:
	if not tertutup:
		return
	tertutup = false
	_atur(_skala_asli, Color(1, 1, 1), _energi_asli, lama)

func _atur(skala: Vector2, warna: Color, energi: float, lama: float) -> void:
	# kaki (pangkal) tetap di tanah: y bawah sprite = _y_asli + tinggi/2 * skala asli
	var tinggi := float(batang.texture.get_height()) if batang.texture else 0.0
	var dasar := _y_asli + tinggi * _skala_asli.y / 2.0
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_property(batang, "scale", skala, lama)
	tw.tween_property(batang, "position:y", dasar - tinggi * skala.y / 2.0, lama)
	tw.tween_property(batang, "self_modulate", warna, lama)
	tw.tween_property(cahaya, "energy", energi, lama)
