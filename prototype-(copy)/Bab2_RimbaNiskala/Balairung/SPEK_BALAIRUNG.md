# PROTOTIPE: THE LAST CONSENSUS - Sidang Lima Bayangan (Balairung Lima Nadi)

**Status:** prototipe untuk diuji tim. Belum masuk storyline resmi.
Konsep awal dibantu ChatGPT, lalu direvisi. Script `balairung.gd` ditulis dengan bantuan AI (Claude).
Usulan posisi di cerita: **akhir Bab 2**, setelah Adegan 7 "Ingatan yang Tertinggal", sebagai gerbang transit menuju Kota Ananta.

Scene: `Bab2_RimbaNiskala/Balairung/balairung_lima_nadi.tscn` (jalankan dengan F6).

## Kontrol
| Tombol | Fungsi |
|---|---|
| E di depan pilar | interogasi hologram (dengar kesaksian / Resonance Pulse / perjanjian) |
| E di konsol (dekat gerbang) | putusan akhir |
| R | tabel kesaksian catatan Nara |
| Esc | tutup menu |

## Aturan
- Tepat **2 dari 5** kesaksian benar. Pemain memilih **gerbang** (A-D) dan **2 hologram** yang kesaksiannya benar.
- Kesaksian **Jagat tersembunyi** dan hanya bisa dibuka dengan Resonance Pulse.
  Tanpa kesaksian Jagat, hitungan set pertama tampak menunjuk **A**. Ini jebakan yang disengaja.
- **3 Resonance Pulse.** Sisa Pulse terlihat dari **cahaya Nara** yang meredup tiap Pulse dipakai.
- Putusan salah: gerbang menolak dan Nara memberi petunjuk bertahap.
  Pada kesalahan ke-2, kesaksian **diacak ulang** ke set lain, jadi menebak satu per satu tidak efektif.
- Nilai: PERFECT VERDICT (tanpa salah), CLEAR (1 salah), ORDINARY CLEAR.
  Bonus fragmen arsip bila Pulse yang dipakai paling banyak 1.

## Kunci jawaban (developer)
| Set | Kesaksian (Adikara / Kirana / Wira / Sena / Jagat) | Jawaban | Jujur |
|---|---|---|---|
| 0 | AB / BC / CD / ABC / ACD | **D** | Wira, Jagat |
| 1 | AC / ACD / BCD / BD / BC | **A** | Adikara, Kirana |
| 2 | ACD / BD / ABD / AC / CD | **B** | Kirana, Wira |

Semua set sudah dicek: hanya satu gerbang yang menghasilkan tepat dua kesaksian benar.
Jagat tidak selalu jujur, jadi pemain tidak bisa sekadar "percaya Jagat".

## Peran NARA (prioritas 4: E17-E23)
- **E17** Nara mencatat kesaksian lalu menampilkan **tabel** (R). Tabel hanya mencatat, tidak menghitung jawaban.
- **E18** *"Aku bisa mencatat, tapi aku tidak bisa menilai mereka untukmu."*
- **E19** Tiap Pulse membuat cahaya Nara meredup (`nara.redup`).
- **E20** Petunjuk bertahap setelah putusan salah.
- **E21** Saat Pulse pertama: Sena menyebut "rekonstruksi kesadaran", Nara **berkedip** (`nara.berkedip()`),
  dan Jagat: *"Pendampingmu tampak mengenal tempat ini."* Ini foreshadowing tanpa membocorkan Bab 4.
- **E22** Kirana mencoba memanipulasi Nara, dan Nara menolak.
- **E23** Putusan benar: Nara menyala penuh (`nara.menyala_penuh()`) lalu berkata *"jalur energi mulai stabil"*.

## Perjanjian (versi ringkas)
Hanya **Kirana** (janji memilih B) dan **Wira** (janji memilih C) yang menawarkan perjanjian. Hologram mengingat janji itu.
Kalau Aksa memilih gerbang lain, mereka menyebutnya pengkhianat. Pemain boleh menerima lalu mengingkari janji.

## Yang masih placeholder (perlu tim)
- **5 hologram** masih memakai satu sprite CC0 (Warped City 2, ansimuz) yang diwarnai berbeda.
  Artist perlu mendesain 5 tokoh: Adikara, Kirana, Wira, Sena, Jagat.
- Ruangan memakai tile City Ruins. Balairung asli butuh nuansa ruang sidang purba: relief dan pilar berukir.
- Teks fragmen untuk set 1 dan 2 masih generik.
- Panel UI masih sederhana dan belum memakai tema UI tim.

## Sumber gambar (semua CC0)
Dinding, lantai, dan pilar diambil dari tileset City Ruins (lihat `CREDITS_ASET.md`).
Gerbang, daun gerbang, konsol, dan lempeng dari Tech Base Modules (Reactorcore).
Hologram dari Warped City 2 (ansimuz). Prompt E dari Simple Keyboard Input Prompts (Pixel 3D X).
Suara dari `SFX/Interaction` milik tim.
