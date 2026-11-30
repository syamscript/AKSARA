# Bab 3 · Adegan 4: Yang Tersisa dari Manusia (Kanal & Distrik Industri)

Naskah: storyline Bab 3, Adegan 4.
Scene: `adegan4_kanal.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `Adegan4YangTersisaDariManusia`.
Letak: Area5_UndergroundEntrance, x 8320–9536 (turunan bertingkat menuju aula beton). Tile level tidak diubah.

## PERUBAHAN DARI NASKAH: tanpa pertarungan (revisi dosen)
Bagian naskah yang diganti:
- *"Mutan Kota muncul... Pertarungan dimulai."*
- *"Pemain bertarung. Setelah musuh dikalahkan..."*

Gantinya adalah bagian **menyelinap**:
- 3 Mutan Kota berpatroli di kabut. Setiap mutan berhenti di ujung patrolinya. Matanya berkedip sebagai tanda, lalu ia berbalik.
- Mutan hanya melihat ke arah hadapnya (±100 px; mutan 3 ±70 px; di lantai yang sama). Jangkauan pandang terlihat sebagai **kerucut merah tipis** di depan mutan (berkedip saat mutan akan berbalik). Aksa juga ketahuan kalau bersentuhan dengan mutan.
- Aksa tidak terlihat kalau berdiri di balik **pipa besar** (3 tempat). Aksa juga bisa **melompati** mutan saat mutan membelakanginya.
- Kalau terlihat: layar berkedip merah lalu hitam, Aksa kembali ke awal ruangan (lantai F2, x 8760), dan mutan kembali ke posisi awal.
- Kalau sampai di **zona aman** sisi kanal (x 9372, di luar jangkauan pandang): Nara menyarankan **panel alarm kanal**. Tujuan: "Nyalakan panel alarm kanal untuk memancing mereka menjauh".
- Panel alarm (**E**, x 9384): sirene di dinding kiri (x 8990) berbunyi dan berkedip merah. Kamera memperlihatkan para mutan menoleh, berjalan ke arah suara, lalu hilang ke kabut dan air gelap. Bagian ini menggantikan *"setelah musuh dikalahkan"* (dulu mutan langsung hilang sendiri; sekarang pemain yang memancingnya).

Dialog AKSA dan NARA saat mutan muncul tetap **persis naskah**, termasuk kalimat *"Jangan menganggap pola serangan mereka sama."*

## Alur
| Posisi | Objek | Pemicu | Isi |
|---|---|---|---|
| x 8420 (F0) | PemicuAwal | Aksa lewat | tujuan Adegan 3 selesai. Kamera turun ke aula, pintu kendaraan terbuka, sosok bergerak di kabut. ALYA / NARA. Mutan muncul jelas (pelat logam, kabel di punggung). AKSA / NARA |
| F2–F4 | Mutan1 (pelat, F3 x 8965–9070), Mutan2 (kabel, F4 x 9135–9200), Mutan3 (bungkuk, F4 x 9262–9300) | otomatis | menyelinap. Tujuan sementara: "Lewati para mutan tanpa terlihat" |
| x 8925 (F3), 9105, 9230 (F4) | Pipa besar | berdiri di baliknya | tempat bersembunyi |
| x 9372 | PemicuAman (zona aman) | Aksa sampai | NARA menyarankan panel alarm. Tujuan: "Nyalakan panel alarm kanal untuk memancing mereka menjauh" |
| x 9384 | PanelAlarm | **E** | sirene (x 8990) berbunyi, mutan terpancing lalu hilang di kabut. Lalu Alya menemukan lencana pekerja di dekat sisa perangkat (x 9400): ALYA / AKSA / NARA / ALYA. Lencana diletakkan kembali |
| x 9424 | Terminal evakuasi | **E** | ECHO PETUGAS / ECHO WARGA / ECHO PETUGAS, rekaman terputus. Lalu ALYA / AKSA / ALYA / AKSA / NARA / ALYA / NARA / AKSA |
| – | – | otomatis | dengung berat (kamera bergetar), peta holografis (x 9320) jalur ke pusat distribusi energi. Tujuan: **Buka akses Menara Distribusi** |
| x 9490 | PintuMenara (pintu blast) | **E**, aktif setelah peta | kusen menyala hijau saat aktif. Saat **E**: daun pintu naik ke dalam kusen (di belakangnya bukaan gelap), layar memudar, pindah ke scene `Adegan5_SimpulYangTerputus/menara_distribusi.tscn` |

## Bukan dari naskah, mohon direvisi penulis
- Seluruh bagian menyelinap (pengganti pertarungan).
- Tujuan sementara "Lewati para mutan tanpa terlihat".
- Kalimat Nara (pengganti pertarungan):
  - "Mereka bereaksi pada gerakan di depannya. Bersembunyilah di balik pipa, dan lewati mereka saat mereka membelakangimu."
  - "Mereka melihatmu. Tunggu di balik pipa sampai mereka berbalik." (hanya muncul saat pertama kali ketahuan)
- Petunjuk Nara di terminal: "Terminal di sisi kanal itu masih menyimpan catatan. Tekan E."
- Petunjuk Nara di pintu menara: "Pintu ini mengarah ke Menara Distribusi. Tekan E."
- Para mutan terpancing sirene lalu menghilang ke kabut (pengganti *setelah musuh dikalahkan*).
- Panel alarm kanal + sirene, tujuan "Nyalakan panel alarm kanal untuk memancing mereka menjauh", dan kalimat Nara: "Mereka masih menjaga jalur ini. Panel alarm kanal di dekatmu masih berfungsi. Bunyikan, dan suaranya akan menarik mereka menjauh."
- Petunjuk Nara di panel: "Panel alarm itu masih menyala. Tekan E untuk memancing mereka menjauh."
- Bekas tulisan evakuasi kini berupa 3 panel tanda evakuasi yang diredupkan (tanpa teks; dulu Label berisi teks karangan).

## Catatan level
- Level berakhir di x 9536. `ChapterEnd` (x ≈ 9376) hanya mencetak "chapter finished" dan tidak berpindah scene, jadi aman.
- Adegan 5 (Menara Distribusi) dibuat sebagai **scene terpisah**. Masuknya lewat PintuMenara (x 9490).

## Tugas tim (slot gambar)
| Yang diganti | Caranya |
|---|---|
| Sprite Mutan Kota (3 varian) | buat SpriteFrames berisi animasi `jalan` dan `diam` (kaki di bawah, tinggi ±50 px, menghadap kanan). Isi properti **frames_tim** di node `Mutan1/2/3`. Pelat logam (varian 0) dan kabel (varian 1) tetap ditambahkan script, atau matikan kalau sudah ada di sprite |
| Lencana pekerja | ganti `Gambar/lencana.png` (±12×14 px) |

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| mutan_diam, mutan_jalan_1-4 (siluet sementara) | The Guard | knekko | CC0 | https://opengameart.org/content/the-guard |
| pipa_besar, pipa_datar, pelat_logam | MegaBot Areas Pack 1 (Under Pipes Area) | ansimuz | CC0 | https://opengameart.org/content/megabot-areas-pack-1 |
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
| `terminal_beep_01` | terminal |
| `glitch_01/02` | rekaman terputus |
| `amb_underground_hum_loop` | dengung menara |

## File
| File | Keterangan |
|---|---|
| `adegan4_kanal.gd/.tscn` | alur adegan + menyelinap (AI) |
| `mutan_kota.gd` | patroli, pandangan + kerucut pandang, terpancing sirene, varian pelat/kabel/bungkuk (AI) |
| `res://Umum/Pintu/pintu_geser.gd` | daun pintu naik ke dalam kusen (dipakai juga di Menara & Pusat Arsip) (AI) |
| `Gambar/` | hasil olahan gambar CC0 |
