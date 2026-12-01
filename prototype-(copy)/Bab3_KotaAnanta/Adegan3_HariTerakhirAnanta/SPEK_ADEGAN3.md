# Bab 3 · Adegan 3: Hari Terakhir Ananta (Alun-alun Arsip)

Naskah: storyline Bab 3, Adegan 3. Jenisnya gameplay (puzzle Resonansi), lalu sinematik.
Scene: `adegan3_alun_alun.tscn`, dipasang di `Scene/city_ruins_level.tscn` sebagai node `Adegan3HariTerakhirAnanta`.
Letak: Area4_OvergrownCity, x 6990–7940, tanah y = 1056. Tile level tidak diubah.

## Alur
| Posisi x | Objek | Pemicu | Isi |
|---|---|---|---|
| 6995 | PemicuMasuk | Aksa lewat | tujuan "Temukan Arsip Distrik" selesai |
| 7420 | PemicuMonumen | Aksa lewat | ALYA (pola lantai, tiga jalur) lalu NARA (aktifkan ketiga simpul). Terminal aktif |
| 7230 | Terminal1 (tanah kiri) | **E** | Resonansi: gelang menyala, nada, jalur lantai kiri menyala |
| 7420, y 864 | Terminal2 (di atas reruntuhan melayang) | **E** | naik lewat pijakan kayu x 7168–7232, lalu double jump. Jalur menyusuri reruntuhan turun ke lantai |
| 7860 | Terminal3 (tanah kanan) | **E** | jalur lantai kanan menyala |
| 7650 | Monumen: alas, lingkaran, kristal | 3 simpul aktif | sinematik proyeksi sejarah (lihat bawah) |

Urutan terminal bebas. Lingkaran monumen punya 3 titik simpul yang ikut menyala.

### Sinematik (setelah 3 simpul aktif)
1. Kristal menyala. Layar memudar singkat, lalu Aksa (dan Alya) berdiri di depan monumen. Nara memindai kristal (sinar tipis).
2. **Proyeksi hangat:** gedung, menara energi yang berdenyut teratur, kendaraan bergerak, dua anak berlarian, warga. Cahaya oranye. ECHO PETUGAS lalu ECHO ILMUWAN.
3. **Proyeksi berganti:** warna meredup jadi merah, alarm, gedung berubah bentuk (skew/scale), akar tumbuh menembus logam, warga diselimuti cahaya tidak stabil (berkedip putih). ECHO PETUGAS, ECHO ILMUWAN, lalu ECHO LAIN.
4. Kilatan putih, tulisan "PELEBURAN" berulang, lalu seluruh hologram padam.
5. Dialog ALYA / AKSA / NARA / ALYA / NARA / AKSA / ALYA, persis naskah.
6. Kamera mendekat ke kristal. Pantulan anak kecil muncul sesaat. Aksa menoleh, pantulan hilang. AKSA / ALYA / NARA ("Gangguan visual...").
7. Nara mematikan pemindaian: sinar hilang, bunyi `nara_comm_close`, Nara kembali ke Aksa. Kamera kembali.
8. Tujuan: **Capai Distrik Industri dan cari jalur menuju Menara Distribusi**.

## Batas lore (dipatuhi)
- AKSARA tidak disebut. Yang dijelaskan hanya "jaringan pengatur kehidupan" dan Peleburan.
- Anak di kristal tidak diberi nama atau penjelasan. Nara menyebutnya "gangguan visual".
- Tidak ada petunjuk tentang Nara sebagai ibu, Subjek 01–06, Aron, atau ayah Aksa.

## Bukan dari naskah, mohon direvisi penulis
- Tujuan sementara: "Aktifkan tiga simpul di Alun-alun Arsip".
- Petunjuk Nara di terminal:
  - "Simpul ini masih bisa merespons Resonansi. Dekatkan tanganmu dan tekan E."
  - "Salah satu simpul ada di atas reruntuhan. Naiki pijakan kayu itu."
- Potong singkat (layar memudar) yang memindahkan Aksa ke depan monumen sebelum proyeksi.

