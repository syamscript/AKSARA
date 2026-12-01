# Spesifikasi Cincin Aksara NARA - untuk Game Artist (Baginda / Rachman)

NARA kini berwujud **bola bermata** (aset CC0). Cincin aksara bersifat **opsional**: bila tim menggambar
`cincin_aksara.png`, cincin otomatis muncul mengelilingi bola sebagai: inilah ciri khas Nusantara milik Nara (GDD bagian 7: *pola geometris terinspirasi aksara*).
Karena dosen melarang aset AI, cincin ini **harus digambar tim**. Script sudah siap: cukup simpan file PNG-nya.

## File yang dibuat
| File | Wajib? | Isi |
|---|---|---|
| `Umum/Nara/Gambar/cincin_aksara.png` | wajib | cincin biasa (saat Nara diam) |
| `Umum/Nara/Gambar/cincin_aksara_nyala.png` | opsional | versi menyala (saat Nara bicara / menemukan sesuatu) |

Template ada di `Umum/Nara/Gambar/_template_cincin_aksara.png`. Buka di Aseprite/LibreSprite/Piskel lalu gambar di layer baru.
Hapus garis bantu (magenta, cyan, kuning) sebelum menyimpan.

## Ukuran & format
- **1 frame:** 48 x 48 px. Pixel art tanpa anti-aliasing, background transparan.
- **Animasi berputar (disarankan):** 4 frame berjajar ke samping, jadi lembar **192 x 48 px**.
  Script otomatis mengenali lembar 4 frame (lebar = 4 x tinggi) dan memutarnya sebagai animasi.
  Tiap frame, geser huruf aksara sekitar 1/4 jarak antar-huruf searah jarum jam.
  Jangan memakai rotasi otomatis karena hasil pixel art-nya pecah.
- **Tanpa animasi:** cukup 1 frame 48 x 48. Cincinnya diam tapi tetap berpendar.
- **Pita cincin:** di antara lingkaran luar (diameter ~44) dan dalam (diameter ~30), lebarnya sekitar 7 px.
  Bola Nara berdiameter sekitar 18 px; pita cincin mengelilinginya tanpa tertutup.

## Palet
| Peran | Hex |
|---|---|
| emas gelap | `#8a6a33` |
| emas | `#c19a48` |
| emas terang / versi nyala | `#e0b860` |
| bayangan | `#2a313b` |
| aksen teal (opsional, menyambung dengan bola) | `#3a9c8f` |

## Ide isi cincin
1. **Tulisan "NA-RA" dalam aksara Nusantara**, diulang mengelilingi cincin. Contoh:
   - Hanacaraka/Jawa: ꦤ (na) + ꦫ (ra)
   - Lontara/Bugis: ᨊ (na) + ᨑ (ra)
   - Aksara Lampung (Had Lampung) juga cocok bila ingin lokal Lampung. Pastikan bentuknya dari referensi tepercaya.
   Cek bentuk huruf ke sumber resmi atau buku aksara. **Jangan** menyalin dari gambar AI.
2. Selingi tiap huruf dengan **titik atau tumpal kecil** sebagai pemisah.
3. Untuk versi `_nyala`: warna emas lebih terang dan beri 1 px piksel terang di tiap huruf.

## Cara memasang (tanpa kode)
1. Simpan `cincin_aksara.png` (dan opsional `cincin_aksara_nyala.png`) ke `Umum/Nara/Gambar/`.
2. Buka Godot sekali agar file ter-import. Selesai: script `nara.gd` otomatis memakai cincin baru
   dan berhenti memakai cincin geometris sementara.
3. Agar tetap pixel-perfect: di Import dock pilih file PNG, pastikan **Filter = Nearest** (default proyek sudah begitu).

## Mengembalikan ke cincin sementara
Hapus atau ganti nama `cincin_aksara.png`. Nara kembali tampil tanpa cincin.
