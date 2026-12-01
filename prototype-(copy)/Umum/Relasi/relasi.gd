# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Variabel relasi antar tokoh (naskah Bab 3: "Pilihan dialog Aksa terhadap Alya dan Nara dicatat sebagai variabel relasi.
# Pilihan tidak harus mengubah kejadian utama Bab 3, tetapi dapat mengubah respons, kepercayaan, dan kemungkinan ending.")
# Disimpan sebagai static var: bertahan selama game berjalan, antar scene, tanpa mengubah project.godot (autoload).
# Pakai:  const Relasi = preload("res://Umum/Relasi/relasi.gd")   lalu   Relasi.catat_pilihan("bab3_terminal_pusat", "A")
# TODO tim: simpan ke file save bila sistem save sudah ada.
extends RefCounted

static var kepercayaan_nara := 0      # naik bila Aksa mempercayai Nara, turun bila menuntut
static var kedekatan_alya := 0        # naik bila Aksa meminta pendapat Alya
static var pilihan := {}              # nama_pilihan -> "A" / "B" / "C"

static func catat_pilihan(nama: String, kode: String) -> void:
	pilihan[nama] = kode
	match kode:
		"A":
			kepercayaan_nara += 1
		"B":
			kepercayaan_nara -= 1
		"C":
			kedekatan_alya += 1
	print("Relasi: ", nama, "=", kode, " kepercayaan_nara=", kepercayaan_nara, " kedekatan_alya=", kedekatan_alya)

static func reset() -> void:
	kepercayaan_nara = 0
	kedekatan_alya = 0
	pilihan.clear()
