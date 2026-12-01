# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Catatan fragmen arsip opsional yang sudah ditemukan (GDD: "eksplorasi serta pengumpulan informasi opsional").
# static var: bertahan antar scene selama game berjalan, tanpa autoload.
# TODO tim: tampilkan di menu jurnal (GDD 9a) dan simpan ke file save.
extends RefCounted

static var ditemukan := {}          # id -> {"judul": ..., "isi": ...}
static var catatan := {}            # id -> {"judul": ..., "isi": ...} (non-fragmen, mis. papan arsip)
static var total_bab3 := 8

static func catat(id: String, judul: String, isi: String) -> int:
	if not ditemukan.has(id):
		ditemukan[id] = {"judul": judul, "isi": isi}
	return ditemukan.size()

static func sudah(id: String) -> bool:
	return ditemukan.has(id)

static func catat_catatan(id: String, judul: String, isi: String) -> void:
	if not catatan.has(id):
		catatan[id] = {"judul": judul, "isi": isi}

static func semua_entri() -> Array:
	var hasil: Array = []
	for id in ditemukan:
		var d: Dictionary = ditemukan[id]
		hasil.append({"kategori": "FRAGMEN ARSIP", "judul": String(d.get("judul", "")), "isi": String(d.get("isi", ""))})
	for id in catatan:
		var c: Dictionary = catatan[id]
		hasil.append({"kategori": "CATATAN", "judul": String(c.get("judul", "")), "isi": String(c.get("isi", ""))})
	return hasil

static func reset() -> void:
	ditemukan.clear()
	catatan.clear()
