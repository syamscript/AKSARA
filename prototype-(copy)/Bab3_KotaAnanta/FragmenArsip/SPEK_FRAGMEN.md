# Bab 3 · Fragmen Arsip (opsional)

Dibuat dengan bantuan AI (Claude). Tujuannya memberi fungsi pada ruang yang sebelumnya kosong, sesuai GDD (fragmen arsip opsional).

- Scene: `fragmen_kota.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `FragmenArsipKota`.
- Objek: `res://Umum/Arsip/fragmen_arsip.tscn`. Kristal kecil melayang dengan cahaya hijau. Dekati, lalu tekan **R** untuk membaca.
- Sesudah dibaca: muncul gelembung berisi judul dan isi, suara `archive_pickup`, kristal meredup, dan catatan **"FRAGMEN ARSIP n/5"** di pojok kanan atas.
- Data tersimpan di `res://Umum/Arsip/arsip.gd` (`Arsip.ditemukan`, `Arsip.catat()`, `Arsip.sudah()`). Belum disimpan ke file save, itu tugas tim kalau dibutuhkan.

## Letak dan isi (SEMUA TEKS BUKAN DARI NASKAH, mohon direvisi penulis)
| id | Letak | Ruang yang diberi fungsi | Judul | Isi |
|---|---|---|---|---|
| bab3_gerbang | x 128, y 1216 | ruang rahasia di balik dinding palsu (awal) | CATATAN PENJAGA GERBANG | Terowongan akar makin dekat ke gerbang kota. Petugas taman bilang akar itu tumbuh mengikuti jalur energi, bukan mencari air. |
| bab3_kanal | x 1000, y 1216 | lorong bawah tanah di awal | LOG PERAWATAN KANAL | Debit air distrik timur turun lagi. Jaringan kota mengalihkan aliran ke pusat tanpa perintah operator. Menunggu teknisi. |
| bab3_ruang_bawah | x 3264, y 1216 | ruang kotak di bawah jalan | GAMBAR ANAK-ANAK | Di dinding ruang bawah ini ada gambar tangan kecil dan lingkaran emas. Di bawahnya tertulis: lampu kota menjawab kalau dipanggil. |
| bab3_atap_hunian | x 5936, y 480 | puncak tangga gedung hunian | PENGUMUMAN DISTRIK HUNIAN | Uji sinkronisasi jaringan malam ini. Warga diminta tidak menyentuh panel rumah saat lampu berkedip. |
| bab3_teras_alun | x 8160, y 576 | teras tertinggi alun-alun | CATATAN PENGAMAT ALUN-ALUN | Dari atas sini, ketiga jalur lantai terlihat seperti tangan yang menggenggam kristal. Kata petugas arsip, bentuk itu bukan kebetulan. |

Petunjuk Nara di dekat fragmen ("Ada fragmen arsip di dekat sini. Dekati dan tekan R untuk membacanya.") juga **bukan dari naskah**.

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| `Umum/Arsip/Gambar/fragmen.png` (kristal 16×32) | Hexagonal Gemstones | binarystep | CC0 | https://opengameart.org/content/hexagonal-gemstones (salinan: github zuujis-cc0/opengameart-2d-art-8) |

Pengolahan oleh script (AI): satu kristal hijau dipotong dari lembar aset, tanpa mengubah piksel. Cahaya di sekitarnya memakai `Umum/Cahaya/cahaya_radial.tres` (GradientTexture2D bawaan Godot).
