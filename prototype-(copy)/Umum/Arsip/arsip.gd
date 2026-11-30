# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Catatan fragmen arsip opsional yang sudah ditemukan (GDD: "eksplorasi serta pengumpulan informasi opsional").
# static var: bertahan antar scene selama game berjalan, tanpa autoload.
# TODO tim: tampilkan di menu jurnal (GDD 9a) dan simpan ke file save.
extends RefCounted

static var ditemukan := {}          # id -> {"judul": ..., "isi": ...}
static var total_bab3 := 5

static func catat(id: String, judul: String, isi: String) -> int:
	if not ditemukan.has(id):
		ditemukan[id] = {"judul": judul, "isi": isi}
	return ditemukan.size()

static func sudah(id: String) -> bool:
	return ditemukan.has(id)
