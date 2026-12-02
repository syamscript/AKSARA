# SPEK Bab 1 Adegan 4: Ujian Pertama (gameplay, Aula Utama Karantina)

Dibuat dengan bantuan AI (Claude); silakan direvisi tim.
Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (x 4480–6080), script `adegan4_ujian.gd` pada node `Adegan4`.
Pengganti pertarungan: **Usulan A "potong & kurung"** + Perfect Dodge. Sistem bersama: lihat `../Adegan3_RuangDekontaminasi/SPEK_ADEGAN3.md`.

## Perubahan dari denah yang disetujui
Sel karantina dibuat sebagai **sel lubang di lantai** (3 tile lebar, 2 tile dalam), bukan sel berdiri di lantai.
Alasannya: sel di lantai yang jerujinya sudah turun akan **menutup jalan** bagi Aksa, Alya, dan mutan berikutnya.
Jeruji lubang yang tertutup menjadi lantai yang bisa dilewati. Mekaniknya tetap: hindari → pancing → tebas 3 kabel → jeruji menutup → terkurung.

## Alur
1. Masuk dari pintu otomatis → cahaya merah memenuhi aula (lampu darurat berdenyut), alarm; **tiga mutan bangkit dari bayang-bayang** (memudar masuk bergantian).
2. NARA / AKSA "Alya, tetap di belakangku." / ALYA. Alya berjaga di **langkan** dekat pintu (`jaga_di`); mutan tidak bisa mencapai langkan. Fragmen arsip opsional ke-2 di langkan (R).
3. Bilah Sword Saber menyala lagi. Prompt (teks naskah) **"[Shift] Menghindar tepat sebelum serangan musuh untuk melakukan Perfect Dodge"** + NARA (pola serangan, persis naskah).
4. Mutan 1 mengejar. HUD "Hindari terjangan mutan". Setelah satu terjangan dihindari (atau Aksa melewati mutan), HUD "Pancing mutan ke sel lantai (0/3)".
5. Pola tiap sel: lompati lubang sel (lompat ganda), berdiri di seberang dekat kotak kabel. Mutan berhenti di tepi lubang → kristal menyala → menerjang ke arah Aksa → **terperosok** ke lubang, pusing → tebas 3 kabel → jeruji menutup lubang → terkurung. Pusing habis: mutan memanjat keluar di sisi yang jauh dari Aksa.
6. Setelah sel pertama, mutan 2 & 3 ikut mengejar bersamaan. Kena terjangan = terdorong mundur, **tanpa HP**.
7. Sel ke-3 menutup → **energi pedang mereda perlahan** (bilah meredup), lampu merah padam. AKSA (mengatur napas) / ALYA / AKSA / NARA (tersenyum bangga: Nara menyala penuh) / AKSA / NARA. HUD "Cari akses lift menuju Rimba Niskala". Pintu di ujung aula terbuka ke Adegan 5 (`adegan5_siap = true`; false = tetap terkunci).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Pintu otomatis terbuka menuju aula luas | pintu Adegan 3 → aula (50 tile, plafon 11 tile) |
| ✅ | Tiga mutan awal bangkit dari bayang-bayang | 3 mutan memudar masuk bergantian |
| ✅ | Cahaya merah memenuhi ruangan | 4 lampu merah berdenyut + dinding di-tint merah |
| ✅ | NARA / AKSA / ALYA | persis naskah |
| ✅ | Prompt [Shift] Perfect Dodge | teks prompt persis arahan naskah; Perfect Dodge = waktu melambat |
| ✅ | NARA (pola: hindari saat kristal menyala, serang dari titik buta) | **persis naskah** (keputusan pengguna: kata "serang" tidak diubah) |
| 🔁 | Pemain bertarung melawan ketiga mutan | mengurung ketiga mutan di sel lantai |
| 🔁 | Setelah musuh terakhir mati | setelah jeruji sel terakhir menutup |
| ✅ | Energi dari pedang mereda perlahan | bilah meredup 2,5 dt |
| ✅ | AKSA / ALYA / AKSA / NARA (tersenyum bangga) / AKSA / NARA | persis naskah; ekspresi ➖ (Nara menyala penuh) |

## Teks BUKAN dari naskah
- HUD: "Hindari terjangan mutan", "Pancing mutan ke sel lantai (n/3)", "Cari akses lift menuju Rimba Niskala".
- Petunjuk layar: "Lompati lubang sel, tunggu mutan menerjang ke arahmu".
- Fragmen arsip "FRAGMEN ARSIP: Papan Prosedur Aula" (judul & isi).

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan |
|---|---|---|
| jeruji sel | `Umum_Bab1/Gambar/kandang_rana.png` (Rough Industrial Combat Props, Reactorcore, CC0) | diskala (2; 0,33) jadi jeruji datar, di-tint |
| kotak kabel | `Umum_Bab1/Gambar/kotak_kabel.png` (Reactorcore, CC0) | – |
| pagar langkan, tanda peringatan | `props_urban.png`, Tech Base Modules (Reactorcore) | AtlasTexture / dipakai ulang |
| mutan | lihat SPEK_ADEGAN3 | – |

Bentuk digambar script: rantai jeruji (Line2D), dasar lubang (ColorRect gelap), kabel penahan.

## Slot tim
- Sprite jeruji lantai & kerekan; animasi Aksa mengatur napas; ekspresi Nara tersenyum.
- SFX alarm khusus (sekarang `SFX/UI/error_02.wav`).
