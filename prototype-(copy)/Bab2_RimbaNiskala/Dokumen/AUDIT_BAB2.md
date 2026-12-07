# AUDIT Bab 2 Rimba Niskala

Aturan tetap: lihat `Bab3_KotaAnanta/Dokumen/AUDIT_BAB3.md` (bagian ATURAN TETAP).

## Keputusan pengguna (2 Des 2026)
| Pertanyaan | Pilihan |
|---|---|
| Pengganti pertarungan Mutan Adaptif (A3, A5) | **A · Silau Saber & Pola** (silau dari sisi sama 2× → sisi itu mengeras; silau punggung → pusing → jerat akar). 6 Des 2026: saber diganti **Gelombang Resonansi** |
| Pengganti boss Sang Penjaga Rimba (A6) | **A · Simpul pada Jeda** (hindari serangan, nyalakan simpul arena saat jeda; Penjaga menutup simpul terakhir; simpul pusat di fase akhir) |
| Pembagian scene | **3 scene**: `bab2_hulu` (A1–3), `bab2_kolam` (A4–5), `bab2_sanctum` (A6–7). Urutan kerja A1–2 → A3–4 → A5–7 |
| Balairung Lima Nadi | **tetap terpisah**; titik sambung disiapkan di akhir A7 |
| Aset | CC0 + Legacy-Fantasy (aset tim), slot tim ditandai |
Skema & denah yang disetujui: `skema_*.png`, `denah_1_hulu.png`, `denah_2_kolam.png`, `denah_3_sanctum.png` di folder ini.
Peta keseluruhan hasil jadi (render dari game + anotasi): `peta_bab2_keseluruhan.png` (`alat_bantu/render_peta_bab2.gd` + `anotasi_peta_bab2.py`).

