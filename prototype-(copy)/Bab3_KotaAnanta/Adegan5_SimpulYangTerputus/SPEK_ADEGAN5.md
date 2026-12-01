# Bab 3 · Adegan 5: Simpul yang Terputus (Menara Distribusi Energi)

Naskah: storyline Bab 3, Adegan 5. Jenisnya gameplay, berupa puzzle Resonansi dan kerja sama dengan Alya.

**Scene terpisah:** `menara_distribusi.tscn`, ukuran 1024 × 704 px, memakai tileset City Ruins.
- Masuk: tekan E di **pintu blast ujung Adegan 4** (`Adegan4.../PintuMenara`, x 9490). Pintu aktif setelah peta holografis muncul, lalu scene berganti ke menara.
- Keluar: pintu keluar di kanan bawah membawa ke `Adegan6_7_PusatArsip/pusat_arsip.tscn` lewat properti `scene_berikut`.

Isi scene: Player, Alya, Nara, TujuanHUD, dan menu jeda (`pause.tscn`), sama seperti scene Balairung di Bab 2.

## Denah (px)
| Bagian | Posisi |
|---|---|
| Lantai L0 | y 640. Pintu masuk x 72, pintu keluar x 946 |
| L1 kiri / L1 kanan (pijakan satu arah) | y 448, x 64–416 / x 640–960 |
| Pijakan antara | y 544, x 800–896 |
| L2 (atas inti) | y 288, x 416–608 |
| Pusat menara | x 512: batang + 4 cincin |
| Jendela ke kota | x 680–960, y 96–240 |

## Alur
1. **Masuk:** layar terang dari hitam. ALYA / AKSA / ALYA / NARA, persis naskah.
2. **Simpul 1** (x 230, E): Resonansi pertama membuat indikator 5 ruas merah berkedip, karena aliran **terlalu penuh**. ALYA berkata "Simpul pertama terlalu penuh. Turunkan alirannya sedikit!".
   Setiap E menurunkan aliran satu ruas. Pada 3 ruas indikator menjadi hijau, lalu AKSA "Begini?" dan ALYA "Ya! Sekarang arahkan ke jalur kanan. Jangan sentuh konduktor yang berkedip merah."
3. **Percabangan** (x 705, E): tuas berpindah dan energi mengalir ke jalur kanan. Dua **konduktor** di L1 kanan mulai berkedip merah (1,2 detik merah, 1 detik mati).
   Menyentuh konduktor saat merah membuat Aksa tersengat (kilat + bunyi) dan kembali ke pijakan. **Tidak ada nyawa**, karena proyek tanpa pertarungan.
4. **Simpul 2** (x 680, L1 kanan, E): jalur ke pusat menyala. **Platform bergerak** naik-turun antara L1 dan L2. AKSA "Tinggal satu."
5. **Tiba di L2:** ALYA "Tunggu. Ada sesuatu yang tidak cocok…". Cincin di pusat menara menyala karena arus kembali ke inti. NARA / AKSA / ALYA.
6. **Panel terakhir** (x 512, E):
   - Simbol emas di lengan Aksa menyala lebih terang: cahaya emas di tangan dan gelang berkilat.
   - Menara bergetar, lalu seluruh jalur energi menyala.
   - SISTEM KOTA: "Sinkronisasi diterima. Akses pusat... dipulihkan."
7. **Jendela:** kamera ke jendela (pemandangan kota tiga lapis). Menara kristal di kejauhan menyala dengan sinar ke langit, lampu-lampu jendela kota menyala bergelombang dari menara, lalu gerbang Pusat Arsip di ujung kota terbuka perlahan (daun naik, cahaya emas, sinar). Lalu NARA / AKSA / NARA / ALYA, persis naskah.
8. **Penutup:** pintu keluar terbuka (daun naik ke dalam kusen, di belakangnya bukaan gelap; pintu masuk tampil tertutup). Tujuan: **Masuki Pusat Arsip Kota Ananta**.

