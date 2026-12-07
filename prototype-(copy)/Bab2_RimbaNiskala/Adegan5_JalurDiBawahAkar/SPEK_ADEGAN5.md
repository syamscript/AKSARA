# SPEK Bab 2 Adegan 5: Jalur di Bawah Akar (gameplay ↻, Kawasan Pemeliharaan)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (WilayahKolam, geser x +5400) (x 1800–4900). Script `adegan5_jalur.gd` pada node `Adegan5`.
Rintangan: `katup_akar.gd` (semburan uap berpola), `akar_penyapu.gd` (akar berayun). Musuh (keputusan tim 7 Des 2026): **Mutan Peludah Terbang** (`Umum_Bab2/mutan_peludah.gd`, node `Mutan1`) + **Mutan Penerjang** (`Umum_Bab2/mutan_penerjang.gd`, node `Mutan2`), diatur `Umum_Bab2/arena_reflect.gd` (perfect reflect). Jerat akar dihapus.
Skema yang disetujui: `Dokumen/skema_a5.png`.

↻ **Aksa tetap tanpa HP** (terkena = terdorong mundur & berkedip). Kedua mutan masing-masing **3 HP**, hanya berkurang oleh bola spora yang dipantulkan (keputusan tim 7 Des 2026).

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
| 3420–4380 | **ruang sempit**: kepompong di dinding (x 3590, 4230), pilar akar (x 3735, 4075; kini hiasan, tidak menghalangi), Peludah (x 3640, y 520), Penerjang (x 4240, lantai 640) |
| 4520 | **panel utama** (arsip pemeliharaan) |
| 4800 | **lubang akses** ke Sanctum Akar → `bab2_rimba.tscn` (WilayahSanctum) |

## Alur
1. Masuk lorong (setelah Adegan 4 selesai): 4 baris naskah.
2. Panel 1 [E]: Alya berjalan ke panel manual di sisi aman. 4 baris naskah.
3. Aksa melewati katup uap dengan mengamati pola cahaya, lalu Panel 2 [E]: jembatan berputar turun.
4. Kepompong di dinding pecah, 2 mutan muncul. 3 baris naskah. Alya berjaga di titik aman.
5. **Perfect reflect, giliran bergantian** (serangan tidak pernah bertabrakan): Peludah meludah (jalur udara) → bola selesai → Penerjang memberi tanda ("!" + garis lintasan, 0,75 dt) lalu menerjang (jalur tanah, [Shift] untuk lolos) → ulang.
   Tekan [Klik Kiri/K] di zona kuning bar ritme = PERFECT → bola tertahan, pilih arah: **[W]/[↑] ke Peludah, [A]/[D]/[←]/[→] ke Penerjang** (atau klik; 2 dt, habis = ke Peludah).
   Penerjang dengan sisa HP 1 **menghindar sekali** dari pantulan. HP terakhir Peludah **terlindung** selama Penerjang masih berdiri (Peludah satu-satunya sumber bola). HUD menghitung n/2.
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
| ✅↻ | Panel kedua aktif → kepompong terbuka, dua Mutan Adaptif | kepompong pecah, Peludah & Penerjang bangkit |
| ✅↻ | Ruang sempit; kombinasi variasi serangan & dodge | perfect reflect + menghindar terjangan; giliran udara/tanah bergantian |
| ✅ | Panel utama menampilkan arsip yang belum rusak seluruhnya | layar arsip + baris rusak |
| ✅ | Alya membaca angka & diagram, Nara menerjemahkan aksara | dialog naskah |
| ✅ | Alya menatap Aksa lalu mengangguk, tampak lebih tenang | hadap + anggukan |
| ✅ | Tujuan "Buka Akses Menuju Sanctum Akar" | persis naskah |

**18/18 baris dialog Adegan 5 cocok persis dengan naskah.**

## Teks BUKAN dari naskah
- HUD: "Turunkan jembatan pemeliharaan", "Aktifkan panel di sisi seberang", "Hadapi kedua organisme (n/2)", "Periksa panel utama".
- Prompt: "[Klik Kiri/K] tepat di zona kuning: pantulkan spora    [Shift] Menghindar".
- Label pilihan arah "↑ PELUDAH", "← → PENERJANG", "TERLINDUNG"; teks umpan balik "PERFECT!", "TERLALU CEPAT", "TERLAMBAT", "PERISAI BELUM PULIH", "DIHINDARI".

