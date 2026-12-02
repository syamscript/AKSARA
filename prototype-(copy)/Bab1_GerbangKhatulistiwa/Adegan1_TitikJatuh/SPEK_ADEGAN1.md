# SPEK Bab 1 Adegan 1: Titik Jatuh (sinematik, Dasar Lift Tambat-9)

Dibuat dengan bantuan AI (Claude); silakan direvisi tim.
Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (level yang sama dengan Adegan 2), script `adegan1_titik_jatuh.gd` pada node `Adegan1`.
Tahan **E** untuk melewati. Untuk menguji tanpa sinematik: `putar_sinematik = false` di node akar `Bab1Fasilitas`.
Peta: `../Dokumen/PETA_BAB1.png`.

## Alur (±100 detik termasuk dialog)
1. Layar hitam → kabin Lift Tambat-9 turun menyusuri poros di kaki tiang tambat. Mesin menderu (dengung berpitch rendah), derak logam acak, kamera bergetar kecil.
2. Kamera berhenti di dasar; 120 px terakhir kabin turun masuk ke bingkai → **hentakan kasar** (bunyi benturan + runtuhan, guncangan 0,6 dt, ledakan partikel debu).
3. Pintu besi lift (sisi kanan kabin) naik perlahan; musik bab masuk pelan. **Aksa keluar lebih dulu** (jalan 120 px/dt ke x 330), Alya menyusul 0,8 dt kemudian.
4. Kamera mundur lebar (zoom 0,85, tetap di dalam batas Adegan 1): beton runtuh, logam berkarat, akar raksasa. Kartu judul **"BAB 1 / GATE OF EQUATOR"**.
5. Dialog: ALYA (terbatuk: sprite bergoyang) / AKSA / ALYA (dua gelembung, jeda 0,5 dt = "tersenyum tipis").
6. Aksa menoleh ke tiang; kamera naik menyusuri tiang tambat sampai **hilang di balik awan** (y −1750), tahan 1,4 dt, turun. AKSA / ALYA.
7. Gelang berpendar biru-hijau (kilat gelang + bunyi), **Nara muncul dari gelang** (memudar masuk), terbang ke dekat wajah Aksa dan **menatap ±2,2 dt** (kamera dekat, kedip pelan), lalu mengalihkan pandangan: kembali ke bahu + gelombang pindai.
8. NARA / AKSA / NARA / ALYA / NARA. Kontrol ke pemain; HUD: "Telusuri fasilitas karantina".

## Perubahan kecil dari denah yang disetujui
- **Tiang tambat sekaligus poros lift** (denah: tiang terpisah di x 28 tile). Lift Tambat-9 turun menyusuri tiang, jadi saat Aksa "menatap tiang tambat yang hilang di balik awan" kamera mengikuti poros yang sama. Lebih sesuai naskah.
- Skala: denah gambar pertama benar (Aksa ±1,8 tile). Kabin lift 6 tile (ruang dalam 3 tile).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Mesin lift menderu, lift berderak lalu berhenti dengan hentakan kasar; debu tebal | dengung pitch 0,55, derak acak, hentakan + guncangan + partikel debu |
| ✅ | Pintu besi lift perlahan terbuka; Aksa melangkah keluar lebih dulu | pintu naik 1,6 dt; Aksa jalan dulu, Alya 0,8 dt kemudian |
| ✅ | Reruntuhan beton, logam berkarat, akar raksasa menembus bangunan | siluet gedung runtuh (ubin), beton/peti/pipa berkarat, 8 akar raksasa (2 menembus fasad & tiang) |
| ✅ | Teks "BAB 1: GATE OF EQUATOR" | kartu judul "BAB 1" / "GATE OF EQUATOR" |
| 🟡➖ | ALYA (terbatuk, mengipasi wajah) | gelembung "Uhuk…" (teks naskah) + sprite bergoyang; gerak mengipasi butuh sprite tim |
| ✅ | AKSA / ALYA | persis naskah |
| 🟡➖ | ALYA (tersenyum tipis) | baris dipecah dua gelembung dengan jeda; ekspresi butuh sprite |
| ✅ | AKSA (menatap tiang tambat yang hilang di balik awan) | kamera naik ke awan; sprite Aksa menoleh ke tiang |
| ✅ | ALYA | persis naskah |
| ✅ | Gelang berpendar biru-hijau, proyeksi Nara muncul | kilat gelang + Nara memudar masuk dari posisi gelang |
| ✅ | Nara menatap Aksa lembut, sedikit lebih lama, lalu mengalihkan pandangan | Nara di depan wajah Aksa ±2,2 dt (tanpa teks tambahan), lalu memindai sekeliling |
| ✅ | NARA / AKSA / NARA / ALYA / NARA | persis naskah (dicek otomatis per baris) |

Batas lore: Nara sebagai ibu hanya tersirat lewat tatapan & jeda; tidak ada teks tambahan.

## Teks BUKAN dari naskah
- HUD tujuan: "Telusuri fasilitas karantina" (`tujuan_awal`).

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan script (`alat_bantu/buat_gambar_bab1.py`) |
|---|---|---|
| `Gambar/lift_kabin.png` | Tech Base Modules (Reactorcore, CC0) — bg 24, solid 11 & 16 | disusun jadi kabin 96×96, dinding belakang digelapkan; diskala 2× di Godot |
| `Gambar/lift_pintu.png` | Tech Base Modules solid 14 (pita bahaya) | disalin |
| `Gambar/rel_poros.png`, `panel_poros.png` | Tech Base Modules solid 16, bg 24 | disalin / digelapkan; diulang vertikal |
| `Gambar/kisi_tiang.png` | Tech Base Modules solid 5 (menara tangga) | dipotong bagian tengah yang bisa diulang |
| `Gambar/awan_debu.png` | CraftPix Clouds 7/4 (sudah ada di proyek) | dijadikan abu-abu kecokelatan |
| `../Gambar/kulit_akar.png` | Nature Props Surface Forest (Reactorcore, CC0) — batang pohon | dipotong 12×34 & diputar 90°; tekstur Line2D akar raksasa |
| beton, peti, tong, batu, lengan robot, pagar | `CityRuins/Props/props_urban.png`, `terrain_city.png` (lihat CREDITS_ASET) | AtlasTexture, di-tint |
| siluet kota jauh | `CityRuins/Backgrounds/bg_2_midground.png` (Buildings, Kutejnikov) | di-tint gelap |
| gedung runtuh | ubin `city_ruins_tileset.tres` (layer `RuntuhBelakang`, tanpa tabrakan) | di-tint |
| musik | `bab1_permukaan_karantina.ogg` (Lone Scavenger, vitalezzz, CC0) | – |

Bentuk digambar script: akar raksasa (Line2D bertekstur), langit debu (GradientTexture2D bawaan Godot).

## Slot tim
- Sprite Aksa menoleh ke atas, Alya terbatuk/mengipasi wajah/tersenyum.
- Gambar tiang tambat & kabin Lift Tambat-9 versi Saranjana (sekarang Tech Base Modules).
- SFX mesin lift sungguhan (sekarang dengung bawah tanah berpitch rendah).
