# CREDITS — AKSARA (Chill Chamber Studio)

Kredit pusat semua aset di proyek. Rincian per bagian tetap ada di file sumber (ditautkan di bawah).

**Prinsip proyek:** tidak ada gambar buatan AI. Gambar memakai aset tim atau aset gratis buatan manusia
(sebagian besar CC0 dari OpenGameArt, diambil lewat mirror GitHub `zuujis-cc0/opengameart-2d-art-*`).
Pengolahan oleh script (memotong, membalik, memperbesar, memberi warna, menyusun) disebut di SPEK tiap adegan.
Bentuk sederhana yang digambar script didaftar di bagian 5.

Lisensi CC0 1.0: https://creativecommons.org/publicdomain/zero/1.0/ (kredit tidak wajib, tetap dicantumkan).

## 1. Aset milik tim
| Aset | Dipakai di |
|---|---|
| Sprite Aksa (`Desain 1 Aksa*.png`, `left.png`, `right.png`) | `Scene/player.tscn` |
| Sprite Alya (`alya-right.png`, `alya-left.png`; lama) | `Scene/alya.tscn` |
| Sprite Alya baru (`Umum/Alya/Gambar/alya_final.png`, satu pose) | `Umum/Alya/alya_pendamping.tscn` (semua bab & Prolog) |
| Animasi pukulan Aksa (`Umum/Aksa/Gambar/aksa_pukul.png`, 7 frame 64×64) | Fight Mode Bab 1 (`Umum_Bab1/fight_mode.gd`, animasi "serang") |
| Gelembung teks (`bubblechat.png`, `yayaya.png`) | `Umum/Dialog/gelembung.gd` |
| Font `Digital Glitch Demo.ttf`, `OriginTech personal use.ttf` | menu & UI (cek lisensi font demo/personal use sebelum rilis) |
| Legacy-Fantasy High Forest 2.0 (Anokolisa, itch.io) — folder `Tileset/` | terowongan akar & kanal Bab 3 Adegan 1; hutan Rimba Niskala, pohon, semak & lumut gerbang Bab 1 Adegan 5; tanah berumput, jamur/lavender/koral bercahaya, batu berlumut, stalaktit, cabang akar, batang pohon Bab 2 (dipotong `alat_bantu/buat_gambar_bab2.py`) |
| CraftPix Clouds (CraftPix.net, CraftPix Free License — `CraftPix/License.txt`) | menu, kabut Bab 3, awan debu Bab 1 |
| Golems Pack versi gratis — MonoPixelArt (https://monopixelart.itch.io/golems-pack), folder `Assets/Enemy/Golem/White_Swoosh_VFX/` (ditambahkan PR #10 sistem kombat) | mutan kristal (golem) Fight Mode Bab 1 Adegan 3–4 (`Script/Combat/golem.gd`) |

## 2. Gambar CC0 (OpenGameArt)
| Aset | Pembuat | Sumber | Dipakai di |
|---|---|---|---|
| Stone Platformer Tileset | ArlanTR | https://opengameart.org/content/stone-platformer-tileset | ubin City Ruins (semua bab), pilar |
| Dark Ground, Ground, Wall, Buildings | Kutejnikov | https://opengameart.org/content/dark-ground , /ground-4 , /wall-3 , /buildings-4 | ubin & latar City Ruins, siluet kota Bab 1 |
| Underground sidescroller background | Emcee Flesher | https://opengameart.org/content/underground-sidescroller-background | latar gua Bab 3 |
| Skyline Background | FabinhoSC | https://opengameart.org/content/skyline-background | latar kota jauh Bab 3 |
| City Scrollable Background Pixel Art | Quantiset | https://opengameart.org/content/city-scrollable-background-pixel-art | jendela Menara Distribusi; peta kota di Ruang Inti Rimba Bab 2 Adegan 7 |
| Sci fi trooper | Septh | https://opengameart.org/content/sci-fi-trooper | mayat penjaga Bab 1 Adegan 3 (frame berdiri tanpa darah, diputar tergeletak) |
| Tech Base Modules | Reactorcore | https://opengameart.org/content/tech-base-modules | terminal, pintu, panel (Bab 2, 3); terminal berlumut, panel akar & simpul, gerbang Rimba (dari sisi hutan) Bab 2 Adegan 1–2; kabin lift, poros & kisi tiang tambat, panel dinding & balok koridor (Bab 1); bingkai gerbang, daun gerbang, panel & simpul Rimba (Bab 1 Adegan 5); emblem NARA; simpul kolam, panel pemeliharaan, panel dinding Ruang Memori, simpul arena & tubuh Sang Penjaga Bab 2 Adegan 3–7 |
| Smooth Physics Obstacle Props, Rough Industrial Combat Props | Reactorcore | https://opengameart.org/content/smooth-physics-obstacle-props , /rough-industrial-combat-props | peti, tong, batu, lengan robot (Bab 1, 3); panel kaca bilik, kandang (rana/jeruji), lemari listrik (kotak kabel) Bab 1 Adegan 3–4 |
| Lamps, Lights n Torches | Reactorcore | https://opengameart.org/content/lamps-lights-n-torches | lampu dinding/plafon Bab 3 |
| Nature Props Surface Forest | Reactorcore | https://opengameart.org/content/nature-props-surface-forest | tanaman, sulur, akar plafon (Bab 3); tekstur kulit akar raksasa (Bab 1, Bab 2); jerat akar, akar penyapu, lengan Penjaga, kelopak bunga Bab 2 Adegan 3–7 |
| Plasma Electric Effect Animations ("Loop Electrical Charging") | Reactorcore | https://opengameart.org/content/plasma-electric-effect-animations | percikan kabel memercik (Bab 1 Adegan 2) |
| Warped City 2 | ansimuz | https://opengameart.org/content/warped-city-2 | papan holo, Echo warga, hologram Balairung; kilasan kolam & ilmuwan di Ruang Memori Bab 2 Adegan 4, 7 |
| Warped Sci-Fi Lab | ansimuz | https://opengameart.org/content/warped-sci-fi-lab | kapsul energi |
| Warped Vehicles | ansimuz (bebas dipakai & diubah) | https://opengameart.org/content/warped-vehicles | kendaraan hover |
| MegaBot Areas Pack 1 | ansimuz | https://opengameart.org/content/megabot-areas-pack-1 | pipa besar, pelat logam; pilar logam purba Bab 2 Adegan 1; rangka Sang Penjaga, tangkai bunga ruang inti Bab 2 Adegan 6–7 |
| Dancing Girl Sprites | ansimuz | https://opengameart.org/content/dancing-girl-sprites | Echo Ibu |
| Indoor Office Appliances | semtex99 | https://opengameart.org/content/indoor-office-appliances | meja, monitor, server, lampu neon plafon (Bab 1, 3) |
| Lamp Post | matepore | https://opengameart.org/content/lamp-post | tiang lampu bengkok |
| Boy Npc | Blind Harpy Gamedev | https://opengameart.org/content/boy-npc | Echo Anak; siluet anak di memori terakhir Bab 2 Adegan 7 |
| Framed Artwork | GotMop | https://opengameart.org/content/framed-artwork | bingkai foto |
| Oldschool FPS decoration sprites | knekko | https://opengameart.org/content/oldschool-fps-decoration-sprites | isi jendela dapur/makan |
| The Guard | knekko | https://opengameart.org/content/the-guard | siluet Mutan Kota (sementara) & badan mutan kristal Bab 1 (dicerahkan); badan Mutan Adaptif Bab 2 (turunan mutan kristal Bab 1) |
| Hexagonal Gemstones | binarystep | https://opengameart.org/content/hexagonal-gemstones | kristal monumen, fragmen arsip; kristal mutan Bab 1 (warna digeser ke merah muda); Mutan Adaptif, kepompong, kristal memori & kristal ruang inti Bab 2 Adegan 3–7 |
| Shrine or Gravestone | simranzenov | https://opengameart.org/content/shrine-or-gravestone | alas monumen, patung sementara |
| Blue Ball | Pixel Archer | https://opengameart.org/content/blue-ball | badan NARA |
| Simple Keyboard Input Prompts | Pixel 3D X | https://opengameart.org/content/simple-keyboard-input-prompts | ikon tombol E/R/Q |

**Prolog (Bab 0) memakai ulang aset di atas, tanpa aset baru:** ubin City Ruins (Stone Platformer / Kutejnikov), panel dinding &
pintu (Tech Base Modules), kapsul (Warped Sci-Fi Lab), monitor & lampu neon (Indoor Office Appliances), brankar & kabel memercik
(Bab 1), **siluet sementara** Aron / Dr. Sagara / anggota ekspedisi dari warga Echo (Warped City 2, digelapkan), **mutan akar** dari
The Guard (knekko, siluet Mutan Kota Bab 3), awan & langit (CraftPix Clouds), simpul energi (Bab 1 Adegan 5), rak (lemari kaca Bab 3),
lift & tiang tambat (Bab 1 Adegan 1), kristal (fragmen arsip), Alya (sprite tim), Nara (Blue Ball), siluet kota & reruntuhan
(City Ruins backgrounds). The Architect = siluet The Guard diperbesar. Musik `BGM/bab0_prolog_saranjana.ogg` dan `BGM/boss_architect.ogg`.

## 3. Musik
Semua CC0 1.0 dari OpenGameArt — daftar lengkap: `AKSARA_Musik/AKSARA_Musik/CREDITS.md`.
Bab 1 memakai `BGM/bab1_permukaan_karantina.ogg` = "Lone Scavenger" oleh vitalezzz (https://opengameart.org/content/lone-scavenger).

## 4. Efek suara
Daftar lengkap: `SFX/CREDITS.md` — rekaman gamelan CDM (Artistic License 2.0, `SFX/LISENSI/`), rekaman lapangan
OpenGameArt (CC0), dan paket Kenney (CC0).

## 5. Bentuk sederhana yang digambar script (bukan gambar, bukan AI) — slot tim
| Bentuk | File | Keterangan |
|---|---|---|
| Brankar medis | `Bab1_.../Adegan2_ReruntuhanKarantina/Gambar/brankar*.png` | digambar `alat_bantu/buat_gambar_bab1.py` (persegi/garis/lingkaran) karena tidak ada aset CC0 brankar. **Slot tim.** |
| Akar raksasa | `bab1_fasilitas.tscn` node `Akar/*` | Line2D melengkung dengan tekstur kulit dari Nature Props (Reactorcore) |
| Aksara emas menjalar | `Bab1_.../Adegan2_ReruntuhanKarantina/aksara_emas.gd` | garis patah & titik emas, **bukan huruf aksara**. Slot tim `tekstur_tim`. |
| Gagang & bilah Sword Saber | `Bab1_.../Umum_Bab1/sword_saber.gd` | garis cahaya & gagang digambar script. **Slot tim** `tekstur_gagang`. |
| Kabel penahan, kaca bilik, rantai jeruji, dasar sel lubang | `Bab1_.../Umum_Bab1/kabel_penahan.gd`, `bab1_fasilitas.tscn` | garis / ColorRect |
| Akar gerbang bercahaya, pijakan akar, aliran energi, bar Resonansi, partikel kunang | `bab1_fasilitas.tscn` node `Rimba/*`, `Hutan/Kunang`; `Bab1_.../Adegan5_PintuRimba/adegan5_pintu_rimba.gd` | Line2D (tekstur kulit akar + lapisan pendar), ColorRect, GPUParticles2D bertekstur `cahaya_radial`. Ekspresi Alya/Aksa diganti getar & sprite dipendekkan — **slot tim** animasi |
| Langit debu | `bab1_fasilitas.tscn` node `Latar/Langit` | GradientTexture2D bawaan Godot |
| Akar Rimba Niskala (melilit pilar, menutup terowongan, tangga, lintasan, jembatan), aliran energi, spora & tetesan air | `Bab2_RimbaNiskala/bab2_hulu.tscn`, `Umum_Bab2/akar_tumbuh.gd` | Line2D bertekstur kulit akar + lapisan pendar; partikel bertekstur `cahaya_radial`. **Slot tim** sprite akar khusus |
| Bab 2 Adegan 3–7: pola aksara simpul & relief (`Adegan4_KolamMemori/simbol_aksara.gd`, garis, **bukan huruf aksara**, slot `tekstur_tim`), pola gelombang pindai, debu energi mutan, peta jaringan & 7 lingkaran cahaya Ruang Memori, gangguan cahaya wajah, semburan uap katup, bar indikator habitat, gelombang & duri Penjaga, busur pengisian simpul, bar "ENERGI PENJAGA", layar putih | `Bab2_RimbaNiskala/Adegan3..7_*/*.gd`, `bab2_kolam.tscn`, `bab2_sanctum.tscn` | Line2D / ColorRect / `_draw()` / partikel. Rincian di `SPEK_ADEGAN3..7.md`. **Slot tim** |
| Bunyi tetesan air | `Bab2_RimbaNiskala/Umum_Bab2/bunyi_tetesan.gd` | **bunyi** dibuat script (gelombang sinus pendek yang meluruh), bukan rekaman & bukan AI. **Slot SFX tim** |
| Cahaya | `Umum/Cahaya/cahaya_radial.tres` | GradientTexture2D bawaan Godot |
| Lainnya (Bab 3) | lihat SPEK tiap adegan | kerucut pandang mutan, bukaan pintu, panel peta arsip, pita aksara pilar |
| Prolog: aksara emas di lengan (Resonansi), akar & serat cahaya mutan, kerucut pandang, goresan hitungan hari, kaca observasi, kamera pengawas, interkom, panel pintu, tembakan energi Aron, ceruk dinding, pintu pembatas, kotak kaca & kain, sel cadangan, jalur energi, bar arus, pagar & penyangga dek, tuas lift, langit fajar (GradientTexture2D), akar & aksara Ruang Inti, pilar cahaya, The Architect (mata, simpul, akar, lengan), bayi, senter, panel montase, judul AKSARA | `Bab0_Prolog/Umum_Prolog/*.gd`, `Bab0_Prolog/Adegan3_*`, `Adegan4_*`, `prolog_saranjana.tscn` | Line2D / ColorRect / Polygon2D / PointLight2D. **Slot tim** (sprite tokoh: `frames_tim`) |

## 6. Perlu dikonfirmasi tim
- `Bab2_RimbaNiskala/Balairung/Gambar/lorong_ananta.png` (96×144): tampak disusun dari ubin batu City Ruins yang di-tint biru (bagian 2: Stone Platformer / Kutejnikov), tetapi asal pastinya tidak tercatat di SPEK. Mohon konfirmasi.
- Font demo / personal use (bagian 1) perlu dicek lisensinya bila game dirilis.
- Golems Pack (MonoPixelArt): menurut halaman itch.io boleh dipakai di proyek komersial maupun tidak, tetapi **tidak boleh dijual ulang, didistribusikan ulang, atau diedit**. Repo publik berisi file PNG aslinya — mohon tim memastikan ini masih sesuai (mis. repo privat, atau minta izin pembuat). Sprite dipakai apa adanya (tidak di-tint).
- `Bab3_KotaAnanta/CityRuins/Lights/light_cyan.png` (diduga buatan AI) **sudah dihapus** (1 Des 2026); alat lama `build_city_ruins.gd` kini memakai `cahaya_radial.tres`.

Rincian per bagian: `Bab3_KotaAnanta/CityRuins/CREDITS_ASET.md`, `Bab3_KotaAnanta/GedungHunian/CREDITS_DEKOR.md`,
SPEK tiap adegan Bab 3, `Bab2_RimbaNiskala/Adegan*/SPEK_ADEGAN*.md`, `Bab2_RimbaNiskala/Balairung/SPEK_BALAIRUNG.md`, `Bab1_GerbangKhatulistiwa/Adegan*/SPEK_*.md`.
