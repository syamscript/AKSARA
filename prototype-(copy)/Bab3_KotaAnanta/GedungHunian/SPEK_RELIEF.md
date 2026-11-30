# Spesifikasi Relief Aksara – untuk Game Artist (Baginda / Rachman)

Relief aksara adalah ciri khas Nusantara utama menurut GDD bagian 7 (*pola geometris terinspirasi aksara,
siluet candi dan relief*). Karena dosen melarang aset AI, relief ini **harus digambar tim**.
Bingkai dan slotnya sudah disiapkan di level, jadi tinggal menggambar lalu menempelkan.

## Ukuran & file
- **64 × 64 px**, PNG dengan background transparan, gaya pixel art (tanpa anti-aliasing).
- Akan dipasang di dalam bingkai 96 × 96 yang sudah ada.
- Nama file: `relief_aksara_01.png` … `relief_aksara_06.png`, disimpan di `Bab3_KotaAnanta/GedungHunian/Relief/`.
- Opsional: versi menyala `relief_aksara_01_nyala.png` (garis aksara jadi emas terang). Dipakai saat Aksa memakai Resonansi di dekatnya, sesuai storyline: *pola aksara emas menyala saat Resonansi aktif*.

## Palet (agar menyatu dengan Kota Ananta)
| Peran | Hex |
|---|---|
| batu gelap (dasar) | `#2a313b` |
| batu tengah | `#4a5361` |
| batu terang (sisi terkena cahaya, kiri atas) | `#7d8794` |
| aksen emas redup | `#8a6a33` |
| emas menyala (versi `_nyala`) | `#e0b860` |
| aksen biru-hijau | `#3a9c8f` |

## Ide motif (pilih 6, boleh campur)
1. Satu huruf aksara Nusantara besar di tengah, misalnya Had Lampung, Hanacaraka, Lontara, Surat Batak, atau Aksara Bali.
2. Lingkaran tiga jalur menuju pusat, untuk foreshadowing monumen kristal di Alun-alun Arsip (Bab 3, Adegan 3).
3. Relief manusia, akar, dan pola geometris (storyline: *pilar dengan relief manusia, akar, dan pola geometris*).
4. Tujuh kapsul dalam satu baris (petunjuk "Subjek 07").
5. Pola tumpal atau segitiga khas kain Nusantara, sebagai pinggiran.
6. Tulisan pendek "ANANTA" dalam aksara.

## Cara memasang (tanpa kode)
1. Simpan PNG ke `Bab3_KotaAnanta/GedungHunian/Relief/`.
2. Buka `Bab3_KotaAnanta/GedungHunian/dekor_ananta.tscn` di Godot.
3. Pilih node `ReliefAksara_1` … `ReliefAksara_6`, lalu seret PNG ke properti **Texture**.

## Posisi slot
| Node | Lokasi |
|---|---|
| ReliefAksara_1, _2 | Gedung hunian, dinding lantai atas, di atas lubang lantai |
| ReliefAksara_3, _4 | Gedung hunian, koridor bawah dekat terminal |
| ReliefAksara_5, _6 | Area 5, dinding lantai bawah kanal Adegan 4 (x 8690 dan 9095, y 1160) |