## Batch 1: Adegan 1–2 (`bab2_rimba.tscn` (Hulu))
| Pemeriksaan | Hasil |
|---|---|
| Dialog persis naskah (`alat_bantu/cek_dialog_bab2.py`) | A1 16/16, A2 18/18 cocok; 0 baris script di luar naskah |
| `audit_path.py` (path res:// & await aman) | 0 masalah di file baru. Temuan lama: `Balairung/balairung.gd` memakai `get_tree().create_timer` (prototipe tim, tidak diubah) |
| `audit_muat.gd` (Bab 1, 2, 3, Umum) | 88 file, gagal 0 |
| `uji_transisi.gd` (Bab 3 A4→5→6) | lulus |
| `uji_transisi_bab1_bab2.gd` (tombol "Lanjut ke Bab 2") | lulus: Bab1 → `Bab2Hulu`, Adegan 1 berjalan |
| `uji_bab2_a12.gd` alur penuh (headless + render) | 0 gagal: sinematik A1, gerbang menghalangi, celah runtuh, jatuh → titik aman, jalur atas tak terjangkau sebelum simpang, simpang (terowongan tertutup, tangga tumbuh), panel, naik 3 pijakan dengan lompatan biasa, lintasan bergerak tak bisa diseberangi (juga lompat ganda + lari), simpul 1 menghentikan lintasan, menyeberang, simpul 2 → jembatan, Alya mendekat, terminal + baris rusak, arsip bab2 1/1, tujuan Lembah Spora, batas sementara, jatuh dari jalur atas → kembali |
| `uji_bab2_a12.gd -- lewati` (tahan E) | lulus: kontrol kembali, Aksa x 470, daun tertutup, gerbang tertutup |
| Render sebelum/tengah/sesudah | `out/uji2/*.png` dicek: layar hitam, gerbang menutup, hutan + kubah, judul, daun, dialog, kontrol; simpang, tangga, jalur atas, lintasan, jembatan, terminal, baris rusak, turunan |
| Kamera sinematik dibatasi ke area aktif | `limit_right = 1150` selama Adegan 1 |
| Await memakai `(Engine.get_main_loop() as SceneTree)` | ya, di semua script Bab 2 baru |
| Scene ditulis generator teks (bukan `PackedScene.pack`) | ya: `alat_bantu/buat_tscn_bab2_hulu.py` |

Catatan uji: proyek memakai 200 tick fisika/detik; uji memakai waktu game. Di uji headless, `last_tap_time` pemain di-reset
sebelum menekan arah agar "ketuk dua kali = lari" (diukur jam dinding) tidak terpicu karena waktu uji dipercepat.

## Batch 2: Adegan 3–7 (`bab2_rimba.tscn` (Hulu) lembah, `bab2_rimba.tscn` (WilayahKolam, geser x +5400), `bab2_rimba.tscn` (WilayahSanctum))
Pilihan tambahan pengguna: gaya Fragmen Memori **A · Ruang Memori di dunia**; skema `skema_a3.png` … `skema_a7.png` disetujui ("Setuju, bangun semua").

| Pemeriksaan | Hasil |
|---|---|
| Dialog persis naskah (`cek_dialog_bab2.py`) | A3 18/18, A4 22/22, A5 18/18, A6 20/20 (termasuk baris SANG PENJAGA via `gema.call`), A7 19/19. **Total Bab 2: 131/131**, 0 baris script di luar naskah |
| `audit_path.py` | 0 masalah di file baru (temuan lama `Balairung/balairung.gd` tetap) |
| `audit_muat.gd` (Bab 1, 2, 3, Umum) | 104 file, gagal 0 |
| `cek_nama_ganda.py` (path node ganda di .tscn) | 3 scene Bab 2: tidak ada |
| `uji_transisi.gd`, `uji_transisi_bab1_bab2.gd` | lulus |
| `uji_transisi_bab2.gd` (baru) | lulus: hulu → kolam → sanctum, pemain ada di tiap scene |
| `uji_bab2_a12.gd` (disesuaikan: batas sementara dihapus) | 0 gagal |
| `uji_bab2_a3.gd` | 0 gagal: sunyi, mutan mengamati, arena tertutup, terjangan mendorong (tanpa HP), sisi mengeras → tertahan, punggung → goyah, jerat → lenyap, pindai, tujuan kolam |
| `uji_bab2_a45.gd` | 0 gagal: urutan salah → reset, urutan benar → kristal terbuka, Ruang Memori, Fragmen Memori I, gerbang; celah, penyapu, panel 1/2, jembatan bisa dipijak, 2 mutan dijerat, panel utama, lubang akses |
| `uji_bab2_a67.gd` (+ `-- lewati`, `-- lewati pindah`) | 0 gagal: lampu padam, akar menutup, serangan mendorong, tahan E simpul, Penjaga menutup simpul, fase 2, fase akhir, naik pijakan & struktur, simpul pusat → berlutut, pintu inti, A7 peta/memori/pesan sistem/jalur kereta, kartu BAB 2 SELESAI, tombol Lanjut ke Bab 3 → `city_ruins_level` |
| Render | `out/uji3`, `out/uji45`, `out/uji67` dicek (lihat pratinjau di paket) |
| Await memakai `(Engine.get_main_loop() as SceneTree)` | ya; tidak ada `get_tree().create_timer` di file baru |
| Scene ditulis generator teks | ya: `buat_tscn_bab2_hulu.py`, `buat_tscn_bab2_kolam.py`, `buat_tscn_bab2_sanctum.py` (`gen_bab2.py`) |

Perbaikan saat uji: siklus serangan Penjaga memakai nomor generasi (siklus lama berhenti saat dimulai ulang); Alya dilepas dari titik jaga
sebelum dipanggil (`jaga_di(null)`); tebasan pada mutan yang goyah diteruskan ke jerat; pemain dibuka kuncinya setelah Panel 2;
pijakan & struktur fase akhir digeser agar terjangkau lompatan biasa/ganda.
Perbaikan dari render: Alya dipindah ke dalam arena sebelum akar menutup (sebelumnya bisa terjepit di mulut koridor);
kamera pemain melebar & bergeser ke arah Penjaga selama bos agar Aksa dan Penjaga sama-sama terlihat (dipulihkan setelah Penjaga tenang).

Perbaikan setelah dicoba pengguna (2 Des malam): di Adegan 3 pemicu "hutan sunyi" (x 3800) ada di anak tangga, di luar dinding akar kiri (x 3858),
sehingga dinding menutup dengan Aksa & Alya tertinggal di luar arena (mentok). Kini Aksa berjalan ke x 3990 dan Alya ke titik jaganya sebelum dinding menutup.
`uji_bab2_a3.gd` sekarang berjalan seperti pemain (tombol dilepas begitu adegan mulai) dan mengecek posisi Aksa & Alya; uji ini gagal di kode lama dan lulus setelah perbaikan.

## Ukuran gerak yang dipakai (Bab 2)
- Lompatan biasa: puncak ±66 px → pijakan bertingkat **52 px** (64 px terlalu pas, gagal saat diuji).
- Celah 64 px: lompat sambil berlari (±96 px) atau lompat ganda; berjalan + lompat biasa (±58 px) tidak cukup.
- Lintasan bergerak 268 px: lompat ganda + lari + hindar maksimal ±200 px → tidak bisa dilewati sebelum simpul 1.

## Revisi: satu peta bersambung (keputusan tim 7 Des 2026)
Tiga scene lama (`bab2_hulu`, `bab2_kolam`, `bab2_sanctum`) digabung menjadi **`bab2_rimba.tscn`** (alat `alat_bantu/gabung_bab2.py`), tanpa layar gelap / pindah scene:
- **Hulu** (Adegan 1–3) tetap di x 0–5400.
- **WilayahKolam** (Adegan 4–5) digeser **x +5400**. Lantai lembah (y 736) naik ke lantai kolam (y 640) lewat satu undakan (`Sambungan/Tangga`, atas y 688). Kolam hiasan & `PemicuKolam` di ujung lembah dihapus; kamera Adegan 3 kini menyorot Kolam Memori yang sebenarnya.
- **WilayahSanctum** (Adegan 6–7) digeser **(+10170, +1000)**: tepat di bawah lubang akar kolam (x 10200–10300). Setelah Adegan 5, Aksa **jatuh lewat lubang** ke Sanctum (lantai y 1640); Alya menyusul. `Sambungan/DindingLubang` = dinding kiri lorong jatuh.
- Angka koordinat di script Adegan 4–7, `sang_penjaga.gd` (arena) dan `mutan_reflect.gd` (batas gerak) tetap ditulis dalam koordinat wilayah; script menambahkan geser wilayah (`_o()` di `bantu_adegan.gd`).
- `bab2_level.gd`: `peta_bersambung`, titik aman jurang dicari dari semua `TitikKembali` di ketinggian wilayah yang sama.
- Bab 1 → Bab 2 dan "Ulangi Bab 2" membuka `bab2_rimba.tscn`.