## Kredit & pengolahan gambar (tanpa AI)
- Panel: `panel_rimba.png`, `panel_dinding.png`, `panel_evakuasi_kanan.png`, `terminal_aktif/mati.png` (Tech Base Modules, Reactorcore, CC0).
- Jembatan & lantai logam: `balok_plafon.png` (Tech Base Modules, CC0). Pipa: `pipa_besar.png` (MegaBot Areas Pack 1, ansimuz, CC0).
- Akar penyapu, kepompong, pilar akar: Line2D bertekstur kulit akar (Nature Props, CC0) + kristal Hexagonal Gemstones.
- **Digambar script** (bukan AI): bar indikator habitat, semburan uap (partikel).
- Bunyi: `interact_02`, `resonance_charge_02`, `metal_clang_02`, `glass_break_02` (kepompong pecah), `wood_creak_01/02`.
- Mutan: Peludah = Floating Demon (locotegames, tanpa AI); Penerjang = Mushroom dari Monsters Creatures Fantasy (Luiz Melo, CC0); bingkai hanya disusun jadi strip (`alat_bantu/buat_mutan_reflect.py`).
- Bar ritme, panah pilihan, tanda terjangan, titik HP: digambar script (bukan aset).
- Bunyi reflect: `Combat/shield`, `Resonansi/resonance_note_5`, `Combat/enemy_shot_01` (ludah), `Combat/energy_hit_01`/`energy_hit_metal_02`, `Player/dash_02` (terjangan), `Player/hurt_01/02`, `UI/error_01`, `UI/select_01`.

## Slot tim
- Sprite katup uap & akar penyapu khusus; sprite kepompong.

## Keputusan tim 6 Des 2026
- **Alya ikut menyeberang jembatan** setelah Panel 2 (sebelumnya tertinggal di panel manual, di luar layar saat dialog "Dua lagi!").
  Ia berjalan ke ujung jembatan (x ±3270) sebelum kepompong terbuka; bila tersangkut, dipindah ke sana.
- **Penanda pembicara di luar layar** (`Umum/Dialog/gelembung.gd`, berlaku untuk semua bab): bila tokoh yang bicara di luar layar,
  gelembung ditahan di tepi layar dan panah kecil berwarna nama tokoh menunjuk ke arahnya.
- **Kamera mundur ke zoom 1,2** dari masuk lorong pemeliharaan sampai kedua mutan dijerat (panel, katup & jembatan terlihat utuh).
- ~~Dua mutan = serigala kristal~~ → diganti 7 Des 2026 (di bawah). Tombol pantul tetap Gelombang Resonansi.

## Keputusan tim 7 Des 2026: Mutan Peludah & Mutan Penerjang (perfect reflect)
- Pengganti serigala kristal + jerat akar. Prototipe disetujui: penanda **C · bar ritme** + **pilihan arah setelah perfect**.
- Mutan Peludah Terbang (kanan atas): melayang di luar jangkauan pukul, menembakkan bola spora. Mutan Penerjang (kanan bawah):
  menerjang di tanah; dengan sisa HP 1 dari 3 bisa menghindar sekali.
- Anti-spam (`arena_reflect.gd`): celah 0,18 dt; tekan di luar celah = pulih 0,55 dt; tekan lagi saat pulih +0,25 dt.
- Pilar akar tidak lagi menghalangi (collision dimatikan) agar terjangan & pantulan punya ruang.
- Uji: `alat_bantu/uji_reflect.gd` (9/9 OK: spam tetap terkena, tanda terjangan, pilihan arah, penerjang menghindar saat HP 1, kedua mutan tumbang, HUD 2/2).

## Fragmen arsip (tambahan, BUKAN dari naskah)
- `FragmenPemeliharaan` x 2860, y 860 (awal jalur bawah, sebelum katup 1): "FRAGMEN ARSIP: Log Pemeliharaan Jalur Bawah", ikon lampu orb (`fragmen_3.png`), `bab = "bab2"`. Isinya sekaligus petunjuk pola katup.
