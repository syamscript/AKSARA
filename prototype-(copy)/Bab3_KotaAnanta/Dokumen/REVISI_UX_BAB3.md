# Revisi UX Bab 3 (dari hasil main-uji)

Ringkasan 13 catatan main-uji dan perbaikannya.

| # | Catatan main-uji | Perbaikan | File |
|---|---|---|---|
| 1 | Aksa seperti terseret/terdorong saat berjalan | Kecepatan animasi lari diselaraskan (speed_scale 1.6). Di sinematik, jalan otomatis memakai animasi `walk_R` dan durasinya dihitung dari jarak, bukan waktu tetap | `Script/player.gd`, `adegan1_gerbang.gd`, `adegan6_7_pusat_arsip.gd` |
| 2 | Lorong bawah tanah di awal tidak ada fungsinya, latar tembus saat bergerak | Lapisan latar depan (ForegroundParallax) memudar saat Aksa di dalam ruangan. Lorong diberi fragmen arsip | `CityRuins/Scripts/latar_depan_interior.gd`, `FragmenArsip/` |
| 3 | Alya tidak ikut ke lorong, tidak ikut turun, tidak bisa melompat | Alya bisa melompat dan lompat ganda (saat Aksa lebih tinggi atau terhalang dinding), ikut turun, dan kalau tersangkut lebih dari 1,4 detik atau tertinggal lebih dari 420 px ia menyusul (memudar lalu muncul di belakang Aksa). Slot animasi `lompat` untuk sprite tim | `Umum/Alya/alya_pendamping.gd` |
| 4 | Ruang kotak di bawah jalan tidak ada fungsi | Diberi fragmen arsip "GAMBAR ANAK-ANAK" | `FragmenArsip/fragmen_kota.tscn` |
| 5 | Tangga di gedung untuk apa, Alya berputar-putar | Tangga = jalur ke atap (fragmen "PENGUMUMAN DISTRIK HUNIAN"). Ada tanda arah naik (panel evakuasi menyala). Alya tidak lagi bolak-balik (zona diam 14 px + menyusul saat tersangkut) | `Scene/city_ruins_level.tscn` (PenandaJalur), `alya_pendamping.gd` |
| 6 | Ruang di atas (aktifkan 3 monumen) itu apa | Tiap terminal Adegan 3 diberi suar cahaya cyan yang berdenyut setelah Nara menjelaskan, lalu menjadi emas saat aktif, supaya jelas ada 3 simpul yang harus dinyalakan. Teras tertinggi diberi fragmen | `adegan3_alun_alun.gd` |
| 7 | Area bawah tanah dengan 3 penjaga terasa aneh | Kabut dikurangi (dulu terlalu tebal karena alpha tertimpa script). Pipa dinding diredupkan. Tulisan Label diganti panel tanda evakuasi. Jangkauan pandang mutan terlihat sebagai kerucut merah tipis. Tata letak lantai bawah dirapikan | `adegan4_kanal.tscn` (generator), `mutan_kota.gd` |
| 8 | Setelah melewati 3 penjaga mereka tiba-tiba hilang; ingin variasi tantangan | **Pancing dengan Resonansi:** setelah zona aman, Nara menyarankan panel alarm kanal. **E** di panel = sirene di sisi kiri berbunyi; kamera memperlihatkan mutan menoleh, berjalan ke arah suara, lalu hilang di kabut. Mutan masih bisa melihat Aksa sampai alarm dibunyikan | `adegan4_kanal.gd`, `mutan_kota.gd` |
| 9 | Ujung Adegan 4: ada prompt E tapi tidak ada pintu | Pintu blast terlihat jelas (kusen + daun + bukaan gelap), kusen menyala hijau saat aktif, daun naik saat masuk | `adegan4_kanal.tscn`, `Umum/Pintu/pintu_geser.gd` |
| 10 | Tidak ada animasi lompat dari diam dan lompat ganda | Di udara dipakai pose langkah yang ditahan (naik/turun), lompat ganda diberi efek memipih. Catatan: animasi `jump` di `player.tscn` berisi karakter template (bukan Aksa), jadi tidak dipakai. Kalau tim menambah `jump_R`/`jump_L` untuk Aksa, otomatis dipakai | `Script/player.gd` |
| 11 | Saat pintu terbuka (pusat arsip dll.) terlihat dinding di belakangnya | Semua pintu diberi bukaan gelap. Daun pintu naik **ke dalam** kusen (dipotong), tidak lagi keluar dari bingkai. Pintu masuk menara & pusat arsip tampil tertutup | `menara_distribusi.tscn`, `pusat_arsip.tscn`, `pintu_geser.gd` |
| 12 | Aksa bisa bergerak saat percakapan | Percakapan 2 baris atau lebih mengunci gerak Aksa sampai selesai. Komentar 1 baris tidak mengunci | `Umum/Dialog/percakapan.gd`, `Script/player.gd` (`terkunci`) |
| 13 | Kotak "ARSIP IDENTITAS — PROTOKOL AWAL" aneh | Penyebab: panel terlalu ke kanan sehingga terpotong layar. Dirancang ulang jadi panel holografis rapi (bilah judul, kisi, ruang, posisi Aksa, sektor bergembok). Label muncul setelah gembok terbuka | `pusat_arsip.tscn`, `adegan6_7_pusat_arsip.gd` |

