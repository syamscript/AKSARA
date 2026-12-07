# SPEK Bab 2 Adegan 4: Kolam Memori (puzzle + sinematik, Fragmen Memori I)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (WilayahKolam, geser x +5400) (x 0–1800). Script `adegan4_kolam.gd` pada node `Adegan4`; pola aksara `simbol_aksara.gd` (@tool).
Skema yang disetujui: `Dokumen/skema_a4.png`. Gaya fragmen memori: **A · Ruang Memori di dunia** (ruang memori dibangun di scene, x 6000).

## Tata letak
| x | Bagian |
|---|---|
| 0–300 | masuk dari Lembah Spora (layar memudar dari hitam) |
| 400 | **relief** (prompt [R]): urutan aliran cahaya kanan → atas → kiri |
| 600–1100 | **kolam** di lingkaran pohon raksasa; permukaan menampilkan kilasan ruang putih, sosok berjalan, menara runtuh |
| 850 | **kristal memori** dikunci 3 akar besar |
| 540 / 850 (y 418) / 1160 | **3 simpul energi** (kiri / atas / kanan), masing-masing dengan ukiran aksara berbeda |
| 1660 | **gerbang akar** ke kawasan pemeliharaan (Adegan 5) |
| 6000+ | **Ruang Memori** (laboratorium purba: peta jaringan, ilmuwan, pintu besar, 7 lingkaran cahaya) |

## Alur
1. Aksa & Alya tiba di kolam; dialog naskah. Prompt naskah **"[R] Petunjuk    [E] Interaksi"**.
2. **[R]** membuka relief: tiga pola aksara dengan titik cahaya yang mengalir menunjukkan urutan. Relief bisa dibaca ulang.
3. Simpul dinyalakan **[E]** sesuai urutan. Urutan salah → semua simpul padam + bunyi salah; setelah 2× salah Nara memberi petunjuk.
4. Ketiga simpul aktif → akar mundur, kristal terbuka. Prompt **"[E] Interaksi"** di kristal.
5. Sentuh kristal → layar putih, suara hutan hilang, dengung lembut (nada diturunkan). Kamera ke **Ruang Memori**:
   laboratorium, ilmuwan di depan peta jaringan, alarm jauh, 3 baris SUARA MEMORI. Gambar terputus: pintu besar + 7 lingkaran cahaya, baris SUARA MEMORI ke-4.
6. Kembali ke kolam: Aksa terhuyung, Alya menahan lengannya. Nara berkedip dan menatap Aksa. Dialog naskah (termasuk salah ketik "tifak", dibiarkan sesuai aturan naskah).
7. Notifikasi naskah **"Fragmen Memori I diperoleh."**, catatan jurnal `bab2_fragmen_memori_1`, gerbang akar terbuka.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Kolam di lingkaran pohon raksasa, tidak memantulkan Aksa & Alya | pantulan diganti kilasan (sprite echo + proyeksi gedung) |
| ✅ | Kilasan ruangan putih, sosok berjalan, menara runtuh | 3 lapisan kilasan yang bergantian |
| ✅ | Tiga akar besar mengunci kristal memori | `Kunci` (3 akar Line2D) |
| ✅ | Tiga simpul energi, pola aksara berbeda | `simbol_aksara.gd` jenis 0/1/2 |
| ✅ | Prompt [R] Petunjuk dan [E] Interaksi | persis naskah |
| ✅ | Urutan sesuai aliran cahaya pada relief | relief menampilkan titik cahaya yang mengalir |
| ✅ | Ketiganya aktif → akar membuka kristal | akar mundur (`akar_tumbuh`) |
| ✅ | Cahaya memenuhi layar, suara hutan hilang, dengung mirip suara manusia | `_layar_putih`, `suasana_ke(0)`, dengung bernada rendah |
| ✅ | Laboratorium purba, peta jaringan, wajah tak terbaca, alarm jauh | Ruang Memori + gangguan cahaya di wajah + alarm |
| ✅ | Gambar terputus: pintu besar, tujuh lingkaran cahaya; suara lebih pelan | pintu + 7 lingkaran; baris ke-4 lebih pelan |
| ✅ | Aksa terhuyung, Alya menahan lengannya | animasi terhuyung, Alya mendekat |
| ✅ | Nara berkedip, menatap Aksa (bukan kristal) | kedip + hadap Aksa |
| ✅ | Aksa melepas kristal; Alya curiga | jeda & hadap |
| ✅ | "Fragmen Memori I diperoleh."; jalur ke kawasan pemeliharaan terbuka | spanduk persis naskah; gerbang akar terbuka |

**22/22 baris dialog Adegan 4 cocok persis dengan naskah.**

## Teks BUKAN dari naskah
- HUD: "Aktifkan tiga simpul energi (n/3)", "Telusuri kawasan pemeliharaan".
- Petunjuk Nara setelah 2× urutan salah: "Urutannya belum tepat. Baca reliefnya dengan R, lalu ikuti arah alirannya."

## Kredit & pengolahan gambar (tanpa AI)
- Relief: `bingkai_relief.png` (Bab 3, Tech Base Modules, Reactorcore, CC0). Simpul: `simpul_mati/nyala.png` (Tech Base Modules, CC0). Kristal: Hexagonal Gemstones (binarystep, CC0).
- Kilasan & Ruang Memori: `echo_1..4.png`, `proyeksi_gedung_1/3.png` (Bab 3: Warped City 2, ansimuz; Buildings, Kutejnikov; CC0), `panel_dinding.png`, `balok_plafon.png` (Bab 1, Tech Base Modules, CC0).
- **Digambar script** (bukan AI): pola aksara di simpul & relief (`simbol_aksara.gd`), peta jaringan, 7 lingkaran cahaya, layar putih.
- Bunyi: `resonance_note_3/5/7`, `resonance_wrong`, `resonance_puzzle_solved`, `resonance_activate`, `book_page_01` (relief), `wood_creak_01`, `glitch_01`, `amb_underground_hum_loop` (diturunkan nadanya = dengung), `error_02` (alarm jauh).

## Slot tim
- `simbol_aksara.gd` punya `tekstur_tim`: isi dengan gambar aksara buatan tim untuk menggantikan pola garis.
- Ilustrasi laboratorium purba khusus.

## Keputusan tim 6 Des 2026
- **Air kolam dihapus** (`Kolam/Air` & `Kolam/Permukaan` di `bab2_rimba.tscn` (WilayahKolam, geser x +5400)) karena tidak kontras dengan latar. Dialog naskah tetap persis.
- **Kristal memori baru**: Free Glowing Crystal (Frakassets, CC BY 4.0) diwarnai ulang biru-sian, 12 frame berpendar,
  berdiri di tanah (`Kolam/Kristal/Gambar`, AnimatedSprite2D). Saat simpul selesai kristal menyala lebih terang (tidak turun lagi).
- **Kamera mundur ke zoom 1,2** selama puzzle simbol (setelah dialog tepi kolam sampai kristal disentuh) supaya panel relief terlihat utuh.
