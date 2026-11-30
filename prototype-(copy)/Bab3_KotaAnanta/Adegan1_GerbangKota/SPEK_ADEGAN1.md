# Bab 3 · Adegan 1: Gerbang Kota yang Hilang

Naskah: storyline Bab 3, Adegan 1 (sinematik lalu gameplay, pintu masuk Kota Ananta).
Scene: `adegan1_gerbang.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `Adegan1GerbangKota`.

## Alur
| Waktu (kira-kira) | Kejadian |
|---|---|
| 0–3 dtk | Layar hitam. Suara Rimba (`amb_overgrown_loop`) menjauh, lagu `bab3_kota_ananta.ogg` masuk pelan. |
| 3–12 dtk | Kamera lebar menyapu kota ke kiri. Kartu judul "BAB 3 · JAKARTA CITY / KOTA ANANTA". Aksa & Alya keluar dari terowongan akar. |
| 12–50 dtk | Dialog Alya / Nara / Aksa (baris naskah, tidak diubah). |
| ±50 dtk | Kamera ke menara jauh: papan holografis menyala, menampilkan simbol kota, lalu padam. |
| 52–95 dtk | Dialog lanjutan sampai "Aku hanya sedang belajar dari pengalaman buruk." |
| ±97 dtk | Sorot dekat gelang Aksa: gelang berkedip, lalu potong ke kota. Lampu di jembatan menyala bergelombang. |
| 103–115 dtk | "Aksa, tetap dekat denganku..." / "Apa itu berbahaya?" / "Aku belum dapat memastikan." |
| akhir | Kamera kembali ke pemain. HUD tujuan: **Masuki Distrik Hunian Kota Ananta**. |

- **Tahan E** selama 1 detik untuk melewati sinematik.
- Saat pemain melewati `PemicuDistrik` (x = 1990), tujuan ditandai selesai dan diganti **Telusuri Distrik Hunian** (penghubung, bukan dari naskah). Tujuan **Temukan Arsip Distrik** muncul setelah gerbang Adegan 2 terbuka.
- Untuk tes level tanpa sinematik: matikan `putar_sinematik` di Inspector node `Adegan1GerbangKota`.

## Perubahan pada level
- `Markers/PlayerSpawn` dipindah ke **(150, 816)** = di atas jalan layang. Sebelumnya (144, 960): pemain jatuh ke jalan bawah.
- Kanal kering: `KanalDinding` adalah dinding belakang di bawah jalan layang (x 64–1728). Dinding ini terlihat utuh di celah jalan (kolom 40–46). Jalan bawah = dasar kanal.
- Lapisan jauh (`LapisanJauh`, scroll 0,25 = sama dengan Midground): jembatan bertingkat antar menara + lampu kota yang berkedip tidak beraturan.
- `LapisanHolo`: papan holografis di menara jauh.
- Node baru `TujuanHUD` di level (script `Umum/Tujuan/tujuan_hud.gd`), dipakai juga oleh adegan berikutnya.

## File baru / diubah
| File | Keterangan |
|---|---|
| `adegan1_gerbang.gd/.tscn` | alur adegan (AI) |
| `Umum/Tujuan/tujuan_hud.gd` | HUD tujuan: `atur(teks)`, `selesai()` (AI) |
| `Umum/Dialog/sinematik.gd` | bilah hitam, layar pudar, kartu judul, tahan-E-lewati (AI) |
| `Umum/Nara/nara.gd` | + `kilat_gelang()`, `posisi_gelang()`, `hentikan_bicara()` (AI) |

## Untuk tim
- **Simbol kota** di papan holo sementara berupa bingkai "[ ]" bawaan aset. Gambarlah simbol Kota Ananta (± 20×16 px, warna emas) lalu ganti `Gambar/papan_holo_1.png` dan `papan_holo_2.png`.
- Ukuran dan posisi terowongan bisa diatur langsung di node `Terowongan`.
- Teks dialog diambil dari naskah. Durasi tiap gelembung dihitung dari panjang kalimat.

## Kredit gambar
| Gambar | Sumber | Pembuat | Lisensi |
|---|---|---|---|
| terowongan_akar.png: bingkai akar, gumpalan batu, batu kecil | Legacy-Fantasy High Forest (aset milik tim, `Tileset/Legacy-Fantasy...`) | Anokolisa (itch.io) | sesuai lisensi aset yang sudah dipakai tim |
| kanal_dinding.png: bata berlumut | Legacy-Fantasy High Forest (aset tim) | Anokolisa (itch.io) | sesuai lisensi aset yang sudah dipakai tim |
| jembatan_bertingkat.png: dek & penyangga jembatan | Warped City 2 – https://opengameart.org/content/warped-city-2 | ansimuz | CC0 |
| papan_holo_1-4.png | Warped City 2 (banner-a) | ansimuz | CC0 |

**Keterbukaan AI.** Pemotongan, pewarnaan ulang, dan penyusunan gambar di atas dilakukan oleh script `gen_adegan1.py` yang ditulis dengan bantuan AI (Claude). Beberapa bentuk sederhana **digambar langsung oleh script**:
- rongga gelap dan cahaya hijau di dalam terowongan
- garis bekas air, retakan lumpur, dan lubang saluran di dinding kanal
- pagar tipis jembatan
- `lampu_titik.png` (titik cahaya 9×9)

Kalau dosen menghitung bentuk-bentuk itu sebagai aset AI, tim bisa menggantinya dengan gambar sendiri. Ukuran file yang sama tidak wajib.
