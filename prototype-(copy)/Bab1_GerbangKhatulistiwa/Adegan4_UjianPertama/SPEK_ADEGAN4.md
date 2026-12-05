# SPEK Bab 1 Adegan 4: Ujian Pertama (gameplay, Aula Utama Karantina)

Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (x 4480–6080), script `adegan4_ujian.gd` pada node `Adegan4`.
Pertarungan memakai **Fight Mode mengetik** (sistem PR #10, dipilih pengguna 5 Des 2026; menggantikan sel lubang lantai). Sistem bersama: lihat `../Adegan3_RuangDekontaminasi/SPEK_ADEGAN3.md`.

## Alur
1. Masuk dari pintu otomatis → cahaya merah memenuhi aula (lampu darurat berdenyut), alarm, musik `combat.ogg`; **tiga mutan (golem kristal) bangkit dari bayang-bayang** (memudar masuk bergantian di x 5150 / 5560 / 5940).
2. NARA / AKSA "Alya, tetap di belakangku." / ALYA. Alya berjaga di **langkan** dekat pintu (`jaga_di`). Fragmen arsip opsional ke-2 di langkan (R).
3. Bilah Sword Saber menyala lagi. Prompt Perfect Dodge (disesuaikan): **"Ketik [HINDAR] dengan cepat sebelum serangan musuh / untuk melakukan Perfect Dodge"** + NARA (pola serangan, persis naskah).
4. **Tiga Fight Mode berurutan**: tiap mutan berjalan mendekati Aksa lalu Fight Mode dimulai. HUD "Kalahkan mutan (n/3)".
   - Bertahan: ketik **HINDAR** (3 dt). Selesai dengan sisa waktu ≥ 55% = **PERFECT DODGE**: waktu ×0,3 selama 0,8 dt, spanduk "PERFECT DODGE", mutan terhuyung (tidak mengurangi nyawa mutan, agar mutan selalu tumbang tepat di serangan ke-3).
   - Serang: ketik **TEBAS** / **SAYAT** bergantian (Sword Saber menebas). Mutan tumbang di serangan ke-3 (nyawanya tidak ditampilkan); nyawa Aksa 3 hati.
   - Salah huruf / waktu habis = Aksa terkena (kedip merah). HP Aksa habis = spanduk "AKSA TERDESAK - COBA LAGI", **ulangi mutan itu saja** (mutan yang sudah kalah tetap kalah).
5. Mutan ke-3 tumbang → **energi pedang mereda perlahan**, lampu merah padam, musik kembali. AKSA (mengatur napas) / ALYA / AKSA / NARA (tersenyum bangga: Nara menyala penuh) / AKSA / NARA. HUD "Cari jalan menuju Rimba Niskala". Pintu di ujung aula terbuka ke Adegan 5 (`adegan5_siap = true`).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Pintu otomatis terbuka menuju aula luas | pintu Adegan 3 → aula (50 tile, plafon 11 tile) |
| ✅ | Tiga mutan awal bangkit dari bayang-bayang | 3 golem kristal memudar masuk bergantian |
| ✅ | Cahaya merah memenuhi ruangan | 4 lampu merah berdenyut + dinding di-tint merah |
| ✅ | NARA / AKSA / ALYA | persis naskah |
| 🔁 | Prompt [Shift] Perfect Dodge | "Ketik [HINDAR] dengan cepat…" (Fight Mode mengetik); Perfect Dodge = waktu melambat |
| ✅ | NARA (pola: hindari saat kristal menyala, serang dari titik buta) | persis naskah |
| ✅ | Pemain bertarung melawan ketiga mutan | tiga Fight Mode berurutan |
| ✅ | Setelah musuh terakhir mati | mutan ke-3 tumbang lalu memudar |
| ✅ | Energi dari pedang mereda perlahan | bilah meredup 2,5 dt |
| ✅ | AKSA / ALYA / AKSA / NARA (tersenyum bangga) / AKSA / NARA | persis naskah; ekspresi ➖ (Nara menyala penuh) |

## Teks BUKAN dari naskah
- HUD: "Kalahkan mutan (n/3)", "Cari jalan menuju Rimba Niskala".
- Prompt Perfect Dodge versi Fight Mode; spanduk "PERFECT DODGE", "AKSA TERDESAK - COBA LAGI"; kata HINDAR / TEBAS / SAYAT; label "Hindari", "Serang".
- Fragmen arsip "FRAGMEN ARSIP: Papan Prosedur Aula" (judul & isi).

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan |
|---|---|---|
| pagar langkan, tanda peringatan | `props_urban.png`, Tech Base Modules (Reactorcore) | AtlasTexture / dipakai ulang |
| mutan | lihat SPEK_ADEGAN3 | – |

Bentuk digambar script: kotak HP & bar waktu Fight Mode.

## Slot tim
- Animasi Aksa menghindar/menebas (Fight Mode); animasi Aksa mengatur napas; ekspresi Nara tersenyum.
- SFX alarm khusus (sekarang `SFX/UI/error_02.wav`).
