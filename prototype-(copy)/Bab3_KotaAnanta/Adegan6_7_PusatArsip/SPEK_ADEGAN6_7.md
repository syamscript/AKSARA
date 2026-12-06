# Bab 3 · Adegan 6: Nama di Dalam Sistem + Adegan 7: Pintu Menuju Ingatan

Naskah: storyline Bab 3, Adegan 6 dan Adegan 7.
**Scene terpisah:** `pusat_arsip.tscn`. Masuknya dari pintu keluar Menara Distribusi, lewat properti `scene_berikut` di `menara_distribusi.tscn`.

Isi scene:
- **Ruang bundar (Adegan 6):** x 0–1024, lantai y 384.
- **Set sinematik Adegan 7** di sebelah kanan ruang bundar:
  - ruang lift: x 1200–1512, lantai y 704
  - lorong putih: x 1524–2240

## Alur Adegan 6
1. Pemicu di x 330 menjalankan dialog ALYA / NARA / AKSA / NARA / AKSA. Setelah itu lingkaran tangan di pilar aktif.
2. **E di lingkaran:** Nara memotong. NARA / AKSA / NARA / ALYA / NARA / AKSA. Lalu hening, proyeksi Nara berkedip, dan NARA / AKSA.
3. **Pilihan** (tombol **1/2/3**, atau W/S lalu E):
   - A: Mempercayai Nara
   - B: Menuntut kejujuran
   - C: Meminta Alya menilai

   Dialog tiap pilihan persis naskah. Hasilnya dicatat di `Umum/Relasi/relasi.gd`:
   - `pilihan["bab3_terminal_pusat"]` berisi "A", "B", atau "C"
   - A menambah `kepercayaan_nara`, B menguranginya
   - C menambah `kedekatan_alya`

   Kejadian utama tetap sama untuk ketiga pilihan.
4. **Tangan di lingkaran:**
   - Aksara emas menyebar, gelang menyala, dan ruangan gelap sesaat.
   - Enam baris SISTEM KOTA sampai "Selamat datang kembali, SUBJEK AWAL."
   - Aksa menarik tangan. Pilar tetap menyala.
5. **Setelah identifikasi:**
   - Dialog AKSA / ALYA / AKSA / NARA / AKSA / NARA.
   - Nara mendekati pilar dan menyala sesaat, seperti mengenali tempat itu, lalu menunduk dan meredupkan pita aksara.
   - ALYA / NARA.
   - Panel peta arsip muncul di atas terminal: kisi, ruang-ruang, posisi Aksa (titik merah), dan sektor terkunci bergembok. Sektor berkedip emas, gembok hilang, lalu label **"ARSIP IDENTITAS — PROTOKOL AWAL"** tampil di bilah bawah.
   - Peringatan SISTEM KOTA, lalu AKSA / NARA.
   - Lift terbuka. Tujuan: "Masuki lift arsip".

## Alur Adegan 7
1. **E di lift:** layar memudar ke ruang lift. Kamera mendekat ke relief tujuh kapsul: enam retak, satu utuh bersimbol. Nomor kapsul tidak diperlihatkan.
   Dialog ALYA / AKSA / NARA / AKSA / NARA.
2. **Lift bergerak:** garis cahaya bergeser dan kamera bergetar halus.
   - Tiga baris SISTEM KOTA.
   - Lampu berubah merah, alarm, lalu suara mekanis rendah dari jauh.
   - ALYA / NARA / AKSA.
   - Proyeksi Nara bergetar, lalu NARA "Seseorang yang seharusnya tidak pernah dilupakan." / AKSA "Siapa?"
3. **Lift berhenti:** pintu terbuka sedikit, memperlihatkan lorong putih dengan kapsul penyimpanan dan simbol yang sama dengan gelang. SISTEM KOTA "...Subjek Awal... arsip belum selesai..."
4. **Penutup:**
   - Aksa melangkah keluar dan Alya menyusul. Nara diam dan berkedip sejenak, lalu kembali stabil.
   - Layar hitam, lalu **"BAB 3 SELESAI"**.
   - Musik penutup: dengung mekanis rendah ditambah `bab4_ruang_arsip.ogg`.

