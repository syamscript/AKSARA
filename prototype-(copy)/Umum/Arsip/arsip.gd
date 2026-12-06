# Catatan fragmen arsip opsional yang sudah ditemukan (GDD: "eksplorasi serta pengumpulan informasi opsional").
# static var: bertahan antar scene selama game berjalan, tanpa autoload.
# TODO tim: tampilkan di menu jurnal (GDD 9a) dan simpan ke file save.
extends RefCounted

static var ditemukan := {}          # id -> {"judul": ..., "isi": ...}
static var catatan := {}            # id -> {"judul": ..., "isi": ...} (non-fragmen, mis. papan arsip)
static var total_bab3 := 3
# 3 fragmen per bab. Bab 2: Catatan 018 (terminal Adegan 2) + 2 fragmen ikon.
static var total_per_bab := {"bab1": 3, "bab2": 3, "bab3": 3}
static var bab_fragmen := {}        # id -> "bab1" / "bab3"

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
	bab_fragmen.clear()

static func catat_bab(id: String, bab: String) -> void:
	bab_fragmen[id] = bab

static func jumlah_bab(bab: String) -> int:
	var n := 0
	for id in ditemukan:
		if bab_fragmen.get(id, "bab3") == bab:
			n += 1
	return n

static func total_bab(bab: String) -> int:
	return total_per_bab.get(bab, total_bab3)

static func total_semua() -> int:
	var n := 0
	for b in total_per_bab:
		n += int(total_per_bab[b])
	return n
