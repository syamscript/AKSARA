# SPEK Bab 1 Adegan 3: Ruang Dekontaminasi (sinematik → gameplay)

Scene: `Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn` (x 3456–4416), script `adegan3_dekontaminasi.gd` pada node `Adegan3`.
Pertarungan memakai **Fight Mode mengetik** (sistem PR #10, dipilih pengguna 5 Des 2026; sebelumnya Usulan A "potong & kurung").

## Alur
0. Setelah peringatan Nara (akhir Adegan 2), pintu dekontaminasi terbuka saat Aksa mendekat. Masuk ruangan → pintu menutup di belakang.
1. Aksa berjalan ke tengah ruangan bundar, menatap mayat penjaga yang memegang gagang logam. Mutan kristal (**golem kristal**, aset PR #10) **jatuh dari ventilasi** di belakang Aksa (hentakan + guncangan). Musik berganti ke `combat.ogg`.
2. ALYA (mundur sedikit) "Aksa, di belakangmu!" → mutan mengayun, **waktu melambat** (×0,25) + prompt **[Shift] Menghindar** → AKSA "Gerakannya lebih lambat dari yang di atas, tapi…"
3. Mutan menerjang; Aksa **berguling** ke mayat penjaga dan mengambil gagang.
4. Prompt naskah **"[Klik Kiri] / [K] untuk Serang"** → bilah energi biru menyala dan menebas, kilat layar, mutan terdorong → spanduk **SWORD SABER DIPEROLEH**. NARA / AKSA.
5. **Tutorial serangan 3 hit = FIGHT MODE latihan** (`Umum_Bab1/fight_mode.gd`): mutan mendekat; HUD "Kalahkan mutan dengan Sword Saber"; petunjuk "Ketik kata yang muncul: [TANGKIS] saat diserang, [PUKUL] / [HANTAM] untuk menyerang". Giliran bergantian: **TANGKIS** (bertahan) lalu **PUKUL / HANTAM** (serang), 4 dt per kata. HP mutan 3 (= 3 hit). Latihan: salah ketik **tidak** mengurangi HP Aksa; salah pertama → Nara memberi petunjuk. Mutan tumbang lalu memudar.
6. ALYA / AKSA / NARA "…Simpan senjatamu, Aksa…" → bilah dipadamkan, musik kembali. Pintu otomatis ke aula terbuka. HUD "Masuki aula utama".

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Ruangan bundar besar; mayat penjaga memegang gagang logam panjang | kubah ubin, mayat (sprite tergeletak) + gagang (garis) |
| ✅ | Mutan awal bertubuh kristal tajam jatuh dari ventilasi | golem kristal jatuh dari ventilasi plafon |
| ✅ | ALYA (mundur) "Aksa, di belakangmu!" | Alya mundur 40 px; persis naskah |
| ✅ | AKSA (menghindar) | QTE: waktu melambat + [Shift]; baris persis naskah |
| ✅ | Mutan menerjang; Aksa berguling ke mayat penjaga, mengambil gagang | ayunan mutan + gulingan ke mayat; gagang pindah ke tangan |
| ✅ | Prompt "[Klik Kiri] untuk Serang" | persis naskah + tombol K |
| ✅ | Bilah energi biru menyala. "Sword Saber diperoleh" | bilah biru + tebasan + kilat + spanduk |
| ✅ | NARA / AKSA | persis naskah ("Jangan ragu, Aksa! Ayunkan!") |
| ✅ | Tutorial serangan kombinasi 3 hit | Fight Mode latihan: 3 serangan berhasil = mutan kalah |
| 🟡 | Mutan terkena tebasan dan melebur menjadi debu energi | mutan tumbang (animasi die golem) lalu memudar |
| ✅ | ALYA / AKSA / NARA | persis naskah |

## Teks BUKAN dari naskah
- HUD: "Kalahkan mutan dengan Sword Saber", "Masuki aula utama".
- Petunjuk: "[Shift] Menghindar" (kata dari arahan naskah), "Ketik kata yang muncul: [TANGKIS] saat diserang, [PUKUL] / [HANTAM] untuk menyerang".
- Nara saat salah ketik pertama: "Ketik hurufnya berurutan sebelum garis waktunya habis, Aksa."
- Fight Mode: kata TANGKIS / PUKUL / HANTAM, label "FIGHT MODE", "AKSA", "MUTAN", "Tangkis", "Serang".

## Sistem
- `Umum_Bab1/fight_mode.gd`: tampilan & kendali Fight Mode Bab 1 di atas `Script/Combat/combat_manager.gd` (PR #10). Nyawa Aksa = 3 hati piksel di kanan atas (di latihan tidak berkurang); nyawa musuh tidak ditampilkan. Kata di tengah atas (huruf benar hijau; saat jeda, kata gagal merah). Selama Fight Mode huruf A–Z hanya untuk mengetik dan Aksa dikunci.
- `Script/Combat/combat_manager.gd` (PR #10, ditambah): `kata_bertahan`, `kata_serang`, `hp_pemain_maks`, `hp_monster_maks`, `tanpa_kalah`, `baca_keyboard`, `lukai_monster()`, `hentikan()`. Default tetap seperti PR #10 (DEFENSE / PUNCH-KICK).
- `Script/Combat/golem.gd` (PR #10, ditambah): animasi `walk`, `hadap()`, `jalan_ke()`, `padam()`.
- `sword_saber.gd`: aksi `tebas` = klik kiri / K; `ayun()` dipakai sebagai animasi tebasan di Fight Mode.
- `mutan_kristal.gd`, `zona_kurung.gd`, `kabel_penahan.gd` tidak lagi dipakai Bab 1 (tetap ada; `mutan_kristal.gd` dipakai Bab 2 lewat `mutan_adaptif.gd`).

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan |
|---|---|---|
| `Gambar/mayat_penjaga.png` | Sci fi trooper — Septh, CC0 — https://opengameart.org/content/sci-fi-trooper | frame berdiri **tanpa darah** (baris 2, kolom 1) diputar 90° & digelapkan; diskala 3× |
| `../Umum_Bab1/Gambar/panel_kaca.png`, `kandang_rana.png`, `kotak_kabel.png` | Rough Industrial Combat Props — Reactorcore, CC0 | disalin; kandang di-tint biru (rana) |
| `../Umum_Bab1/Gambar/kristal_mutan.png` | Hexagonal Gemstones — binarystep, CC0 (`Umum/Arsip/Gambar/fragmen.png`) | warna digeser hijau → merah muda pucat |
| mutan (golem kristal) | Golems Pack (versi gratis, Golem 1 + white swoosh VFX) — MonoPixelArt — https://monopixelart.itch.io/golems-pack (`Assets/Enemy/Golem/`, ditambahkan PR #10) | dipakai apa adanya (lisensi: boleh dipakai di proyek, tidak boleh dijual ulang/diedit) |
| ventilasi, atap bilik | Tech Base Modules (Reactorcore) | dipakai ulang dari Bab 1 |

Bentuk digambar script: gagang & bilah Sword Saber (`tekstur_gagang` = slot tim), kilat layar, kotak HP & bar waktu Fight Mode.

## Slot tim
- Sprite gagang Sword Saber (`sword_saber.gd` → `tekstur_gagang`), animasi Aksa menebas & berguling.
- Animasi Aksa menangkis/menghindar & menebas untuk Fight Mode (`player.gd` → `mainkan_aksi()` memakai animasi bernama `block`/`serang` bila ada).
- Sprite mayat penjaga yang lebih besar/khas Saranjana.

## Fragmen arsip (tambahan, BUKAN dari naskah)
- `Dekontaminasi/Fragmen3` x 4280, y 640 (sisi kanan ruangan, sebelum pintu aula): "FRAGMEN ARSIP: Log Ruang Dekontaminasi", ikon alarm (`fragmen_7.png`). Bisa dibaca [R] setelah mutan tumbang.