## Batas lore (dipatuhi)
- Nara tidak diungkap sebagai ibu Aksa. Yang ditampilkan hanya jeda, kedipan, dan pertanyaan yang tidak dijawab.
- Prosedur Subjek 01–06 tidak dijelaskan. Yang muncul hanya istilah Subjek Awal, Subjek 07, dan tujuh kapsul.
- Nomor kapsul pada relief tidak diperlihatkan.

## Bukan dari naskah, mohon direvisi penulis
- Tujuan "Masuki lift arsip" (penghubung ke Adegan 7), dan petunjuk Nara di lingkaran dan lift.
- Cara Nara "mengenali tempat": karena Nara berupa bola tanpa wajah, ditampilkan dengan mendekat ke pilar lalu menyala sesaat.
- Musik penutup memakai lagu yang sudah ada (`bab4_ruang_arsip.ogg`). Belum ada melodi "senandung" khusus.
- Layar terang dari hitam saat masuk scene.
- Judul panel peta "PETA ARSIP TERDALAM" (naskah hanya menyebut *peta arsip terdalam*).
- Setelah "BAB 3 SELESAI", layar berhenti di situ. Lanjut ke Bab 4 atau menu = TODO tim.

## Tugas tim (slot gambar)
| Node | Isi | Cara |
|---|---|---|
| `Pilar/Pita` (`pita_aksara.gd`) | **pita aksara emas** (PNG transparan, tinggi ±20 px, bisa diulang horizontal) | isi properti **tekstur_tim**. Selama kosong, tampil garis dan titik emas yang digambar script (bukan huruf aksara) |
| `RuangLift/Relief/Kapsul1..7` | relief tujuh kapsul (opsional) | ganti texture. Retak = Line2D `Retak1..6` |

## Kredit gambar
Tidak ada gambar baru. Semua memakai aset yang sudah ada di proyek.

| Bagian | Aset | Pembuat | Lisensi | Sumber |
|---|---|---|---|---|
| dinding, lantai | `CityRuins/city_ruins_tileset.tres` (lihat Kredit/CREDITS.md bagian 2a) | – | CC0 | – |
| pilar hitam | `Adegan4.../Gambar/pipa_besar.png` (MegaBot Areas Pack 1), di-tint hitam | ansimuz | CC0 | https://opengameart.org/content/megabot-areas-pack-1 |
| kapsul (relief & lorong), pintu | `GedungHunian/kapsul_*.png`, `pintu_kusen_mati.png`, `pintu_daun.png` (Tech Base Modules) | Reactorcore | CC0 | https://opengameart.org/content/tech-base-modules |
| musik ruang / penutup | `bab3_kota_ananta_kuil.ogg`, `bab4_ruang_arsip.ogg` (lihat `AKSARA_Musik/.../music_map.json`) | – | CC0 | – |

### Bentuk sederhana yang digambar script (bukan aset gambar)
- garis kubah, gelap sesaat, dan kotak pilihan (Panel/Label bawaan Godot)
- pita garis emas (`pita_aksara.gd`)
- lingkaran tangan dan simbol (`cincin_monumen.gd`)
- peta arsip: panel, kisi, bilah judul, ruang, gembok, label (ColorRect, Line2D, Label)
- bukaan gelap di balik pintu masuk dan lift (ColorRect); daun lift naik ke dalam kusen (`Umum/Pintu/pintu_geser.gd`)
- garis retak relief (Line2D)
- dinding lift, garis cahaya, pintu lift, dinding dan lantai lorong putih (ColorRect)
- tulisan "BAB 3 SELESAI" (Label)

## File
| File | Keterangan |
|---|---|
| `adegan6_7_pusat_arsip.gd` | alur Adegan 6 + 7 (AI) |
| `pita_aksara.gd` | pita aksara emas berputar (AI) |
| `pusat_arsip.tscn` | scene (tile diisi `alat_bantu/buat_pusat_arsip_tile.gd`) |
| `Umum/Dialog/pilihan.gd` | kotak pilihan dialog, bisa dipakai ulang (AI) |
| `Umum/Relasi/relasi.gd` | variabel relasi antar scene (AI) |
