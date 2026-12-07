# CREDITS — AKSARA (Chill Chamber Studio)

Satu-satunya daftar kredit & lisensi AKSARA. Semua urusan kredit ada di folder `Kredit/`:
- `Kredit/CREDITS.md` — file ini (gambar, musik, efek suara, font, aset praktikum)
- `Kredit/Lisensi/` — teks lisensi aset pihak luar (bagian 7)
- `Kredit/daftar_kredit.gd` + `Kredit/layar_kredit.gd` — layar KREDIT di menu utama (isi ringkas dari file ini)
- `Kredit/RILIS_ITCH.md` — panduan rilis itch.io

Tabel "Kredit & pengolahan gambar" di SPEK tiap adegan hanya mencatat cara gambar diolah; sumbernya tetap tercatat di sini.

**Daftar isi:** 1 Aset tim · 1a Aset pihak luar berlisensi khusus · 1b Aset praktikum · 2 Gambar CC0 · 2a Rincian City Ruins · 2b Rincian dekor Gedung Hunian · 3 Musik · 4 Efek suara · 5 Bentuk yang digambar script · 6 Perlu dikonfirmasi · 7 Teks lisensi

**Prinsip proyek:** tidak ada gambar buatan AI. Gambar memakai aset tim atau aset gratis buatan manusia
(sebagian besar CC0 dari OpenGameArt, diambil lewat mirror GitHub `zuujis-cc0/opengameart-2d-art-*`).
Pengolahan oleh script (memotong, membalik, memperbesar, memberi warna, menyusun) disebut di SPEK tiap adegan.
Bentuk sederhana yang digambar script didaftar di bagian 5.

Lisensi CC0 1.0: https://creativecommons.org/publicdomain/zero/1.0/ (kredit tidak wajib, tetap dicantumkan).

