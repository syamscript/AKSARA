# Bab 3 · Adegan 2: Kota Tanpa Penghuni

Naskah: storyline Bab 3, Adegan 2. Jenisnya gameplay (eksplorasi + pemindai) di Distrik Hunian.
Scene: `adegan2_distrik.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `Adegan2KotaTanpaPenghuni`.

## Alur di jalan utama distrik
| Posisi x | Objek | Pemicu | Isi |
|---|---|---|---|
| 2852, 3640 | 2 kendaraan kuno berdebu | – | dekorasi |
| 3470 → 3520 | Pengeras suara kota | Aksa lewat | SISTEM KOTA bicara patah-patah (bunyi gangguan + LED berkedip), lalu Alya / Aksa / Nara |
| 3990 | Rumah keluarga | **Q (pindai)**, aktif setelah pengumuman | Echo Anak berlari, Echo Ibu di pintu. Rekaman berulang 3×, terputus, lalu hilang. Setelah itu Alya / Aksa / Alya / Aksa |
| 4100 | Bingkai foto digital retak | **E** (opsional) | layar nyaris menyala tetapi tidak, lalu Nara / Aksa |
| 4185 | Panel identifikasi (merah) | dekat: kalimat Nara. **E**: buka | panel berubah emas, gelang menyala, gerbang terbuka, lalu Alya / Aksa / Nara / Aksa / Nara |
| 4320 | Gerbang = pintu masuk gedung hunian | – | terkunci (tidak bisa dilewati) sampai panel dipakai |
| 3896, 4084 | Jendela rumah keluarga | – | **isi rumah terlihat di balik jendela**: kiri meja makan + 2 kursi + lampu dinding, kanan kompor + rak panci + botol (naskah: *meja makan, kursi, dan perangkat rumah tangga masih tersusun rapi*) |
| 2440, 3730 | 2 papan informasi holografis (`papan_holo_jalan.tscn`) | otomatis | redup, lalu sesekali menyala 1,5–4 detik dengan kedipan dan bunyi neon (Arah Suasana Bab 3). Simbol kota memakai `Adegan1_GerbangKota/Gambar/papan_holo_1-2.png` (tugas tim) |

Tujuan di layar:
- Adegan 1 selesai (x = 1990): **Telusuri Distrik Hunian**
- Setelah gerbang terbuka: **Temukan Arsip Distrik**. Isinya adalah papan arsip, terminal, dan rekaman di dalam gedung yang sudah ada.

## Catatan naskah
- Naskah menulis "Prompt pemindai [R]". Di game, R = membaca dan **Q = pindai** (sesuai `aksi_input.gd`), jadi di sini dipakai Q.
- **Bukan dari naskah, mohon direvisi penulis:**
  - tujuan sementara "Telusuri Distrik Hunian"
  - petunjuk Nara di rumah: "Perangkat di rumah ini masih menyimpan rekaman. Tekan Q untuk memindai."
  - petunjuk Nara di panel: "Panel itu meminta identifikasi warga. Dekatkan tanganmu dan tekan E."
  - baris rekaman di gedung (`GedungHunian/Script/titik_rekaman.gd`) diganti, karena pengumuman lama dan komentar Alya kini dipakai di Adegan 2
- Gerbang hanya bisa dibuka setelah rekaman keluarga diputar, agar urutan cerita terjaga. Bingkai foto boleh dilewati.

## File
| File | Keterangan |
|---|---|
| `adegan2_distrik.gd/.tscn` | alur adegan (AI) |
| `papan_holo_jalan.gd/.tscn` | papan holo jalan yang menyala sesekali (AI) |
| `Umum/Dialog/percakapan.gd` | memutar percakapan saat gameplay: AKSA / ALYA / NARA / pembicara lain (AI) |
| `Umum/Dialog/objek_interaktif.gd` | objek E atau Q serba guna: sinyal `dipakai`, prompt, petunjuk Nara (AI) |
| `Umum/Dialog/prompt_Q.png` | ikon tombol Q (CC0, sumber sama dengan prompt E/R) |
| `Umum/Nara/nara.gd` | + objek yang terkena gelombang pindai akan dipanggil `dipindai()` (AI) |

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| kendaraan_hover | Warped Vehicles | ansimuz | bebas dipakai, boleh diubah (keterangan pembuat) | https://opengameart.org/content/warped-vehicles |
| pengeras_suara_1-4 | Warped City 2 (props/lights) | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |
| echo_anak_1-8 | Boy Npc | Blind Harpy Gamedev | CC0 | https://opengameart.org/content/boy-npc |
| echo_ibu_1-8 | Dancing Girl Sprites (snap) | ansimuz | CC0 | https://opengameart.org/content/dancing-girl-sprites |
| bingkai_foto | Framed Artwork (24x24) + pola retak dari jendela_broken | GotMop | CC0 | https://opengameart.org/content/framed-artwork |
| gerbang_pintu, panel_merah, panel_emas | Tech Base Modules | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| kusen pintu rumah, lampu dinding, meja | dipakai ulang dari `GedungHunian/` (lihat CREDITS_DEKOR.md) | – | CC0 | – |
| jendela_isi_makan, jendela_isi_dapur (isi: meja makan + kursi, kompor, rak panci, botol) | Oldschool FPS decoration sprites (folder Kitchen) | knekko | CC0 | https://opengameart.org/content/oldschool-fps-decoration-sprites |
| papan holo jalan | papan_holo_1-4 dari Adegan 1 (Warped City 2) | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |

Pengolahan gambar memakai script `gen_adegan2.py` (dibuat dengan bantuan AI):
- **kendaraan berdebu:** warna dipudarkan, lalu 3 piksel teratas dicampur warna debu
- **hologram:** diwarnai sian dengan garis pindai
- **bingkai foto:** layar digelapkan dan diberi pola retak

Tambahan (script `alat_bantu/gen_adegan3.py`, dibuat dengan bantuan AI):
- **jendela_isi_makan / jendela_isi_dapur:** isinya sprite Kitchen milik knekko yang disusun tanpa diubah. Kompor dipotong bagian cerobongnya.
- Yang **digambar script** sebagai bentuk sederhana: bingkai, sekat jendela, warna dinding dan lantai polos di dalam rumah, serta lapisan kaca tipis.

Tidak ada gambar baru yang digambar dari nol.
