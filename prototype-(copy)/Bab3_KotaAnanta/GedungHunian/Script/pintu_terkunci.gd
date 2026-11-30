# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Terkunci sampai buka() dipanggil (oleh terminal). Setelah terbuka, E = masuk (sementara: Nara berkomentar).
extends Node2D

const Aksi = preload("res://Umum/Dialog/aksi_input.gd")

@export_multiline var komentar_masuk := "Unit 07... ruangan ini kosong. Meja makannya masih tertata, seperti ditinggal tiba-tiba."
var terbuka := false
var _dekat := false

func _ready() -> void:
	add_to_group("interaktif")
	set_meta("titik_nara", Vector2(0, -112))   # titik tempat Nara melayang saat "menemukan" objek ini
	set_meta("petunjuk", ["Pintu ini terkunci tanpa daya. Mungkin ada sumber listrik di lantai bawah."])
	Aksi.pastikan()
	$AreaInteraksi.body_entered.connect(_masuk)
	$AreaInteraksi.body_exited.connect(_keluar)

func _masuk(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = true
		$PromptE.visible = terbuka

func _keluar(b: Node) -> void:
	if Aksi.pemain(b):
		_dekat = false
		$PromptE.visible = false

func buka() -> void:
	if terbuka:
		return
	terbuka = true
	$KusenMati.visible = false
	$KusenAktif.visible = true
	var daun: Node2D = $DaunPintu
	var tw := create_tween()
	tw.tween_property(daun, "position:y", daun.position.y - 60.0, 0.9)
	tw.parallel().tween_property(daun, "modulate:a", 0.0, 0.9)
	$PromptE.visible = _dekat

func _unhandled_input(event: InputEvent) -> void:
	if terbuka and _dekat and event.is_action_pressed("interaksi"):
		var nara = get_tree().get_first_node_in_group("nara")
		if nara:
			nara.bicara(komentar_masuk, 3.2)

## Dipakai Nara untuk petunjuk bertahap: objek yang sudah selesai tidak diberi petunjuk lagi.
func sudah_selesai() -> bool:
	return terbuka