## 1. Aset milik tim (Chill Chamber Studio)
| Aset | Dipakai di |
|---|---|
| Sprite Aksa (`Desain 1 Aksa*.png`, `left.png`, `right.png`) | `Scene/player.tscn` |
| Sprite Aksa baru (`Aksa_final.png` jalan/lari, `Aksa_hit.png` animasi hit, `Aksa_kick.png` tendang; dibuat anggota tim) | `Scene/player.tscn` |
| Robot-Wayang (`Assets/Enemy/Wayang/Robot-Wayang.png`, `robot_wayang.tres`; dibuat anggota tim, PR #27) | monster Prolog Adegan 4 (`Bab0_Prolog/Adegan4_KoridorSektor07/adegan4_koridor.gd`) |
| Sprite Alya (`alya-right.png`, `alya-left.png`; lama) | `Scene/alya.tscn` |
| Sprite Alya final (`Umum/Alya/Gambar/alya_final_lari_diam.png`: lari 8 frame + diam 4 frame; `alya_final.png` satu pose lama) | `Umum/Alya/alya_pendamping.tscn` (semua bab & Prolog) |
| Animasi pukulan Aksa (`Umum/Aksa/Gambar/aksa_pukul.png`, 7 frame 64×64) | Fight Mode Bab 1 (`Umum_Bab1/fight_mode.gd`, animasi "serang") |
| Ikon Fragmen Arsip (`Umum/Arsip/Gambar/Fragmen/fragmen_1..9.png`, 9 ikon 32×32, dibuat anggota tim) | `Umum/Arsip/fragmen_arsip.gd` (`ikon`): 3 fragmen per bab, lihat `Umum/Arsip/SPEK_FRAGMEN_PER_BAB.md` |
| Gelembung teks (`bubblechat.png`, `yayaya.png`) | `Umum/Dialog/gelembung.gd` |
| Bingkai Jurnal Arsip dengan Aksa mengintip (`Umum/Arsip/Gambar/bingkai_jurnal.png`, 98×81, dibuat anggota tim) | panel Jurnal Arsip [J] (`Umum/Arsip/jurnal_hud.gd`), diperbesar 3× |
| Lembar NPC Prolog (`Bab0_Prolog/Umum_Prolog/Gambar/Tokoh/npc_tim.png`, sel 64×64, dibuat anggota tim): Dr. Sagara, Aron (diam & lari), penjaga bot; juga 3 NPC lain yang belum dipakai | tokoh Prolog Adegan 4 & 6 (`Umum_Prolog/siluet_tokoh.gd`, slot `frames_tim`); bot yang sama diwarnai ulang toska/karat = mutan bot terinfeksi Prolog (`Umum_Prolog/Gambar/Mutan/`) |

## 1a. Aset pihak luar berlisensi khusus (bukan CC0)
Teks/ketentuan lisensi tiap baris ada di folder `Kredit/Lisensi/`.
| Aset | Pembuat & sumber | Lisensi | Dipakai di |
|---|---|---|---|
| Legacy-Fantasy High Forest 2.0 — folder `Tileset/` (juga `Tileset/Final/`, `Assets/Tileset/`) | Anokolisa — https://anokolisa.itch.io/sidescroller-pixelart-sprites-asset-pack-forest-16x16 | bebas dipakai termasuk komersial, kredit opsional (`Kredit/Lisensi/Anokolisa_Legacy-Fantasy.txt`) | terowongan akar & kanal Bab 3 Adegan 1; hutan Rimba Niskala, pohon, semak & lumut gerbang Bab 1 Adegan 5; tanah berumput, jamur/lavender/koral bercahaya, batu berlumut, stalaktit, cabang akar, batang pohon Bab 2 (dipotong `alat_bantu/buat_gambar_bab2.py`) |
| CraftPix Clouds — folder `CraftPix/` | CraftPix.net — https://craftpix.net/file-licenses/ | CraftPix File License: boleh di proyek komersial, **tidak boleh disebarkan ulang sebagai aset lepas** (`Kredit/Lisensi/CraftPix_Free_License.txt`) | menu, kabut Bab 3, awan debu Bab 1, awan Prolog |
| Golems Pack versi gratis — `Assets/Enemy/Golem/White_Swoosh_VFX/` (PR #10) | MonoPixelArt — https://monopixelart.itch.io/golems-pack | ketentuan pembuat: boleh dipakai di proyek apa pun, **tidak boleh dijual/disebarkan ulang atau diubah** (`Kredit/Lisensi/MonoPixelArt_Golems-Pack.txt`) | mutan kristal (golem) Fight Mode Bab 1 Adegan 3–4 (`Script/Combat/golem.gd`), dipakai apa adanya |
| Floating Demon Animation Pixel Art — `Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/peludah_*.png`, `spora_*.png` | locotegames — https://locotegames.itch.io/free-floating-demon-animation-pixel-art | gratis ("name your own price"); pembuat menulis **boleh dipakai sesukanya** dan meminta dikabari bila dipakai; halaman bertanda "No generative AI was used" (`Kredit/Lisensi/locotegames_Floating-Demon.txt`) | Mutan Peludah Terbang Bab 2 Adegan 3 & 5 + bola spora: bingkai disusun jadi strip, tidak diubah (`alat_bantu/buat_mutan_reflect.py`) |
| Free Glowing Crystal — `Bab2_RimbaNiskala/Umum_Bab2/Gambar/Kristal/` | Frakassets — https://frakassets.itch.io/free-glowing-crystal | **CC BY 4.0** — wajib mencantumkan nama pembuat (`Kredit/Lisensi/CC-BY-4.0_Frakassets-Glowing-Crystal.txt`) | kristal memori Kolam Memori Bab 2 Adegan 4: `crystal_5_64x64_12f_20d.png`, diwarnai ulang biru-sian |
| Evil Tree Pixel Art Animated — `Bab2_RimbaNiskala/Adegan6_SangPenjagaRimba/Gambar/` | Jose Moyano — https://jose-moyano.itch.io/evil-tree-pixel-art | gratis ("name your own price"); **halaman tidak mencantumkan lisensi** — lihat bagian 6 (`Kredit/Lisensi/JoseMoyano_Evil-Tree.txt`) | tubuh Sang Penjaga Rimba Bab 2 Adegan 6 (diam, jalan, serang, raung, kena), dipotong ke sel 64×48 (`alat_bantu/buat_penjaga_bab2.py`), warna asli |
| Mossy Cavern — `Bab2_RimbaNiskala/Adegan7_IngatanYangTertinggal/Gambar/` | Maaot — https://maaot.itch.io/mossy-cavern | ketentuan pembuat: boleh dipakai di proyek gratis & komersial, **boleh diubah**, kredit tidak wajib; **tidak boleh dikemas ulang / disebarkan ulang / dijual ulang** walau sudah diubah (`Kredit/Lisensi/Maaot_Mossy-Cavern.txt`) | bunga raksasa Ruang Inti Bab 2 Adegan 7: sulur, daun melengkung, tunas bercahaya, rumput & cawan daun disusun, digeser ke hijau-toska dan diperkecil (`alat_bantu/buat_bunga_inti.py`) |
| Font Pixelify Sans (`Umum/Font/PixelifySans.ttf`, judul `pixelify_judul.tres` tebal 700) | The Pixelify Sans Project Authors — https://github.com/eifetx/Pixelify-Sans | **SIL OFL 1.1** (`Kredit/Lisensi/OFL-1.1_Pixelify-Sans.txt`) | judul AKSARA (`Scene/opening.tscn`, `Scene/menu.tscn`), teks Prolog Adegan 1–2 |
| Font Silkscreen (`Umum/Font/Silkscreen-Regular.ttf`) | The Silkscreen Project Authors (Jason Kottke) — https://github.com/googlefonts/silkscreen | **SIL OFL 1.1** (`Kredit/Lisensi/OFL-1.1_Silkscreen.txt`) | tombol & teks menu, layar Kredit, nama tokoh Prolog |

## 1b. Aset praktikum
Aset bawaan materi praktikum kuliah. Tetap disimpan; asal pastinya ditanyakan ke dosen/asisten praktikum sebelum rilis.
| Aset | Dipakai di |
|---|---|
| Karakter cadangan `Assets/Character/Player/` (Idle/Jump/Run) | node `AnimatedSprite2D` tersembunyi di `Scene/player.tscn` |
| Koin & kunci `Assets/Collection/Coin.png`, `Key.png` | `Scene/coin.tscn`, `Coin_UI` tersembunyi di player |
| `Bab2_RimbaNiskala/Balairung/Gambar/lorong_ananta.png` | Balairung Bab 2 (belum dipakai di alur) |

## 2. Gambar CC0 (OpenGameArt)
| Aset | Pembuat | Sumber | Dipakai di |
|---|---|---|---|
| Monsters Creatures Fantasy (Mushroom) | Luiz Melo | https://luizmelo.itch.io/monsters-creatures-fantasy (CC0) | Mutan Penerjang Bab 2 Adegan 5: bingkai dipotong 80×52 & disusun jadi strip, tidak diubah (`Bab2_RimbaNiskala/Umum_Bab2/Gambar/Mutan/penerjang_*.png`) |
| Stone Platformer Tileset | ArlanTR | https://opengameart.org/content/stone-platformer-tileset | ubin City Ruins (semua bab), pilar |
| Dark Ground, Ground, Wall, Buildings | Kutejnikov | https://opengameart.org/content/dark-ground , /ground-4 , /wall-3 , /buildings-4 | ubin & latar City Ruins, siluet kota Bab 1 |
| Underground sidescroller background | Emcee Flesher | https://opengameart.org/content/underground-sidescroller-background | latar gua Bab 3 |
| Skyline Background | FabinhoSC | https://opengameart.org/content/skyline-background | latar kota jauh Bab 3 |
| City Scrollable Background Pixel Art | Quantiset | https://opengameart.org/content/city-scrollable-background-pixel-art | jendela Menara Distribusi; peta kota di Ruang Inti Rimba Bab 2 Adegan 7 |
| Sci fi trooper | Septh | https://opengameart.org/content/sci-fi-trooper | mayat penjaga Bab 1 Adegan 3 (frame berdiri tanpa darah, diputar tergeletak) |
| Tech Base Modules | Reactorcore | https://opengameart.org/content/tech-base-modules | terminal, pintu, panel (Bab 2, 3); terminal berlumut, panel akar & simpul, gerbang Rimba (dari sisi hutan) Bab 2 Adegan 1–2; kabin lift, poros & kisi tiang tambat, panel dinding & balok koridor (Bab 1); bingkai gerbang, daun gerbang, panel & simpul Rimba (Bab 1 Adegan 5); emblem NARA; simpul kolam, panel pemeliharaan, panel dinding Ruang Memori, simpul arena & tubuh Sang Penjaga Bab 2 Adegan 3–7 |
| Smooth Physics Obstacle Props, Rough Industrial Combat Props | Reactorcore | https://opengameart.org/content/smooth-physics-obstacle-props , /rough-industrial-combat-props | peti, tong, batu, lengan robot (Bab 1, 3); panel kaca bilik, kandang (rana/jeruji), lemari listrik (kotak kabel) Bab 1 Adegan 3–4 |
| Lamps, Lights n Torches | Reactorcore | https://opengameart.org/content/lamps-lights-n-torches | lampu dinding/plafon Bab 3 |
| Nature Props Surface Forest | Reactorcore | https://opengameart.org/content/nature-props-surface-forest | tanaman, sulur, akar plafon (Bab 3); tekstur kulit akar raksasa (Bab 1, Bab 2); jerat akar, akar penyapu, lengan Penjaga Bab 2 Adegan 3–6 |
| Plasma Electric Effect Animations ("Loop Electrical Charging") | Reactorcore | https://opengameart.org/content/plasma-electric-effect-animations | percikan kabel memercik (Bab 1 Adegan 2) |
| Warped City 2 | ansimuz | https://opengameart.org/content/warped-city-2 | papan holo, Echo warga, hologram Balairung; kilasan kolam & ilmuwan di Ruang Memori Bab 2 Adegan 4, 7 |
| Warped Sci-Fi Lab | ansimuz | https://opengameart.org/content/warped-sci-fi-lab | kapsul energi |
| Warped Vehicles | ansimuz (bebas dipakai & diubah) | https://opengameart.org/content/warped-vehicles | kendaraan hover |
| MegaBot Areas Pack 1 | ansimuz | https://opengameart.org/content/megabot-areas-pack-1 | pipa besar, pelat logam; pilar logam purba Bab 2 Adegan 1; rangka Sang Penjaga Bab 2 Adegan 6 (disembunyikan, diganti Evil Tree) |
| Dancing Girl Sprites | ansimuz | https://opengameart.org/content/dancing-girl-sprites | Echo Ibu |
| Indoor Office Appliances | semtex99 | https://opengameart.org/content/indoor-office-appliances | meja, monitor, server, lampu neon plafon (Bab 1, 3) |
| Lamp Post | matepore | https://opengameart.org/content/lamp-post | tiang lampu bengkok |
| Boy Npc | Blind Harpy Gamedev | https://opengameart.org/content/boy-npc | Echo Anak; siluet anak di memori terakhir Bab 2 Adegan 7 |
| Framed Artwork | GotMop | https://opengameart.org/content/framed-artwork | bingkai foto |
| Oldschool FPS decoration sprites | knekko | https://opengameart.org/content/oldschool-fps-decoration-sprites | isi jendela dapur/makan |
| The Guard | knekko | https://opengameart.org/content/the-guard | siluet Mutan Kota (sementara) & badan mutan kristal Bab 1 (dicerahkan) |
| Hexagonal Gemstones | binarystep | https://opengameart.org/content/hexagonal-gemstones | kristal monumen, fragmen arsip; kristal mutan Bab 1 (warna digeser ke merah muda); lapisan keras Mutan Adaptif, kepompong, simpul tubuh Sang Penjaga Bab 2 Adegan 3–6 |
| Shrine or Gravestone | simranzenov | https://opengameart.org/content/shrine-or-gravestone | alas monumen, patung sementara |
| Blue Ball | Pixel Archer | https://opengameart.org/content/blue-ball | badan NARA |
| Simple Keyboard Input Prompts | Pixel 3D X | https://opengameart.org/content/simple-keyboard-input-prompts | ikon tombol E/R/Q |
| Sci-Fi Labs Tileset (Decor & Barrier) | Foozle (aimen23b) | https://foozlecc.itch.io/sci-fi-lab-tileset-decor-traps | kotak kaca & sel cadangan Prolog Adegan 5 Ruang Artefak |
| 16x16 Pipe Tileset | ARoachIFoundOnMyPillow | https://opengameart.org/content/16x16-pipe-tileset | konduit pipa dinding & jalur energi Prolog Adegan 5 Ruang Artefak |

**Prolog (Bab 0) memakai ulang aset di atas:** ubin City Ruins (Stone Platformer / Kutejnikov), panel dinding &
pintu (Tech Base Modules), kapsul (Warped Sci-Fi Lab), monitor & lampu neon (Indoor Office Appliances), brankar & kabel memercik
(Bab 1), **siluet sementara** Aron / Dr. Sagara / anggota ekspedisi dari warga Echo (Warped City 2, digelapkan), **mutan akar** dari
The Guard (knekko, siluet Mutan Kota Bab 3), awan & langit (CraftPix Clouds), simpul energi (Bab 1 Adegan 5), rak (lemari kaca Bab 3),
lift & tiang tambat (Bab 1 Adegan 1), kristal (fragmen arsip), Alya (sprite tim), Nara (Blue Ball), siluet kota & reruntuhan
(City Ruins backgrounds), serta **Sci-Fi Labs Tileset** (Foozle) + **16x16 Pipe Tileset** (ARoachIFoundOnMyPillow) di Adegan 5 Ruang Artefak. Adegan 1–2 kini layar teks (tanpa gambar tokoh). Musik `BGM/bab0_prolog_saranjana.ogg` dan `BGM/boss_architect.ogg`.

## 2a. Rincian City Ruins (Bab 3, folder `Bab3_KotaAnanta/CityRuins/`)
Semua gambar di `Tilesets/`, `Props/`, dan `Backgrounds/` disusun dari aset **gratis buatan manusia**.
Tidak ada piksel yang digambar AI. Gambar hanya dipotong, dibalik, diperbesar (integer), diubah warnanya,
lalu disusun ulang mengikuti atlas tile yang sudah ada. Penyusunan ini dikerjakan dengan bantuan script.

Lisensi CC0: https://creativecommons.org/publicdomain/zero/1.0/ (bebas dipakai, kredit tidak wajib, tetap dicantumkan).

| Dipakai untuk | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| Tanah, platform batu, pilar, slab | Stone Platformer Tileset | ArlanTR | CC0 | https://opengameart.org/content/stone-platformer-tileset |
| Tanah bawah tanah | Dark Ground | Kutejnikov | CC0 | https://opengameart.org/content/dark-ground |
| Lapisan rumput | Ground | Kutejnikov | CC0 | https://opengameart.org/content/ground-4 |
| Dinding gedung | Wall | Kutejnikov | CC0 | https://opengameart.org/content/wall-3 |
| Siluet menara (bg_2) | Buildings | Kutejnikov | CC0 | https://opengameart.org/content/buildings-4 |
| Dinding batu kubah gua (bg_0) | Underground sidescroller background | Emcee Flesher | CC0 | https://opengameart.org/content/underground-sidescroller-background |
| Siluet kota jauh (bg_1) | Skyline Background | FabinhoSC | CC0 | https://opengameart.org/content/skyline-background |
| Kabut tipis (bg_3) | Clouds 3 (sudah ada di folder `CraftPix/`) | CraftPix.net | CraftPix Free License (lihat `Kredit/Lisensi/CraftPix_Free_License.txt`) | https://craftpix.net |
| Peti, tong, girder, tangga, kayu | Smooth Physics Obstacle Props | Reactorcore | CC0 | https://opengameart.org/content/smooth-physics-obstacle-props |
| Kotak, lemari listrik, tangki, kaca pecah | Rough Industrial Combat Props | Reactorcore | CC0 | https://opengameart.org/content/rough-industrial-combat-props |
| Lampu jalan, lampu dinding | Lamps, Lights n Torches | Reactorcore | CC0 | https://opengameart.org/content/lamps-lights-n-torches |
| Pohon, semak, tanaman, batu | Nature Props Surface Forest | Reactorcore | CC0 | https://opengameart.org/content/nature-props-surface-forest |
| Papan neon / hologram | Warped City 2 | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |
| Meja, lemari, PC, poster, lengan robot | Indoor Office Appliances | semtex99 | CC0 | https://opengameart.org/content/indoor-office-appliances |
| Tiang lampu bengkok | Lamp Post | matepore | CC0 | https://opengameart.org/content/lamp-post |

Cahaya lampu (`Lights/cahaya_radial.tres`) memakai GradientTexture2D bawaan Godot, bukan gambar.

Background mengikuti GDD/Storyline Bab 3: Kota Ananta, kota purba di bawah Jakarta di bawah kubah batu,
palet gelap dengan aksen biru-hijau dan emas.

## 2b. Rincian dekor & objek interaktif Gedung Hunian (Bab 3, folder `Bab3_KotaAnanta/GedungHunian/`)
Semua sprite di folder ini dipotong dari aset gratis buatan manusia, lalu diperbesar 2x (nearest) dan
warnanya diredupkan atau di-tint agar cocok dengan palet bawah tanah. Tidak ada piksel yang digambar AI.
Pemotongan, penyusunan, dan pembuatan scene dikerjakan dengan bantuan script.

| Sprite | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| meja, lemari, buku, cangkir, monitor, PC, server, tempat sampah, papan arsip, lampu neon plafon | Indoor Office Appliances | semtex99 | CC0 | https://opengameart.org/content/indoor-office-appliances |
| terminal, pintu hunian, panel evakuasi/peringatan, kusen & daun pintu, bingkai relief | Tech Base Modules | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| lampu dinding, lampu plafon | Lamps, Lights n Torches | Reactorcore | CC0 | https://opengameart.org/content/lamps-lights-n-torches |
| pot tanaman, akar plafon, sulur gantung | Nature Props Surface Forest | Reactorcore | CC0 | https://opengameart.org/content/nature-props-surface-forest |
| kapsul energi | Warped Sci-Fi Lab | ansimuz | CC0 | https://opengameart.org/content/warped-sci-fi-lab |
| NARA (bola bermata) - kini di Umum/Nara/Gambar | Blue Ball + emblem dari Tech Base Modules | Pixel Archer + Reactorcore | CC0 | https://opengameart.org/content/blue-ball , https://opengameart.org/content/tech-base-modules |
| hologram Echo warga (di-tint cyan) | Warped City 2 | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |
| prompt tombol E / R | Simple Keyboard Input Prompts | Pixel 3D X | CC0 | https://opengameart.org/content/simple-keyboard-input-prompts |
| jendela | dari Tilesets/building_city.png (lihat bagian 2a) | - | CC0 | - |

Lisensi CC0: https://creativecommons.org/publicdomain/zero/1.0/

Sprite ALYA memakai `alya-right.png` buatan tim (tidak diubah).

Gelembung teks memakai `bubblechat.png` dan `yayaya.png` milik tim, serta suara `SFX/UI/dialog_blip_*.wav` (lihat bagian 4). `Umum/Nara/Gambar/ikon_nara.png` = versi kecil bola NARA.

## 3. Musik (folder `AKSARA_Musik/AKSARA_Musik/`)
Bab 1 memakai `BGM/bab1_permukaan_karantina.ogg` = "Lone Scavenger" oleh vitalezzz.

Semua trek di folder `BGM/` berlisensi **CC0 1.0 (Public Domain)**. Atribusi tidak wajib, tetapi dicantumkan di sini (dan sebaiknya di layar kredit game) sebagai bentuk terima kasih dan bukti asal-usul.

| File | Judul | Komposer | Sumber | Lisensi |
|---|---|---|---|---|
| `BGM/menu_utama.ogg` | Melancholic Void | Gena Sealov | https://opengameart.org/content/melancholic-void | CC0 1.0 |
| `BGM/bab0_prolog_saranjana.ogg` | Claimed by the Void (loop) | vitalezzz | https://opengameart.org/content/claimed-by-the-void | CC0 1.0 |
| `BGM/bab1_permukaan_karantina.ogg` | Lone Scavenger | vitalezzz | https://opengameart.org/content/lone-scavenger | CC0 1.0 |
| `BGM/bab2_rimba_niskala.ogg` | Mysterious Cave Theme Loop | beardalaxy | https://opengameart.org/content/mysterious-cave-theme-loop | CC0 1.0 |
| `BGM/bab3_kota_ananta.ogg` | Ancient Mysteries | sperrylion (Sperry Lion LLC) | https://opengameart.org/content/ancient-mysteries | CC0 1.0 |
| `BGM/bab3_kota_ananta_kuil.ogg` | Hidden Temple | Eldritch Grim | https://opengameart.org/content/hidden-temple | CC0 1.0 |
| `BGM/bab4_ruang_arsip.ogg` | Osmotic Memory | Tsorthan Grove | https://opengameart.org/content/osmotic-memory | CC0 1.0 |
| `BGM/bab5_jantung_aksara.ogg` | Moonlit Lullaby for the Lost (loop) | Tsorthan Grove | https://opengameart.org/content/moonlit-lullaby-for-the-lost | CC0 1.0 |
| `BGM/combat.ogg` | Battle for Mars (2025 loop) | sperrylion (Sperry Lion LLC) | https://opengameart.org/content/battle-for-mars | CC0 1.0 |
| `BGM/boss_guardian.ogg` | Epic Trial | Eldritch Grim | https://opengameart.org/content/epic-trial | CC0 1.0 |
| `BGM/boss_architect.ogg` | The Final Mega Boss | Umplix | https://opengameart.org/content/the-final-mega-boss | CC0 1.0 |
| `BGM/boss_alt_mini.ogg` | The Boss Approaches | Umplix | https://opengameart.org/content/the-boss-approaches | CC0 1.0 |
| `BGM/ending_epilog.ogg` | Space Echo | Centurion_of_war | https://opengameart.org/content/space-echo | CC0 1.0 |

Salinan file diambil dari mirror GitHub `zuujis-cc0/opengameart-music-*` (hanya berisi entri CC0 OpenGameArt). Perubahan yang saya lakukan hanya konversi format ke OGG Vorbis dan penguatan volume tetap (tanpa memotong, mengaransemen ulang, atau mengolah dengan AI).

Teks kredit siap tempel untuk layar kredit:

```
"Melancholic Void" – Gena Sealov (OpenGameArt.org, CC0)
"Claimed by the Void (loop)" – vitalezzz (OpenGameArt.org, CC0)
"Lone Scavenger" – vitalezzz (OpenGameArt.org, CC0)
"Mysterious Cave Theme Loop" – beardalaxy (OpenGameArt.org, CC0)
"Ancient Mysteries" – sperrylion (Sperry Lion LLC) (OpenGameArt.org, CC0)
"Hidden Temple" – Eldritch Grim (OpenGameArt.org, CC0)
"Osmotic Memory" – Tsorthan Grove (OpenGameArt.org, CC0)
"Moonlit Lullaby for the Lost (loop)" – Tsorthan Grove (OpenGameArt.org, CC0)
"Battle for Mars (2025 loop)" – sperrylion (Sperry Lion LLC) (OpenGameArt.org, CC0)
"Epic Trial" – Eldritch Grim (OpenGameArt.org, CC0)
"The Final Mega Boss" – Umplix (OpenGameArt.org, CC0)
"The Boss Approaches" – Umplix (OpenGameArt.org, CC0)
"Space Echo" – Centurion_of_war (OpenGameArt.org, CC0)
```

"Biolumina" – Tsorthan Grove (OpenGameArt.org, CC0) – https://opengameart.org/content/biolumina – dipakai sebagai musik menu (node BGM di opening.tscn).

## 4. Efek suara (folder `SFX/`; path di tabel relatif terhadap `SFX/`)
Semua suara di `SFX/` adalah **rekaman atau desain suara buatan manusia**. Tidak ada satu pun yang dibuat oleh AI.

### 4.1. Gamelan Jawa asli: CDM Gamelan Sample Library

Rekaman gamelan Jawa milik Casa da Música, Porto, Portugal. © 2014 Digitopia – Casa da Música. Lisensi **Artistic License 2.0** (teks lengkap di `Kredit/Lisensi/Artistic-License-2.0_Gamelan-CDM.txt`). Sumber: github.com/Digitopia/CDM-GAMELAN-SAMPLE-LIBRARY. File **disalin apa adanya, tanpa diubah**; hanya nama filenya yang diganti.

| File di game | Instrumen | File asli |
|---|---|---|
| `Resonansi/resonance_note_1.wav` | bonang barung (pelog) | BBPL1.wav |
| `Resonansi/resonance_note_2.wav` | bonang barung (pelog) | BBPL2.wav |
| `Resonansi/resonance_note_3.wav` | bonang barung (pelog) | BBPL3.wav |
| `Resonansi/resonance_note_4.wav` | bonang barung (pelog) | BBPL4.wav |
| `Resonansi/resonance_note_5.wav` | bonang barung (pelog) | BBPL5.wav |
| `Resonansi/resonance_note_6.wav` | bonang barung (pelog) | BBPL6.wav |
| `Resonansi/resonance_note_7.wav` | bonang barung (pelog) | BBPL7.wav |
| `Resonansi/gong_ageng.wav` | gong ageng | GAf.wav |
| `Resonansi/resonance_puzzle_solved.wav` | kempul (pelog) | GKPL6f.wav |
| `Resonansi/archive_fragment.wav` | kenong (pelog) | KPL6.wav |
| `Resonansi/resonance_wrong.wav` | kethuk (pelog) | KtPL6.wav |
| `Resonansi/resonance_activate.wav` | saron peking (pelog) | SPPL5.wav |

### 4.2. Rekaman lapangan dari OpenGameArt: CC0 1.0

| File di game | Sumber | File asli |
|---|---|---|
| `Player/footstep_metal_01.wav` | "Metal footsteps on concrete" oleh Thimras | metal_steps_24.wav |
| `Player/footstep_metal_02.wav` | "Metal footsteps on concrete" oleh Thimras | metal_steps_06.wav |
| `Player/footstep_metal_03.wav` | "Metal footsteps on concrete" oleh Thimras | metal_steps_17.wav |
| `Player/footstep_metal_04.wav` | "Metal footsteps on concrete" oleh Thimras | metal_steps_18.wav |
| `Player/footstep_metal_05.wav` | "Metal footsteps on concrete" oleh Thimras | metal_steps_03.wav |
| `Ambience/amb_wind_ruins_loop.wav` | "Park ambiences" oleh Thimras (rekaman lapangan, Adelaide) | park_ambience_wind.wav, detik 100–160 |
| `Ambience/amb_overgrown_loop.wav` | "Park ambiences" oleh Thimras (rekaman lapangan, Adelaide) | park_ambience_birds.wav, detik 180–240 |
| `Ambience/amb_underground_hum_loop.wav` | "Fridge Loop 1" oleh Kresiek The Furry | amb_fridge_loop_1.wav (di-resample ke 44,1 kHz) |

Ambience diambil potongan 60 detiknya, lalu ujung dan pangkalnya disambung (crossfade) supaya bisa diputar berulang tanpa jeda. Langkah kaki besi dikonversi ke 44,1 kHz 16-bit mono dan dinormalisasi.

### 4.3. Kenney (kenney.nl): CC0 1.0

Paket Impact Sounds, Sci-Fi Sounds, Digital Audio, RPG Audio, Interface Sounds, dan UI Audio karya Kenney Vleugels. Diambil dari mirror GitHub berlisensi CC0, lalu dikonversi ke WAV 44,1 kHz 16-bit mono, dipotong bagian sunyinya, dan dinormalisasi.

| File di game | Paket | File asli |
|---|---|---|
| `Player/footstep_concrete_01.wav` | Impact Sounds | footstep_concrete_000.ogg |
| `Player/footstep_concrete_02.wav` | Impact Sounds | footstep_concrete_001.ogg |
| `Player/footstep_concrete_03.wav` | Impact Sounds | footstep_concrete_002.ogg |
| `Player/footstep_concrete_04.wav` | Impact Sounds | footstep_concrete_003.ogg |
| `Player/footstep_concrete_05.wav` | Impact Sounds | footstep_concrete_004.ogg |
| `Player/footstep_grass_01.wav` | Impact Sounds | footstep_grass_000.ogg |
| `Player/footstep_grass_02.wav` | Impact Sounds | footstep_grass_001.ogg |
| `Player/footstep_grass_03.wav` | Impact Sounds | footstep_grass_002.ogg |
| `Player/footstep_grass_04.wav` | Impact Sounds | footstep_grass_003.ogg |
| `Player/footstep_grass_05.wav` | Impact Sounds | footstep_grass_004.ogg |
| `Player/footstep_wood_01.wav` | Impact Sounds | footstep_wood_000.ogg |
| `Player/footstep_wood_02.wav` | Impact Sounds | footstep_wood_001.ogg |
| `Player/footstep_wood_03.wav` | Impact Sounds | footstep_wood_002.ogg |
| `Player/jump_01.wav` | Kenney RPG Audio (CC0) | cloth_1.ogg (dipotong + fade) |
| `Player/jump_02.wav` | Kenney RPG Audio (CC0) | cloth_2.ogg (dipotong + fade) |
| `Player/double_jump.wav` | Gamelão da Casa da Música (Digitopia, Artistic License 2.0) + Kenney RPG Audio (CC0) | GENDER/GBPL6.wav + cloth_1.ogg (dicampur) |
| `Player/land_01.wav` | Impact Sounds | impact_soft_medium_000.ogg |
| `Player/land_02.wav` | Impact Sounds | impact_soft_medium_001.ogg |
| `Player/land_03.wav` | Impact Sounds | impact_soft_medium_002.ogg |
| `Player/land_heavy_01.wav` | Impact Sounds | impact_soft_heavy_000.ogg |
| `Player/land_heavy_02.wav` | Impact Sounds | impact_soft_heavy_002.ogg |
| `Player/dash_01.wav` | Sci-Fi Sounds | thruster_fire_001.ogg |
| `Player/dash_02.wav` | Sci-Fi Sounds | thruster_fire_003.ogg |
| `Player/cloth_move_01.wav` | RPG Audio | cloth_1.ogg |
| `Player/cloth_move_02.wav` | RPG Audio | cloth_3.ogg |
| `Player/hurt_01.wav` | Impact Sounds | impact_punch_heavy_001.ogg |
| `Player/hurt_02.wav` | Impact Sounds | impact_punch_heavy_003.ogg |
| `Player/death.wav` | Digital Audio | phaser_down_2.ogg |
| `Combat/energy_swing_01.wav` | Sci-Fi Sounds | laser_small_000.ogg |
| `Combat/energy_swing_02.wav` | Sci-Fi Sounds | laser_small_002.ogg |
| `Combat/energy_swing_03.wav` | Sci-Fi Sounds | laser_small_004.ogg |
| `Combat/energy_hit_01.wav` | Impact Sounds | impact_punch_medium_000.ogg |
| `Combat/energy_hit_02.wav` | Impact Sounds | impact_punch_medium_002.ogg |
| `Combat/energy_hit_metal_01.wav` | Sci-Fi Sounds | impact_metal_001.ogg |
| `Combat/energy_hit_metal_02.wav` | Sci-Fi Sounds | impact_metal_003.ogg |
| `Combat/enemy_shot_01.wav` | Sci-Fi Sounds | laser_retro_001.ogg |
| `Combat/enemy_shot_02.wav` | Sci-Fi Sounds | laser_retro_003.ogg |
| `Combat/enemy_explode_01.wav` | Sci-Fi Sounds | explosion_crunch_000.ogg |
| `Combat/enemy_explode_02.wav` | Sci-Fi Sounds | explosion_crunch_002.ogg |
| `Combat/shield.wav` | Sci-Fi Sounds | force_field_001.ogg |
| `Interaction/interact_01.wav` | RPG Audio | metal_click.ogg |
| `Interaction/interact_02.wav` | RPG Audio | metal_latch.ogg |
| `Interaction/scanner_sweep.wav` | Digital Audio | phaser_up_3.ogg |
| `Interaction/scanner_ping.wav` | Digital Audio | pep_sound_2.ogg |
| `Interaction/resonance_charge_01.wav` | Sci-Fi Sounds | force_field_000.ogg |
| `Interaction/resonance_charge_02.wav` | Sci-Fi Sounds | force_field_003.ogg |
| `Interaction/resonance_success.wav` | Digital Audio | power_up_7.ogg |
| `Interaction/resonance_fail.wav` | Digital Audio | low_down.ogg |
| `Interaction/door_open_01.wav` | Sci-Fi Sounds | door_open_000.ogg |
| `Interaction/door_open_02.wav` | Sci-Fi Sounds | door_open_002.ogg |
| `Interaction/door_close_01.wav` | Sci-Fi Sounds | door_close_000.ogg |
| `Interaction/door_close_02.wav` | Sci-Fi Sounds | door_close_001.ogg |
| `Interaction/archive_pickup.wav` | Digital Audio | power_up_2.ogg |
| `Interaction/coin_01.wav` | Digital Audio | pep_sound_1.ogg |
| `Interaction/coin_02.wav` | Digital Audio | pep_sound_3.ogg |
| `Interaction/terminal_beep_01.wav` | Digital Audio | two_tone_1.ogg |
| `Interaction/terminal_beep_02.wav` | Digital Audio | three_tone_1.ogg |
| `Interaction/nara_comm_open.wav` | Digital Audio | phaser_up_7.ogg |
| `Interaction/nara_comm_close.wav` | Digital Audio | high_down.ogg |
| `Interaction/book_page_01.wav` | RPG Audio | book_flip_1.ogg |
| `Interaction/book_page_02.wav` | RPG Audio | book_flip_2.ogg |
| `UI/hover_01.wav` | Kenney Interface Sounds (CC0) | tick_001.wav |
| `UI/hover_02.wav` | Kenney Interface Sounds (CC0) | tick_002.wav |
| `UI/select_01.wav` | Interface Sounds | select_001.wav |
| `UI/select_02.wav` | Interface Sounds | select_003.wav |
| `UI/confirm_01.wav` | Interface Sounds | select_004.wav |
| `UI/confirm_02.wav` | Interface Sounds | confirmation_002.wav |
| `UI/back_01.wav` | Interface Sounds | back_001.wav |
| `UI/back_02.wav` | Interface Sounds | back_002.wav |
| `UI/scroll_01.wav` | Interface Sounds | scroll_001.wav |
| `UI/scroll_02.wav` | Interface Sounds | scroll_003.wav |
| `UI/error_01.wav` | Interface Sounds | error_004.wav |
| `UI/error_02.wav` | Interface Sounds | error_006.wav |
| `UI/pause_open.wav` | Interface Sounds | maximize_003.wav |
| `UI/pause_close.wav` | Interface Sounds | minimize_003.wav |
| `UI/toggle.wav` | Interface Sounds | toggle_002.wav |
| `UI/dialog_blip_01.wav` | Interface Sounds | tick_001.wav |
| `UI/dialog_blip_02.wav` | Interface Sounds | tick_002.wav |
| `UI/countdown_tick.wav` | Interface Sounds | tick_004.wav |
| `UI/countdown_go.wav` | Interface Sounds | bong_001.wav |
| `UI/glitch_01.wav` | Interface Sounds | glitch_001.wav |
| `UI/glitch_02.wav` | Interface Sounds | glitch_003.wav |
| `Environment/metal_debris_01.wav` | Impact Sounds | impact_plate_heavy_004.ogg |
| `Environment/metal_debris_02.wav` | Impact Sounds | impact_plate_heavy_001.ogg |
| `Environment/metal_clang_01.wav` | Impact Sounds | impact_plate_medium_001.ogg |
| `Environment/metal_clang_02.wav` | Impact Sounds | impact_plate_heavy_002.ogg |
| `Environment/wood_creak_01.wav` | RPG Audio | creak_1.ogg |
| `Environment/wood_creak_02.wav` | RPG Audio | creak_3.ogg |
| `Environment/electric_zap_01.wav` | Digital Audio | zap_1.ogg |
| `Environment/electric_zap_02.wav` | Digital Audio | zap_2.ogg |
| `Environment/neon_flicker_01.wav` | Sci-Fi Sounds | computer_noise_000.ogg |
| `Environment/neon_flicker_02.wav` | Sci-Fi Sounds | computer_noise_002.ogg |
| `Environment/blast_door.wav` | Sci-Fi Sounds | low_frequency_explosion_001.ogg |
| `Environment/glass_break_01.wav` | Impact Sounds | impact_glass_heavy_000.ogg |
| `Environment/glass_break_02.wav` | Impact Sounds | impact_glass_heavy_002.ogg |
| `Environment/glass_crunch_01.wav` | Impact Sounds | impact_glass_medium_002.ogg |
| `Environment/glass_crunch_02.wav` | Impact Sounds | impact_glass_heavy_001.ogg |
| `Environment/rubble_fall_01.wav` | Impact Sounds | impact_soft_heavy_001.ogg |
| `Environment/rubble_fall_02.wav` | Impact Sounds | impact_wood_heavy_000.ogg |

## 5. Bentuk sederhana yang digambar script (bukan gambar, bukan AI) — slot tim
| Bentuk | File | Keterangan |
|---|---|---|
| Brankar medis | `Bab1_.../Adegan2_ReruntuhanKarantina/Gambar/brankar*.png` | digambar `alat_bantu/buat_gambar_bab1.py` (persegi/garis/lingkaran) karena tidak ada aset CC0 brankar. **Slot tim.** |
| Akar raksasa | `bab1_fasilitas.tscn` node `Akar/*` | Line2D melengkung dengan tekstur kulit dari Nature Props (Reactorcore) |
| Aksara emas menjalar | `Bab1_.../Adegan2_ReruntuhanKarantina/aksara_emas.gd` | garis patah & titik emas, **bukan huruf aksara**. Slot tim `tekstur_tim`. |
| Gagang & bilah Sword Saber | `Bab1_.../Umum_Bab1/sword_saber.gd` | garis cahaya & gagang digambar script. **Slot tim** `tekstur_gagang`. |
| Benih cahaya Ruang Inti (pengganti fragmen kristal, Bab 2 Adegan 7) | `Adegan7_IngatanYangTertinggal/Gambar/benih_cahaya.png` | lingkaran bertingkat digambar `alat_bantu/buat_bunga_inti.py` (bukan aset luar, bukan AI) |
| Gelombang Resonansi (pengganti Sword Saber di Bab 2) | `Bab2_RimbaNiskala/Umum_Bab2/gelombang_resonansi.gd` | busur cahaya & cahaya gelang digambar `_draw()`; pose dorong telapak = `Umum/Aksa/Gambar/aksa_pukul.png` milik tim |
| Kabel penahan, kaca bilik, rantai jeruji, dasar sel lubang | `Bab1_.../Umum_Bab1/kabel_penahan.gd`, `bab1_fasilitas.tscn` | garis / ColorRect |
| Akar gerbang bercahaya, pijakan akar, aliran energi, bar Resonansi, partikel kunang | `bab1_fasilitas.tscn` node `Rimba/*`, `Hutan/Kunang`; `Bab1_.../Adegan5_PintuRimba/adegan5_pintu_rimba.gd` | Line2D (tekstur kulit akar + lapisan pendar), ColorRect, GPUParticles2D bertekstur `cahaya_radial`. Ekspresi Alya/Aksa diganti getar & sprite dipendekkan — **slot tim** animasi |
| Langit debu | `bab1_fasilitas.tscn` node `Latar/Langit` | GradientTexture2D bawaan Godot |
| Akar Rimba Niskala (melilit pilar, menutup terowongan, tangga, lintasan, jembatan), aliran energi, spora & tetesan air | `Bab2_RimbaNiskala/bab2_hulu.tscn`, `Umum_Bab2/akar_tumbuh.gd` | Line2D bertekstur kulit akar + lapisan pendar; partikel bertekstur `cahaya_radial`. **Slot tim** sprite akar khusus |
| Bab 2 Adegan 3–7: pola aksara simpul & relief (`Adegan4_KolamMemori/simbol_aksara.gd`, garis, **bukan huruf aksara**, slot `tekstur_tim`), pola gelombang pindai, debu energi mutan, peta jaringan & 7 lingkaran cahaya Ruang Memori, gangguan cahaya wajah, semburan uap katup, bar indikator habitat, gelombang & duri Penjaga, busur pengisian simpul, bar "ENERGI PENJAGA", layar putih | `Bab2_RimbaNiskala/Adegan3..7_*/*.gd`, `bab2_kolam.tscn`, `bab2_sanctum.tscn` | Line2D / ColorRect / `_draw()` / partikel. Rincian di `SPEK_ADEGAN3..7.md`. **Slot tim** |
| Bunyi tetesan air | `Bab2_RimbaNiskala/Umum_Bab2/bunyi_tetesan.gd` | **bunyi** dibuat script (gelombang sinus pendek yang meluruh), bukan rekaman & bukan AI. **Slot SFX tim** |
| Cahaya | `Umum/Cahaya/cahaya_radial.tres` | GradientTexture2D bawaan Godot |
| Lainnya (Bab 3) | lihat SPEK tiap adegan | kerucut pandang mutan, bukaan pintu, panel peta arsip, pita aksara pilar |
| Prolog: aksara emas di lengan (Resonansi), akar & serat cahaya mutan, kerucut pandang, goresan hitungan hari, kaca observasi, kamera pengawas, interkom, panel pintu, tembakan energi Aron, ceruk dinding, pintu pembatas, bar arus, pagar & penyangga dek, tuas lift, langit fajar (GradientTexture2D), judul AKSARA; overlay retak `kotak_kaca_retak.png` | `Bab0_Prolog/Umum_Prolog/*.gd`, `Bab0_Prolog/Adegan3_*`, `Adegan4_*`, `Adegan5_RuangArtefak/Gambar/`, `prolog_saranjana.tscn` | Line2D / ColorRect / Polygon2D / PointLight2D / PNG olahan. **Slot tim** (sprite tokoh: `frames_tim`) |

## 6. Perlu dikonfirmasi tim
- **Repo GitHub harus dijadikan privat** (keputusan tim 6 Des 2026): file asli CraftPix Clouds, Golems Pack (MonoPixelArt) tidak boleh disebarkan ulang sebagai aset lepas. Memakainya di game rilis (itch.io) boleh. Anggota tim & dosen diundang sebagai collaborator.
- Aset praktikum (bagian 1b): asal pastinya ditanyakan ke dosen/asisten.
- **Evil Tree (Jose Moyano)**: halaman itch.io tidak mencantumkan lisensi. Sebelum rilis, kirim pesan ke pembuat (komentar di halaman aset) untuk meminta izin dipakai & dipotong di AKSARA; simpan jawabannya di `Kredit/Lisensi/JoseMoyano_Evil-Tree.txt`. Bila tidak diizinkan, `sang_penjaga.gd` kembali ke susunan potongan lama cukup dengan mengosongkan `frames_tim` di `bab2_sanctum.tscn`.
- Selesai 6 Des 2026: font demo diganti Pixelify Sans + Silkscreen (OFL); Prolog Adegan 1–2 jadi layar teks. Golem tetap Golems Pack (MonoPixelArt), dipakai apa adanya (tidak boleh diubah) — sama di Adegan 3 dan 4.
- **Floating Demon (locotegames)**: halaman hanya menulis "use them however you like" dan meminta dikabari bila dipakai di game. Sebelum rilis, tinggalkan komentar di halaman aset bahwa AKSARA memakainya.
- Selesai 7 Des 2026: serigala kristal Winter Canines (Admurin) & jerat akar tidak dipakai lagi; file serigala dan teks lisensinya dihapus.
- `Bab3_KotaAnanta/CityRuins/Lights/light_cyan.png` (diduga buatan AI) **sudah dihapus** (1 Des 2026); alat lama `build_city_ruins.gd` kini memakai `cahaya_radial.tres`.

## 7. Teks lisensi (folder `Kredit/Lisensi/`)
Ikut tersebar bersama game lewat filter ekspor (`Kredit/RILIS_ITCH.md`).

| File | Berlaku untuk |
|---|---|
| `Kredit/Lisensi/CC0-1.0.txt` | semua aset CC0: gambar OpenGameArt, musik (`AKSARA_Musik/`), SFX OpenGameArt & Kenney |
| `Kredit/Lisensi/Artistic-License-2.0_Gamelan-CDM.txt` | rekaman gamelan CDM di `SFX/` (wajib ikut bila game disebarkan) |
| `Kredit/Lisensi/Anokolisa_Legacy-Fantasy.txt` | ubin & dekor Legacy-Fantasy (Anokolisa) |
| `Kredit/Lisensi/CraftPix_Free_License.txt` | CraftPix Clouds |
| `Kredit/Lisensi/MonoPixelArt_Golems-Pack.txt` | golem Fight Mode Bab 1 |
| `Kredit/Lisensi/locotegames_Floating-Demon.txt` | Mutan Peludah Terbang & bola spora Bab 2 |
| `Kredit/Lisensi/CC-BY-4.0_Frakassets-Glowing-Crystal.txt` | kristal Kolam Memori Bab 2 |
| `Kredit/Lisensi/Maaot_Mossy-Cavern.txt` | bunga raksasa Ruang Inti Bab 2 Adegan 7 |
| `Kredit/Lisensi/JoseMoyano_Evil-Tree.txt` | Sang Penjaga Rimba Bab 2 (lisensi belum ada, lihat bagian 6) |
| `Kredit/Lisensi/OFL-1.1_Pixelify-Sans.txt` | font Pixelify Sans |
| `Kredit/Lisensi/OFL-1.1_Silkscreen.txt` | font Silkscreen |

Teks OFL wajib ikut bersama file font di game yang disebarkan (sudah termasuk folder ini).
