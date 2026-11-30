# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Pembantu pintu: daun pintu bergeser naik MASUK ke dalam kusen (bagian atas dipotong lewat region),
# jadi daun tidak keluar dari bingkai. Di belakang daun sebaiknya ada ColorRect "Gelap" agar bukaan
# pintu tampak gelap (bukan dinding).
extends RefCounted

## Menggeser daun pintu ke atas sampai hilang. Mengembalikan Tween (bisa di-await: `await tw.finished`).
static func buka(daun: Sprite2D, lama := 1.0) -> Tween:
	var tinggi := float(daun.texture.get_height())
	var lebar := float(daun.texture.get_width())
	var atas := daun.position.y - tinggi / 2.0
	daun.region_enabled = true
	var tw := daun.create_tween()
	tw.tween_method(func(h: float) -> void:
		daun.region_rect = Rect2(0, tinggi - h, lebar, h)
		daun.position.y = atas + h / 2.0
		daun.visible = h > 0.5, tinggi, 0.0, lama).set_trans(Tween.TRANS_SINE)
	return tw