## Teks baru yang BUKAN dari naskah
- Adegan 4: tujuan dan kalimat Nara tentang panel alarm, petunjuk panel (lihat `SPEK_ADEGAN4.md`).
- Fragmen arsip: semua judul dan isi (lihat `FragmenArsip/SPEK_FRAGMEN.md`).
- Pusat Arsip: judul panel "PETA ARSIP TERDALAM".

## Aset gambar baru
Hanya `Umum/Arsip/Gambar/fragmen.png` (Hexagonal Gemstones, binarystep, CC0). Lainnya memakai aset CC0 yang sudah ada di proyek. Bentuk sederhana yang digambar script: kerucut pandang mutan, bukaan gelap pintu, panel peta arsip.

# Revisi UX tahap 2 (main-uji kedua)

| # | Catatan main-uji | Perbaikan | File |
|---|---|---|---|
| 1 | Alya tidak kelihatan dan Nara kadang tertutup objek | Alya (z 21) dan Nara (z 22) kini digambar di atas semua dekor, termasuk lapisan latar depan (z 20). Override z lama di instance Menara & Pusat Arsip dihapus | `Umum/Alya/alya_pendamping.tscn`, `Umum/Nara/nara.tscn`, `menara_distribusi.tscn`, `pusat_arsip.tscn` |
| 2 | Saat Aksa bolak-balik, Alya melompat ke belakang Aksa | Penyebab: Alya bertabrakan dengan badan Aksa lalu menganggapnya dinding. Sekarang Alya tidak bertabrakan dengan Aksa, dan selama Aksa masih dalam 95 px ia tetap di sisinya sendiri (tidak berpindah sisi) | `Umum/Alya/alya_pendamping.gd` |
| 3 | Bagian turunan & pipa raksasa di Adegan 4 aneh, minta skema baru | Skema A: kanal dua tingkat. Titian atas + lantai bawah, lampu sorot + kotak sekring, reruntuhan yang memaksa turun, peti untuk bersembunyi, tangga girder untuk naik, titik simpan per bagian. Panel alarm tetap jadi penutup | `Scene/city_ruins_level.tscn` (ubin kolom 266–297), `adegan4_kanal.gd/.tscn`, `SPEK_ADEGAN4.md` |
| 4 | Saat pusat arsip diaktifkan kurang menarik, cari aset lain | Pemandangan jendela Adegan 5 dibuat ulang: kota tiga lapis (City Scrollable Background, Quantiset, CC0), menara kristal bersinar, lampu kota menyala bergelombang, gerbang Pusat Arsip (Tech Base Modules) terbuka dengan cahaya emas | `menara_distribusi.tscn`, `adegan5_menara.gd`, `Adegan5.../Gambar/kota_*.png` |
| 5 | Saat misi di atas dan Alya di bawah, kamera sebaiknya diperbesar | Kamera rombongan: kalau Alya terpisah lantai/jauh, kamera Aksa menjauh (zoom out sampai 0,6× zoom asli) dan bergeser ke tengah keduanya, lalu kembali normal saat mereka berdekatan. Tidak aktif saat sinematik | `Umum/Alya/alya_pendamping.gd` |

Teks baru BUKAN dari naskah (tahap 2): kalimat Nara tentang titian/lampu/peti, petunjuk kotak sekring, tujuan "Turun dan periksa terminal evakuasi" (lihat `SPEK_ADEGAN4.md`).

Aset gambar baru (tahap 2): `Adegan5_SimpulYangTerputus/Gambar/kota_jauh.png`, `kota_tengah.png`, `kota_dekat.png` (Quantiset, CC0, dipotong & diperkecil script). Lainnya memakai aset CC0 yang sudah ada di proyek.

**Revisi fragmen (3 per bab):** fragmen ruang gerbang, ruang bawah jalan ("GAMBAR ANAK-ANAK"), atap gedung hunian, dan teras alun-alun dihapus; catatan pintu unit 07 menjadi CATATAN jurnal (tidak dihitung). Fragmen Bab 3 sekarang: lorong kanal, menara distribusi, pusat arsip. Lihat `Umum/Arsip/SPEK_FRAGMEN_PER_BAB.md`.
