# SPEK Bab 2 Adegan 5: Jalur di Bawah Akar (gameplay ↻, Kawasan Pemeliharaan)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (WilayahKolam, geser x +5400) (x 1800–4900). Script `adegan5_jalur.gd` pada node `Adegan5`.
Rintangan: `katup_akar.gd` (semburan uap berpola), `akar_penyapu.gd` (akar berayun). Musuh: `Umum_Bab2/mutan_adaptif.gd` ×2 + `jerat_akar.gd` ×2.
Skema yang disetujui: `Dokumen/skema_a5.png`.

↻ **Tanpa pertarungan**: dua Mutan Adaptif diselesaikan dengan cara yang sama seperti Adegan 3 (silau, ganti sisi, punggung, jerat). Tidak ada HP.

## Tata letak
| x | Bagian |
|---|---|
| 1720–2000 | lorong pemeliharaan: dinding logam ditembus batang pohon; panel indikator habitat (x 1880) berubah terlalu cepat |
| 2000–2090, 2400–2520 | **2 celah lantai** (jatuh = kembali ke titik aman); **akar penyapu** dari plafon di x 2250 (sudut 0,6, periode 2,6 dt), hindar (Shift) menembus |
| 2600 | **Panel Resonansi 1** |
| 2730 | **panel manual** (dioperasikan Alya dari area aman) |
| 2800–3300 | **jalur bawah** (lantai y 860) dengan **2 katup uap** (x 2980, 3150; nyala 1,4 dt / padam 1,6 dt); naik lewat 4 pijakan akar (x 3228–3300) ke seberang |
| 3300 | **jembatan** pemeliharaan (berdiri tegak, berputar turun menutup 2800–3300 setelah Panel 2) |
| 3380 | **Panel Resonansi 2** |
| 3420–4380 | **ruang sempit**: kepompong di dinding (x 3590, 4230), jerat (x 3500, 4160), pilar akar (x 3735, 4075), mutan (x 3600, 4240) |
| 4520 | **panel utama** (arsip pemeliharaan) |
| 4800 | **lubang akses** ke Sanctum Akar → `bab2_rimba.tscn` (WilayahSanctum) |

## Alur
1. Masuk lorong (setelah Adegan 4 selesai): 4 baris naskah.
2. Panel 1 [E]: Alya berjalan ke panel manual di sisi aman. 4 baris naskah.
3. Aksa melewati katup uap dengan mengamati pola cahaya, lalu Panel 2 [E]: jembatan berputar turun.
4. Kepompong di dinding pecah, 2 mutan muncul. 3 baris naskah. Alya berjaga di titik aman.
5. Kedua mutan diarahkan ke jerat (ruang sempit, pilar akar ikut menjadi "dinding" bagi mutan). HUD menghitung n/2.
6. Panel utama: 7 baris naskah (Alya membaca angka & diagram, Nara menerjemahkan aksara). Alya mengangguk.
7. Tujuan naskah **"Buka Akses Menuju Sanctum Akar"**; penutup lubang terbuka; masuk → Sanctum.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Lorong pemeliharaan di antara akar raksasa; dinding logam ditembus batang pohon | panel dinding + batang/akar menembus |
| ✅ | Panel lama menampilkan indikator habitat; beberapa berubah terlalu cepat | 3 bar indikator, satu berubah cepat |
| ✅ | Melompati celah lantai, menghindari akar bergerak | celah + akar penyapu |
| ✅ | Dua panel Resonansi menurunkan jembatan | Panel 1 + Panel 2 → jembatan berputar turun |
| ✅ | Alya di area aman, mengoperasikan panel manual dari sisi lain | `pergi_ke` panel manual, `jaga_di` titik aman |
| ✅ | Menyeberang setelah mengamati pola cahaya | katup uap berpola nyala/padam |
| ✅ | Panel kedua aktif → kepompong terbuka, dua Mutan Adaptif | kepompong pecah, 2 mutan bangkit |
| ✅↻ | Ruang sempit; kombinasi variasi serangan & dodge | sistem silau/pola + jerat, tanpa HP |
| ✅ | Panel utama menampilkan arsip yang belum rusak seluruhnya | layar arsip + baris rusak |
| ✅ | Alya membaca angka & diagram, Nara menerjemahkan aksara | dialog naskah |
| ✅ | Alya menatap Aksa lalu mengangguk, tampak lebih tenang | hadap + anggukan |
| ✅ | Tujuan "Buka Akses Menuju Sanctum Akar" | persis naskah |

**18/18 baris dialog Adegan 5 cocok persis dengan naskah.**

## Teks BUKAN dari naskah
- HUD: "Turunkan jembatan pemeliharaan", "Aktifkan panel di sisi seberang", "Hadapi kedua organisme (n/2)", "Periksa panel utama".

## Kredit & pengolahan gambar (tanpa AI)
- Panel: `panel_rimba.png`, `panel_dinding.png`, `panel_evakuasi_kanan.png`, `terminal_aktif/mati.png` (Tech Base Modules, Reactorcore, CC0).
- Jembatan & lantai logam: `balok_plafon.png` (Tech Base Modules, CC0). Pipa: `pipa_besar.png` (MegaBot Areas Pack 1, ansimuz, CC0).
- Akar penyapu, kepompong, pilar akar: Line2D bertekstur kulit akar (Nature Props, CC0) + kristal Hexagonal Gemstones.
- **Digambar script** (bukan AI): bar indikator habitat, semburan uap (partikel).
- Bunyi: `interact_02`, `resonance_charge_02`, `metal_clang_02`, `glass_break_02` (kepompong pecah), `wood_creak_01/02`; bunyi mutan & jerat seperti Adegan 3.

## Slot tim
- Sprite katup uap & akar penyapu khusus; sprite kepompong.

## Keputusan tim 6 Des 2026
- **Alya ikut menyeberang jembatan** setelah Panel 2 (sebelumnya tertinggal di panel manual, di luar layar saat dialog "Dua lagi!").
  Ia berjalan ke ujung jembatan (x ±3270) sebelum kepompong terbuka; bila tersangkut, dipindah ke sana.
- **Penanda pembicara di luar layar** (`Umum/Dialog/gelembung.gd`, berlaku untuk semua bab): bila tokoh yang bicara di luar layar,
  gelembung ditahan di tepi layar dan panah kecil berwarna nama tokoh menunjuk ke arahnya.
- **Kamera mundur ke zoom 1,2** dari masuk lorong pemeliharaan sampai kedua mutan dijerat (panel, katup & jembatan terlihat utuh).
- Dua mutan = serigala kristal & Gelombang Resonansi (lihat `SPEK_ADEGAN3.md`).

## Fragmen arsip (tambahan, BUKAN dari naskah)
- `FragmenPemeliharaan` x 2860, y 860 (awal jalur bawah, sebelum katup 1): "FRAGMEN ARSIP: Log Pemeliharaan Jalur Bawah", ikon lampu orb (`fragmen_3.png`), `bab = "bab2"`. Isinya sekaligus petunjuk pola katup.
