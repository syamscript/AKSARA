# Objek uji: selalu "dekat" sampai properti dekat diubah oleh tes.
extends Node2D

var dekat := true
var tombol := "interaksi"

func sedang_dekat() -> bool:
	return dekat
