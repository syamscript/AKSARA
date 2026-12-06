# Bab 3 · Fragmen Arsip (opsional)

Tujuannya memberi fungsi pada ruang yang sebelumnya kosong, sesuai GDD (fragmen arsip opsional).

- Scene: `fragmen_kota.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `FragmenArsipKota`.
- Objek: `res://Umum/Arsip/fragmen_arsip.tscn`. Ikon fragmen buatan tim yang melayang dengan cahaya hijau. Dekati, lalu tekan **R** untuk membaca.
- Sesudah dibaca: muncul gelembung berisi judul dan isi, suara `archive_pickup`, ikon meredup, dan catatan **"FRAGMEN ARSIP n/3"** di pojok kanan atas.
- Data tersimpan di `res://Umum/Arsip/arsip.gd` (`Arsip.ditemukan`, `Arsip.catat()`, `Arsip.sudah()`). Belum disimpan ke file save, itu tugas tim kalau dibutuhkan.
- Keputusan tim: **3 fragmen per bab** (lihat `Umum/Arsip/SPEK_FRAGMEN_PER_BAB.md`).

## Letak dan isi Bab 3 (SEMUA TEKS BUKAN DARI NASKAH, mohon direvisi penulis)
| id | Scene | Letak | Ikon | Judul | Isi |
|---|---|---|---|---|---|
| bab3_kanal | `fragmen_kota.tscn` | x 1000, y 1216, lorong bawah tanah di awal | kaset (`fragmen_8.png`) | LOG PERAWATAN KANAL | Debit air distrik timur turun lagi. Jaringan kota mengalihkan aliran ke pusat tanpa perintah operator. Menunggu teknisi. |
| bab3_menara_daya | `Adegan5_SimpulYangTerputus/menara_distribusi.tscn` | x 140, y 448 | alat kristal (`fragmen_2.png`) | LOG SHIFT MENARA DISTRIBUSI | (lihat scene) |
| bab3_arsip_segel | `Adegan6_7_PusatArsip/pusat_arsip.tscn` | node `FragmenArsipPusat` | segel (`fragmen_9.png`) | (lihat scene) | (lihat scene) |

Dihapus saat revisi 3 fragmen per bab: `bab3_gerbang` (ruang di balik dinding palsu), `bab3_ruang_bawah` ("GAMBAR ANAK-ANAK"), `bab3_atap_hunian`, `bab3_teras_alun`. Catatan pintu unit 07 (`pintu_terkunci.gd`, `bab3_unit07`) sekarang masuk jurnal sebagai CATATAN, tidak dihitung sebagai fragmen.

Petunjuk Nara di dekat fragmen ("Ada fragmen arsip di dekat sini. Dekati dan tekan R untuk membacanya.") juga **bukan dari naskah**.

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| `Umum/Arsip/Gambar/Fragmen/fragmen_1..9.png` (ikon 32×32) | Ikon Fragmen Arsip | anggota tim | milik tim | - |
| `Umum/Arsip/Gambar/fragmen.png` (kristal 16×32, cadangan bila `ikon` kosong) | Hexagonal Gemstones | binarystep | CC0 | https://opengameart.org/content/hexagonal-gemstones (salinan: github zuujis-cc0/opengameart-2d-art-8) |

Cahaya di sekitarnya memakai `Umum/Cahaya/cahaya_radial.tres` (GradientTexture2D bawaan Godot).
