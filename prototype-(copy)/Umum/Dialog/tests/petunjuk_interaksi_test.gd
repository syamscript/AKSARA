# Self-check PetunjukInteraksi:
#   godot --headless --path . res://Umum/Dialog/tests/petunjuk_interaksi_test.tscn
extends Node2D

const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")

var _objek: Node2D
var _gagal := 0

func _ready() -> void:
	var pemain := CharacterBody2D.new()
	pemain.name = "Player"
	pemain.set_script(load("res://Umum/Dialog/tests/pemain_uji.gd"))
	pemain.set_physics_process(true)
	add_child(pemain)
	_objek = Node2D.new()
	_objek.set_script(load("res://Umum/Dialog/tests/objek_uji.gd"))
	add_child(_objek)
	_objek.add_to_group("interaktif")

	await get_tree().process_frame
	await get_tree().process_frame
	_cek(_jumlah(), 1, "dekat objek -> petunjuk tampil")

	var lain: CanvasLayer = PetunjukLayar.tampil(self, "[R] Lain", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_cek(lain.visible, false, "petunjuk lain disembunyikan saat dekat")

	_objek.set("dekat", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_cek(lain.visible, true, "petunjuk lain kembali setelah menjauh")
	_cek(_jumlah(), 1, "menjauh -> petunjuk hilang")
	lain.tutup()
	await get_tree().process_frame

	_objek.set("dekat", true)
	_objek.set("tombol", "baca")
	await get_tree().process_frame
	await get_tree().process_frame
	_cek(_jumlah(), 1, "tombol baca -> petunjuk tetap tampil")

	pemain.set_physics_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	_cek(_jumlah(), 0, "pemain terkunci -> petunjuk disembunyikan")

	if _gagal == 0:
		print("PETUNJUK INTERAKSI TEST PASSED")
		get_tree().quit(0)
	else:
		print("%d TEST(S) FAILED" % _gagal)
		get_tree().quit(1)

func _jumlah() -> int:
	var n := 0
	for p in get_tree().get_nodes_in_group("petunjuk_layar"):
		if is_instance_valid(p):
			n += 1
	return n

func _cek(nilai, harusnya, pesan: String) -> void:
	if nilai != harusnya:
		_gagal += 1
		print("FAIL: %s (dapat %s, harusnya %s)" % [pesan, nilai, harusnya])
