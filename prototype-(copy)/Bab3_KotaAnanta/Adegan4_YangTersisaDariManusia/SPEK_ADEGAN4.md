# Bab 3 · Adegan 4: Yang Tersisa dari Manusia (Kanal & Distrik Industri)

Naskah: storyline Bab 3, Adegan 4.
Scene: `adegan4_kanal.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `Adegan4YangTersisaDariManusia`.
Letak: Area5_UndergroundEntrance, x 8320–9536. **Ubin kolom 266–297 disusun ulang** (lihat "Tata letak").

## PERUBAHAN DARI NASKAH: tanpa pertarungan (revisi dosen)
Bagian naskah yang diganti:
- *"Mutan Kota muncul... Pertarungan dimulai."*
- *"Pemain bertarung. Setelah musuh dikalahkan..."*

Gantinya adalah bagian **menyelinap di kanal dua tingkat** (skema A, dipilih tim):
- Aksa lewat **titian atas** (girder, y 1056). 3 Mutan Kota berpatroli di **lantai bawah** tepi kanal (y 1248).
- **Lampu sorot** di plafon menerangi sebagian titian. Kalau Aksa berdiri di bagian yang terang saat lampu menyala, mutan di bawah (±300 px) melihatnya.
- **Kotak sekring (E)** sebelum tiap lampu memadamkan lampu itu 5 detik. Lampu berkedip 1 detik sebelum menyala lagi.
- Titian **terputus oleh reruntuhan** (2 tempat). Aksa harus turun ke lantai bawah, bersembunyi di balik **peti besar** saat mutan menghadap ke arahnya, lalu naik lagi lewat **tangga girder** (lompat ganda).
- Di lantai bawah, mutan hanya melihat ke arah hadapnya (±100 px; mutan 3 ±60 px). Jangkauan pandang terlihat sebagai kerucut merah tipis. Bersentuhan = ketahuan.
- Kalau terlihat: layar berkedip merah lalu hitam, Aksa kembali ke **titik simpan** terakhir (awal titian 1 / puncak tangga 2 / puncak tangga 3), lampu menyala lagi, mutan kembali ke posisi awal.
- Di ujung titian ada **zona aman** (x 9435). Nara menyarankan **panel alarm kanal** (E, x 9455): sirene di dinding kiri bawah (x 8560) berbunyi, kamera memperlihatkan para mutan menoleh, berjalan ke arah suara, lalu hilang ke kabut dan air gelap. Bagian ini menggantikan *"setelah musuh dikalahkan"*.
- Setelah itu Aksa turun ke lantai bawah ujung kanal: lencana, terminal evakuasi, peta, dan pintu blast ada di sana.

## Tata letak (kolom ubin 32 px)
| Bagian | x | Isi |
|---|---|---|
| Titian 1 | 8512–8767 | kotak sekring 1 (x 8545), lampu sorot 1 (zona 8600–8767) |
| Celah 1 | 8768–8863 | reruntuhan menggantung (x 8800–8863, y 768–1023); peti 1 di bawah (x 8815) |
| Titian 2 | 8864–9119 | tangga girder di bawah titian (x 8896–8959, y 1184 & 1120); kotak sekring 2 (x 8945), lampu sorot 2 (zona 8970–9119) |
| Celah 2 | 9120–9215 | reruntuhan (x 9152–9215); peti 2 di bawah (x 9165) |
| Titian 3 | 9216–9471 | tangga girder (x 9216–9279); kotak sekring 3 (x 9300), lampu sorot 3 (zona 9320–9420); zona aman x 9435; panel alarm x 9455 |
| Turun | 9472–9535 | lubang turun ke lantai bawah |
| Lantai bawah | 8512–9535 | mutan 1 (8590–8770), kendaraan (8985), mutan 2 (8960–9090), mutan 3 (9350–9420); sisa perangkat + lencana (9330), terminal (9395), pintu blast (9488) |

Ubin diubah dengan alat `alat_bantu/buat_kanal_baru.gd` (lantai: terrain set 0 / terrain 6; titian: girder satu arah atlas (11–13, 24)).

Dialog AKSA dan NARA saat mutan muncul tetap **persis naskah**, termasuk kalimat *"Jangan menganggap pola serangan mereka sama."*

## Alur
| Posisi | Objek | Pemicu | Isi |
|---|---|---|---|
| x 8420 | PemicuAwal | Aksa lewat | tujuan Adegan 3 selesai. Kamera memperlihatkan kanal, pintu kendaraan terbuka, sosok bergerak di kabut. ALYA / NARA. Mutan muncul jelas (pelat logam, kabel di punggung). AKSA / NARA |
| titian 1–3 | lampu sorot, kotak sekring, peti, tangga girder, Mutan1–3 | otomatis | menyelinap. Tujuan sementara: "Lewati para mutan tanpa terlihat" |
| x 9435 | PemicuAman | Aksa sampai | NARA menyarankan panel alarm. Tujuan: "Nyalakan panel alarm kanal untuk memancing mereka menjauh" |
| x 9455 | PanelAlarm | **E** | sirene (x 8560) berbunyi, mutan terpancing lalu hilang di kabut. Alya menemukan lencana pekerja di dekat sisa perangkat (x 9330): ALYA / AKSA / NARA / ALYA. Lencana diletakkan kembali. Tujuan: "Turun dan periksa terminal evakuasi" |
| x 9395 (bawah) | Terminal evakuasi | **E** | ECHO PETUGAS / ECHO WARGA / ECHO PETUGAS, rekaman terputus. Lalu ALYA / AKSA / ALYA / AKSA / NARA / ALYA / NARA / AKSA |
| – | – | otomatis | dengung berat (kamera bergetar), peta holografis (x 9345, y 1115). Tujuan: **Buka akses Menara Distribusi** |
| x 9488 (bawah) | PintuMenara (pintu blast) | **E**, aktif setelah peta | kusen menyala hijau. Daun pintu naik ke dalam kusen, layar memudar, pindah ke `Adegan5_SimpulYangTerputus/menara_distribusi.tscn` |

## Bukan dari naskah, mohon direvisi penulis
- Seluruh bagian menyelinap (pengganti pertarungan).
- Tujuan sementara "Lewati para mutan tanpa terlihat".
- Kalimat Nara (pengganti pertarungan):
  - "Lewat titian atas. Lampu sorot akan memperlihatkanmu dari bawah, jadi padamkan dulu lewat kotak sekring."
  - "Kalau titiannya runtuh, turun dan bersembunyi di balik peti. Bergeraklah saat mereka membelakangimu."
  - "Mereka melihatmu. Padamkan lampunya dulu, atau tunggu di balik peti sampai mereka berbalik." (hanya muncul saat pertama kali ketahuan)
- Petunjuk Nara di kotak sekring: "Lampu sorot itu membuatmu terlihat dari bawah. Matikan dulu lewat kotak sekring ini. Tekan E."
- Tujuan "Turun dan periksa terminal evakuasi".
- Lampu sorot, kotak sekring, reruntuhan, peti, dan tangga girder (desain level pengganti pertarungan).
- Petunjuk Nara di terminal: "Terminal di sisi kanal itu masih menyimpan catatan. Tekan E."
- Petunjuk Nara di pintu menara: "Pintu ini mengarah ke Menara Distribusi. Tekan E."
- Para mutan terpancing sirene lalu menghilang ke kabut (pengganti *setelah musuh dikalahkan*).
- Panel alarm kanal + sirene, tujuan "Nyalakan panel alarm kanal untuk memancing mereka menjauh", dan kalimat Nara: "Mereka masih menjaga jalur ini. Panel alarm kanal di dekatmu masih berfungsi. Bunyikan, dan suaranya akan menarik mereka menjauh."
- Petunjuk Nara di panel: "Panel alarm itu masih menyala. Tekan E untuk memancing mereka menjauh."
- Bekas tulisan evakuasi kini berupa 3 panel tanda evakuasi yang diredupkan (tanpa teks; dulu Label berisi teks karangan).

## Catatan level
- Level berakhir di x 9536. `ChapterEnd` (x ≈ 9376, lantai bawah) hanya mencetak "chapter finished" dan tidak berpindah scene, jadi aman.
- Adegan 5 (Menara Distribusi) dibuat sebagai **scene terpisah**. Masuknya lewat PintuMenara (x 9488, lantai bawah).

## Tugas tim (slot gambar)
| Yang diganti | Caranya |
|---|---|
| Sprite Mutan Kota (3 varian) | buat SpriteFrames berisi animasi `jalan` dan `diam` (kaki di bawah, tinggi ±50 px, menghadap kanan). Isi properti **frames_tim** di node `Mutan1/2/3`. Pelat logam (varian 0) dan kabel (varian 1) tetap ditambahkan script, atau matikan kalau sudah ada di sprite |
| Lencana pekerja | ganti `Gambar/lencana.png` (±12×14 px) |

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| mutan_diam, mutan_jalan_1-4 (siluet sementara) | The Guard | knekko | CC0 | https://opengameart.org/content/the-guard |
| pelat_logam (pipa_besar & pipa_datar tidak dipakai lagi) | MegaBot Areas Pack 1 (Under Pipes Area) | ansimuz | CC0 | https://opengameart.org/content/megabot-areas-pack-1 |
| peti besar, puing, kotak sekring | `CityRuins/Props/props_urban.png` (Rough Industrial Combat Props, Smooth Physics Obstacle Props) | Reactorcore | CC0 | lihat `CityRuins/CREDITS_ASET.md` |
| lampu sorot | `GedungHunian/lampu_plafon_nyala.png` (Lamps, Lights n Torches) | Reactorcore | CC0 | https://opengameart.org/content/lamps-lights-n-torches |
| titian, tangga girder, reruntuhan | ubin `city_ruins_tileset.tres` (lihat `CityRuins/CREDITS_ASET.md`) | - | CC0 | - |
| lencana | potongan `GedungHunian/panel_peringatan.png` (Tech Base Modules) | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| kendaraan + pintu_kendaraan | `Adegan2/Gambar/kendaraan_hover.png` (Warped Vehicles) | ansimuz | bebas dipakai | https://opengameart.org/content/warped-vehicles |
| sisa perangkat | `GedungHunian/server.png` (Indoor Office Appliances) | semtex99 | CC0 | https://opengameart.org/content/indoor-office-appliances |
| terminal, tanda evakuasi, panel alarm, kusen & daun pintu blast | `GedungHunian/terminal_*.png`, `panel_evakuasi_kanan.png`, `panel_peringatan.png`, `pintu_kusen_*.png`, `pintu_daun.png` (Tech Base Modules) | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| sirene | `GedungHunian/lampu_dinding.png` (Lamps, Lights n Torches), di-tint merah | Reactorcore | CC0 | https://opengameart.org/content/lamps-lights-n-torches |
| hologram petugas & warga | `GedungHunian/echo_2.png`, `echo_4.png` (Warped City 2) | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |
| ikon menara di peta | `Bab2_RimbaNiskala/Balairung/Gambar/pilar.png` (Stone Platformer Tileset) | ArlanTR | CC0 | https://opengameart.org/content/stone-platformer-tileset |

### Pengolahan oleh script (dibuat dengan bantuan AI)
Script yang dipakai: `alat_bantu/gen_adegan4.py`.
- **Mutan:** satu kolom tampak samping dari spritesheet The Guard dipotong, lalu dijadikan siluet gelap dengan sisi kiri lebih terang.
- **Pipa & pelat:** dipotong dari tileset megabot, lalu diwarnai ulang ke abu-hijau logam. Pipa diperbesar 2×.
- **Lencana & pintu kendaraan:** dipotong dari gambar yang sudah ada di proyek.

### Bentuk sederhana yang digambar script (bukan aset gambar)
- 2 piksel mata merah pada siluet mutan
- kabel di punggung mutan 2 (Line2D)
- air menggenang dan kilaunya (ColorRect + Line2D)
- peta holografis: latar, tepi, jalur, dan titik
- kerucut jangkauan pandang mutan (Polygon2D merah transparan)
- kerucut cahaya lampu sorot dan garis terang di titian (Polygon2D + ColorRect kuning transparan)
- bukaan gelap di balik pintu blast (ColorRect)
- kedipan merah/hitam saat ketahuan (ColorRect)
- kabut (GradientTexture2D bawaan Godot, `Umum/Cahaya/cahaya_radial.tres`)

Tidak ada gambar baru yang digambar dari nol.

## Suara (milik tim, `SFX/`)
| Suara | Dipakai untuk |
|---|---|
| `metal_clang_01` | pintu kendaraan |
| `error_01` | sirene alarm kanal |
| `metal_debris_01` | mutan muncul |
| `error_02` | ketahuan |
| `archive_pickup` | lencana |
| `terminal_beep_01` | terminal, kotak sekring |
| `glitch_01/02` | rekaman terputus |
| `amb_underground_hum_loop` | dengung menara |

## File
| File | Keterangan |
|---|---|
| `adegan4_kanal.gd/.tscn` | alur adegan + menyelinap (AI) |
| `mutan_kota.gd` | patroli, pandangan + kerucut pandang, terpancing sirene, varian pelat/kabel/bungkuk (AI) |
| `res://Umum/Pintu/pintu_geser.gd` | daun pintu naik ke dalam kusen (dipakai juga di Menara & Pusat Arsip) (AI) |
| `Gambar/` | hasil olahan gambar CC0 |
