# SPEK Bab 1 Adegan 4: Ujian Pertama (gameplay, Aula Utama Karantina)

Scene: `Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn` (x 4480–6080), script `adegan4_ujian.gd` pada node `Adegan4`.
Pertarungan memakai **Fight Mode mengetik** (sistem PR #10, dipilih pengguna 5 Des 2026; menggantikan sel lubang lantai). Sistem bersama: lihat `../Adegan3_RuangDekontaminasi/SPEK_ADEGAN3.md`.

## Alur
1. Masuk dari pintu otomatis → cahaya merah memenuhi aula (lampu darurat berdenyut), alarm, musik `combat.ogg`; **satu mutan (golem kristal) bangkit dari bayang-bayang** (memudar masuk di x 5150). Naskah menulis tiga mutan; dikurangi jadi satu atas keputusan tim (5 Des 2026).
2. NARA / AKSA "Alya, tetap di belakangku." / ALYA. Alya berjaga di **langkan** dekat pintu (`jaga_di`). Fragmen arsip opsional ke-2 di langkan (R).
3. Bilah Sword Saber menyala lagi. Prompt menghindar (disesuaikan, **tanpa Perfect Dodge** atas keputusan tim): **"Ketik [HINDAR] sebelum serangan musuh mengenai Aksa / untuk menghindar"** + NARA (pola serangan).
4. **Satu Fight Mode**: Aksa melompati langkan Alya lalu maju ke tengah aula (x 4800); mutan berjalan mendekat, Fight Mode dimulai. Serangan = pukulan. HUD "Kalahkan mutan".
   - Bertahan: ketik **HINDAR** (3 dt). Berhasil = Aksa mundur menjauhi mutan (bayangan transparan) lalu maju lagi ke tempat semula. Tidak ada Perfect Dodge / waktu melambat.
   - Serang: ketik **TEBAS** / **SAYAT** bergantian (Sword Saber menebas). Mutan tumbang di serangan ke-3 (nyawanya tidak ditampilkan); nyawa Aksa 3 hati.
   - Salah huruf / waktu habis = Aksa terkena (kedip merah). HP Aksa habis = spanduk "AKSA TERDESAK - COBA LAGI", **ulangi pertarungan** dengan nyawa penuh.
5. Mutan tumbang → **energi pedang mereda perlahan**, lampu merah padam, musik kembali. AKSA (mengatur napas) / ALYA / AKSA / NARA (tersenyum bangga: Nara menyala penuh) / AKSA / NARA. HUD "Cari jalan menuju Rimba Niskala". Pintu di ujung aula terbuka ke Adegan 5 (`adegan5_siap = true`).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Pintu otomatis terbuka menuju aula luas | pintu Adegan 3 → aula (50 tile, plafon 11 tile) |
| 🔁 | Tiga mutan awal bangkit dari bayang-bayang | **diubah: 1 golem kristal** (keputusan tim) |
| ✅ | Cahaya merah memenuhi ruangan | 4 lampu merah berdenyut + dinding di-tint merah |
| 🔁 | NARA / AKSA / ALYA | persis naskah, kecuali NARA "Tiga target mendekat. Mereka…" → "Satu target mendekat. Ia…" |
| 🔁 | Prompt [Shift] Perfect Dodge | **diubah:** "Ketik [HINDAR] sebelum serangan musuh…" (Fight Mode mengetik); Perfect Dodge ditiadakan (keputusan tim) |
| 🔁 | NARA (pola: hindari saat kristal menyala, serang dari titik buta) | "mereka" → "-nya" (satu mutan) |
| 🔁 | Pemain bertarung melawan ketiga mutan | **diubah: satu Fight Mode** (mutan tumbang di serangan ke-3) |
| ✅ | Setelah musuh terakhir mati | mutan tumbang lalu memudar |
| ✅ | Energi dari pedang mereda perlahan | bilah meredup 2,5 dt |
| ✅ | AKSA / ALYA / AKSA / NARA (tersenyum bangga) / AKSA / NARA | persis naskah; ekspresi ➖ (Nara menyala penuh) |

## Teks BUKAN dari naskah
- HUD: "Kalahkan mutan", "Cari jalan menuju Rimba Niskala".
- Prompt menghindar versi Fight Mode; spanduk "AKSA TERDESAK - COBA LAGI"; kata HINDAR / TEBAS / SAYAT; label "Hindari", "Serang".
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
