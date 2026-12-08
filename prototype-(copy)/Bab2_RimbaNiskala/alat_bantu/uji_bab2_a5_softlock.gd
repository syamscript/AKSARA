# Uji sementara: pemain jatuh ke jalur bawah sebelum Panel 1 harus dikembalikan;
# setelah Panel 1 jalur bawah boleh dituruni.
extends Node

var gagal := 0

func _cek(kondisi: bool, pesan: String) -> void:
	if kondisi:
		print("OK    ", pesan)
	else:
		gagal += 1
		print("GAGAL ", pesan)

func _kaki(p: CharacterBody2D) -> Vector2:
	var s := p.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)
	return p.global_position + Vector2(70, 142)

func _taruh_kaki(p: CharacterBody2D, x: float, y: float) -> void:
	p.global_position += Vector2(x, y) - _kaki(p)
	p.velocity = Vector2.ZERO

func _ready() -> void:
	var level = load("res://Bab2_RimbaNiskala/bab2_rimba.tscn").instantiate()
	level.putar_sinematik = false          # lewati sinematik Adegan 1
	add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame
	var a5 = level.get_node("WilayahKolam/Adegan5")
	var p := level.find_child("Player", true, false) as CharacterBody2D
	for i in 20:
		await get_tree().process_frame
		if a5._pemain != null:
			break
	_cek(a5._pemain == p, "Adegan 5 menemukan pemain")
	_cek(not a5.panel1, "Panel 1 belum aktif")

	# Kasus 1: jatuh ke jalur bawah sebelum Panel 1 -> kembali ke titik aman K2 (7760, 640)
	_taruh_kaki(p, 5400.0 + 2900.0, 856.0)
	await get_tree().create_timer(2.0).timeout
	var kaki := _kaki(p)
	_cek(kaki.x < 8200.0, "Kasus 1: keluar dari jalur bawah (x=%.0f)" % kaki.x)
	_cek(absf(kaki.x - (5400.0 + 2360.0)) < 80.0 and absf(kaki.y - 640.0) < 20.0,
		"Kasus 1: kembali ke titik aman K2 (x=%.0f, y=%.0f)" % [kaki.x, kaki.y])

	# Kasus 2: setelah Panel 1, jalur bawah boleh dituruni (tidak dikembalikan)
	a5.panel1 = true
	await get_tree().process_frame
	_taruh_kaki(p, 5400.0 + 2900.0, 856.0)
	await get_tree().create_timer(1.5).timeout
	kaki = _kaki(p)
	_cek(absf(kaki.x - (5400.0 + 2900.0)) < 40.0 and kaki.y > 700.0,
		"Kasus 2: tetap di jalur bawah setelah Panel 1 (x=%.0f, y=%.0f)" % [kaki.x, kaki.y])

	print("HASIL: ", "LULUS" if gagal == 0 else "%d GAGAL" % gagal)
	get_tree().quit(0 if gagal == 0 else 1)