## Bukan dari naskah, mohon direvisi penulis
- Mekanik indikator aliran 5 ruas (target 3 ruas) dan tuas percabangan. Naskah hanya menyebut *memindahkan aliran Resonansi* dan *jalur kanan*.
- Aturan konduktor merah: tersengat lalu kembali ke pijakan.
- Petunjuk Nara (meta `petunjuk`) di Simpul 1, Percabangan, Simpul 2, dan Panel terakhir.
- Layar terang dari hitam saat masuk scene.

## Kredit gambar
Tidak ada gambar baru. Semua memakai aset yang sudah ada di proyek.

| Bagian | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| dinding, lantai, pijakan, platform bergerak | `CityRuins/city_ruins_tileset.tres` (lihat `CityRuins/CREDITS_ASET.md`) | – | CC0 | – |
| kota di jendela (3 lapis: `Gambar/kota_jauh.png`, `kota_tengah.png`, `kota_dekat.png`) | City Scrollable Background Pixel Art | Quantiset | CC0 | https://opengameart.org/content/city-scrollable-background-pixel-art |
| gerbang Pusat Arsip di kejauhan | `GedungHunian/pintu_kusen_mati.png`, `pintu_daun.png` (Tech Base Modules), skala 0,38 | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| menara jauh | `Bab2_RimbaNiskala/Balairung/Gambar/pilar.png` (Stone Platformer Tileset) | ArlanTR | CC0 | https://opengameart.org/content/stone-platformer-tileset |
| batang inti, konduktor | `Adegan4.../Gambar/pipa_besar.png` (MegaBot Areas Pack 1) | ansimuz | CC0 | https://opengameart.org/content/megabot-areas-pack-1 |
| kabel menggantung | `GedungHunian/sulur_gantung.png`, `akar_plafon.png` (Nature Props, di-tint logam) | Reactorcore | CC0 | https://opengameart.org/content/nature-props-surface-forest |
| simpul, panel, percabangan, pintu | `GedungHunian/terminal_*.png`, `panel_peringatan.png`, `pintu_kusen_*.png`, `pintu_daun.png` (Tech Base Modules) | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |

### Bentuk sederhana yang digambar script (bukan aset gambar)
- cincin pusat menara (`cincin_monumen.gd` dari Adegan 3)
- jalur energi dan tuas (Line2D)
- indikator aliran (ColorRect)
- jendela: langit, bintang, bingkai, 2 tiang tipis, 70 lampu jendela kota (kotak 2×2 px), celah cahaya emas gerbang (ColorRect + Line2D)
- sinar menara dan sinar gerbang (GradientTexture2D bawaan Godot, `Umum/Cahaya/cahaya_radial.tres`)
- Pengolahan lapisan kota oleh script: dipotong 1400×520 px dari gambar asli lalu diperkecil 4× (nearest), tanpa mengubah piksel. Warna diatur lewat modulate. Posisi lampu kota dipilih script hanya di titik yang ada bangunannya.
- kilat sengatan (ColorRect)

### Tile oleh script (dibuat dengan bantuan AI)
`alat_bantu/buat_menara_tile.gd` mengisi tile dinding, lantai, dan pijakan, lalu menyimpan scene. Tim bisa merapikan susunan tile langsung di editor.

## Suara (milik tim, `SFX/`)
| Suara | Dipakai untuk |
|---|---|
| `resonance_note_1/3/5` | simpul dan panel |
| `error_01` | aliran terlalu penuh |
| `terminal_beep_01` | menurunkan aliran |
| `metal_clang_01` | tuas |
| `electric_zap_01` | sengatan |
| `gong_ageng` | menara bergetar |
| `resonance_puzzle_solved` | sinkronisasi |
| `blast_door` | pintu |
| `amb_underground_hum_loop` | latar |

## File
| File | Keterangan |
|---|---|
| `adegan5_menara.gd` | alur adegan (AI) |
| `menara_distribusi.tscn` | scene menara |
