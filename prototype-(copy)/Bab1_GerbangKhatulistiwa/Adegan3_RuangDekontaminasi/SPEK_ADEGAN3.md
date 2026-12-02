# SPEK Bab 1 Adegan 3: Ruang Dekontaminasi (sinematik → gameplay)

Dibuat dengan bantuan AI (Claude); silakan direvisi tim.
Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (x 3456–4416), script `adegan3_dekontaminasi.gd` pada node `Adegan3`.
Pengganti pertarungan: **Usulan A "potong & kurung"** (dipilih pengguna 1 Des 2026). Sword Saber hanya memotong kabel; mutan tidak pernah dilukai.

## Alur
0. Setelah peringatan Nara (akhir Adegan 2), pintu dekontaminasi terbuka saat Aksa mendekat. Masuk ruangan → pintu menutup di belakang.
1. Aksa berjalan ke tengah ruangan bundar (kubah 10 tile), menatap mayat penjaga yang memegang gagang logam. Mutan kristal **jatuh dari ventilasi** di belakang Aksa (hentakan + guncangan).
2. ALYA (mundur sedikit) "Aksa, di belakangmu!" → kristal mutan menyala, **waktu melambat** (×0,25) + prompt **[Shift] Menghindar** → pemain mengetuk Shift → AKSA "Gerakannya lebih lambat dari yang di atas, tapi…"
3. Mutan menerjang; Aksa **berguling** (gerak cepat + sprite berputar) ke mayat penjaga dan mengambil gagang.
4. Prompt **[Klik Kiri] Nyalakan Sword Saber** → bilah energi biru menyala, kilat layar menyilaukan mutan (mundur) → spanduk **SWORD SABER DIPEROLEH**. NARA / AKSA.
5. Gameplay (pengganti tutorial serangan 3 hit): HUD "Pancing mutan ke dalam bilik dekontaminasi". Aksa masuk bilik dari kiri, melompati kaca belakang yang rendah (1,5 tile). Mutan mengejar → kristal menyala (bersiap 0,95 dt) → menerjang → menabrak kaca → **pusing 3,2 dt** di dalam bilik. Prompt **[Klik Kiri] x3 di kotak kabel** → 3 tebasan memutus 3 kabel penahan → rana (kandang) jatuh → **mutan terkurung**, kristalnya meredup.
   - Menebas saat mutan belum pusing di bilik: bilah memantul (bunyi + goyang), muncul petunjuk sekali.
   - Kena terjangan: Aksa terdorong mundur + kilat, **tanpa HP**. Pusing habis sebelum 3 kabel putus: mutan pulih & mengejar lagi (kabel yang sudah putus tetap putus).
6. ALYA / AKSA / NARA "…Simpan senjatamu, Aksa…" → bilah dipadamkan. Pintu otomatis ke aula terbuka. HUD "Masuki aula utama".

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Ruangan bundar besar; mayat penjaga memegang gagang logam panjang | kubah ubin, mayat (sprite tergeletak) + gagang (garis) |
| ✅ | Mutan awal bertubuh kristal tajam jatuh dari ventilasi | mutan kristal jatuh dari ventilasi plafon |
| ✅ | ALYA (mundur) "Aksa, di belakangmu!" | Alya mundur 40 px; persis naskah |
| ✅ | AKSA (menghindar) | QTE: waktu melambat + [Shift]; baris persis naskah |
| ✅ | Mutan menerjang; Aksa berguling ke mayat penjaga, mengambil gagang | terjangan sinematik + gulingan ke mayat; gagang pindah ke tangan |
| 🔁 | Prompt "[Klik Kiri] untuk Serang" | diganti "[Klik Kiri] Nyalakan Sword Saber" |
| ✅ | Bilah energi biru menyala. "Sword Saber diperoleh" | bilah biru + kilat + spanduk |
| ✅ | NARA / AKSA | persis naskah (termasuk "Jangan ragu, Aksa! Ayunkan!") |
| 🔁 | Tutorial serangan kombinasi 3 hit | 3 tebasan memutus 3 kabel penahan rana |
| 🔁 | Mutan terkena tebasan dan melebur menjadi debu energi | mutan terkurung di bilik dekontaminasi, kristal meredup |
| ✅ | ALYA / AKSA / NARA | persis naskah ("latihan pedang", "Simpan senjatamu" tetap) |

## Teks BUKAN dari naskah
- HUD: "Pancing mutan ke dalam bilik dekontaminasi", "Masuki aula utama".
- Prompt/petunjuk layar: "[Shift] Menghindar" (kata dari arahan naskah), "[Klik Kiri] Nyalakan Sword Saber", "Masuk bilik, lompati kaca. Kristal menyala = mutan akan menerjang", "[Klik Kiri] x3 di kotak kabel: putuskan kabel penahan rana", "Kabel hanya bisa diputus saat mutan pusing di dalam bilik".

## Sistem (folder `Umum_Bab1/`, dipakai Adegan 3 & 4)
- `sword_saber.gd`: aksi `tebas` = **klik kiri** atau **K** (ditambah saat runtime). Ayunan hanya mengenai node grup `bisa_ditebas` dalam ±46 px di depan tangan. `nyalakan()`, `redupkan()`.
- `mutan_kristal.gd`: keadaan TIDUR → MENDEKAT → BERSIAP (kristal makin terang) → MENERJANG → PUSING / PULIH → TERKURUNG. Perfect Dodge = menghindar di 0,28 dt terakhir BERSIAP → waktu ×0,3 selama 0,8 dt + pusing lebih lama. `frames_tim` = slot sprite tim.
- `zona_kurung.gd`: jenis `bilik` (dinding kaca rendah + rana) atau `lubang` (Adegan 4). Kabel hanya bisa ditebas saat ada mutan pusing di dalam.
- `kabel_penahan.gd`: 3 kabel, lampu indikator, kotak menyala hijau saat siap ditebas.
- `petunjuk_layar.gd`: prompt tombol & spanduk.

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan |
|---|---|---|
| `Gambar/mayat_penjaga.png` | Sci fi trooper — Septh, CC0 — https://opengameart.org/content/sci-fi-trooper | frame berdiri **tanpa darah** (baris 2, kolom 1) diputar 90° & digelapkan; diskala 3× |
| `../Umum_Bab1/Gambar/panel_kaca.png`, `kandang_rana.png`, `kotak_kabel.png` | Rough Industrial Combat Props — Reactorcore, CC0 | disalin; kandang di-tint biru (rana) |
| `../Umum_Bab1/Gambar/kristal_mutan.png` | Hexagonal Gemstones — binarystep, CC0 (`Umum/Arsip/Gambar/fragmen.png`) | warna digeser hijau → merah muda pucat |
| mutan (badan) | The Guard — knekko, CC0 (`Bab3_.../Adegan4.../Gambar/mutan_*.png`) | dipakai ulang, dicerahkan (modulate) |
| ventilasi, atap bilik | Tech Base Modules (Reactorcore) | dipakai ulang dari Bab 1 |

Bentuk digambar script: gagang & bilah Sword Saber (`tekstur_gagang` = slot tim), kabel penahan (garis), kaca bilik (ColorRect transparan), kilat layar.

## Slot tim
- Sprite gagang Sword Saber (`sword_saber.gd` → `tekstur_gagang`), animasi Aksa menebas & berguling.
- Sprite mutan kristal (`mutan_kristal.gd` → `frames_tim`: animasi `diam`, `jalan`, `terjang`).
- Sprite mayat penjaga yang lebih besar/khas Saranjana.