## Tugas tim (slot gambar)
| Node | File yang diharapkan | Ukuran | Isi |
|---|---|---|---|
| `Pilar/Pilar1..4/Relief` | `Relief/relief_pilar_01..04.png` | 24 × 56 | relief manusia, akar, dan pola geometris (naskah). Palet sama dengan `GedungHunian/SPEK_RELIEF.md` |
| `Patung/Patung1..2` | `Patung/patung_aksara_01..02.png` | 64 × 96 | **patung bermotif geometris aksara Nusantara**. Sementara memakai stela batu CC0 (`Gambar/patung_placeholder.png`) |
| `Monumen/Cincin` (opsional) | sprite lingkaran bermotif aksara | ± 90 × 130 | sekarang berupa busur emas yang **digambar script** (`cincin_monumen.gd`) |

Simpan PNG di folder `Bab3_KotaAnanta/Adegan3_HariTerakhirAnanta/`. Lalu buka `adegan3_alun_alun.tscn`, pilih node, dan seret PNG ke properti **Texture**.
Untuk patung, ganti texture node `Patung1/2`. Kaki patung berada di y = 1056, jadi atur `position.y` = 1056 − tinggi/2.

## Kredit gambar
| Gambar | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| kristal, kristal_redup | Hexagonal Gemstones | binarystep | CC0 | https://opengameart.org/content/hexagonal-gemstones |
| alas_monumen, patung_placeholder | Shrine or Gravestone | simranzenov | CC0 | https://opengameart.org/content/shrine-or-gravestone |
| proyeksi_gedung_1-3 | potongan `CityRuins/Backgrounds/bg_2_midground.png` (Buildings, Kutejnikov) | Kutejnikov | CC0 | https://opengameart.org/content/buildings-4 |
| pilar | `Bab2_RimbaNiskala/Balairung/Gambar/pilar.png` (Stone Platformer Tileset) | ArlanTR | CC0 | https://opengameart.org/content/stone-platformer-tileset |
| akar di pilar & proyeksi | `GedungHunian/sulur_gantung.png`, `akar_plafon.png` (Nature Props Surface Forest) | Reactorcore | CC0 | https://opengameart.org/content/nature-props-surface-forest |
| terminal kecil | `GedungHunian/terminal_mati/aktif.png` (Tech Base Modules) | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| warga dalam proyeksi | `GedungHunian/echo_1-3.png` (Warped City 2) | ansimuz | CC0 | https://opengameart.org/content/warped-city-2 |
| anak dalam proyeksi & pantulan | `Adegan2/Gambar/echo_anak_*.png` (Boy Npc) | Blind Harpy Gamedev | CC0 | https://opengameart.org/content/boy-npc |
| kendaraan dalam proyeksi | `Adegan2/Gambar/kendaraan_hover.png` (Warped Vehicles) | ansimuz | bebas dipakai | https://opengameart.org/content/warped-vehicles |

Gambar diunduh dari mirror GitHub `zuujis-cc0/opengameart-2d-art-*` (CC0).

### Pengolahan oleh script (dibuat dengan bantuan AI)
Script yang dipakai: `alat_bantu/gen_adegan3.py`.
- **Kristal:** latar hitam dibuat transparan, kristal paling sian dipilih otomatis, lalu diperbesar 3×. Versi redup digelapkan.
- **Alas & patung sementara:** warna diubah ke gradasi batu (#2a313b → #7d8794) dan diperbesar 3× / 2×. Untuk alas, hanya bagian bawah yang dipotong.
- **Gedung proyeksi:** dipotong dari bg_2, diwarnai sian hologram, dan diberi garis pindai.

### Bentuk sederhana yang digambar script (bukan aset gambar)
- lingkaran monumen (busur + titik)
- tiga jalur lantai (Line2D)
- sinar pindai Nara (Line2D)
- latar dan garis dasar proyeksi (ColorRect)
- kilatan putih (ColorRect)
- tulisan "PELEBURAN" (Label, font bawaan Godot)

Tidak ada gambar baru yang digambar dari nol.

## Suara (milik tim, `SFX/`)
| Suara | Dipakai untuk |
|---|---|
| `resonance_note_1/3/5` | tiap simpul |
| `resonance_puzzle_solved` | kristal menyala |
| `gong_ageng` | proyeksi hangat |
| `error_01` diulang | alarm |
| `glitch_01/02` | gangguan proyeksi |
| `glass_break_01` | kilatan putih |
| `scanner_sweep` | Nara mulai memindai |
| `nara_comm_close` | Nara mematikan pindai |

## File
| File | Keterangan |
|---|---|
| `adegan3_alun_alun.gd/.tscn` | alur adegan (AI) |
| `cincin_monumen.gd` | lingkaran monumen yang digambar script (AI) |
| `Gambar/` | hasil olahan gambar CC0 (lihat kredit) |
