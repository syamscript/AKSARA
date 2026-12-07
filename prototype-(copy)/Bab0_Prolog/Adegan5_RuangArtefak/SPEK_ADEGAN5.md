# SPEK Prolog Adegan 5: Ruang Artefak (gameplay, Sayap Artefak, Saranjana 3187)

Scene: `Bab0_Prolog/prolog_saranjana.tscn` (x 4032–5376, plafon y 256), script `adegan5_artefak.gd` pada node `Adegan5`.
Mekanik (naskah): puzzle aliran energi dengan Resonansi, petunjuk [R]; Nara bergabung.

## Alur
1. Pintu Sayap Artefak terbuka saat Aksa datang dari koridor. Rak pecah, benda kuno berserakan, setengah lampu menyala.
   Kotak kaca di tengah (x 4520) berisi **Nara yang tertidur** (bola Nara redup melayang naik-turun pelan; keputusan tim, menggantikan kristal & kain pembungkus); dua simpul panelnya padam. Prompt "[E] Interaksi" (naskah).
2. [E] kotak kaca: AKSA "Dua simpul padam…" → aksara emas di lengan, arus berpindah: simpul 1 lalu 2 menyala.
   Ruangan bergetar, bola Nara berdenyut seirama detak jantung dan makin terang, kaca retak. AKSA "Kau... mengenaliku?"
3. Bola yang tertidur itu terbangun dan terangkat menjadi **NARA** (bola cahaya yang sama dengan bab lain; sosok perempuan holografis = slot tim).
   NARA / AKSA ×9 (persis naskah). Nara keluar dari kotak: spanduk **"Nara bergabung."** (naskah: "Kristal Inti diperoleh.", diganti keputusan tim). Nara mengikuti Aksa.
4. Pintu Dek Tambat-9 terkunci (tiga simpul mati). Prompt **"[R] Petunjuk"** (naskah). NARA / AKSA / NARA (persis naskah).
5. **Puzzle tiga simpul** — "pindahkan arusnya satu per satu":
   - [E] di **sel cadangan** (kiri, x 4220) → Aksa membawa arus (aksara emas di lengan + bar "ARUS" 15 dt).
   - [E] di simpul yang belum menyala → simpul menyala. Simpul: **lantai** (x 4760), **konduit bawah** (x 4928, y 544),
     **konduit atas** (x 5120, y 448). Konduit dicapai dengan lompat ganda.
   - Arus habis sebelum sampai = arus memudar (Nara: "Arusnya memudar…"). [E] di simpul tanpa arus = Nara memberi petunjuk. Tanpa HP.
   - [R] menyorot jalur energi yang masih hidup dari sel cadangan ke simpul yang belum menyala (4 dt).
6. Tiga simpul menyala: pintu terbuka, cahaya pucat dari luar masuk. HUD "Menuju Dek Tambat-9".

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅↻ | Rak pecah, benda kuno, setengah lampu menyala, kotak kaca + kristal terbungkus kain | kristal & kain diganti Nara yang tertidur (keputusan tim) |
| ✅ | Panel padam (dua simpul mati), [E] Interaksi | ✅ |
| ✅ | AKSA, aksara emas menjalar, simpul menyala satu lalu dua | ✅ |
| ✅ | Ruangan bergetar, kristal berdenyut, kaca retak, AKSA | ✅ |
| ➖ | Sosok perempuan holografis dengan aksara melayang | bola Nara + kilat cahaya; sosok holografis menunggu gambar tim |
| ✅ | NARA / AKSA (persis naskah) | ✅ (arahan "suara terputus-putus", "pelan" tidak ditampilkan) |
| ✅↻ | "Kristal Inti diperoleh.", pintu terkunci 3 simpul, [R] Petunjuk, NARA / AKSA / NARA | spanduk jadi "Nara bergabung." (keputusan tim); sisanya ✅ |
| ✅ | Pemain menyelesaikan puzzle tiga simpul; pintu terbuka, cahaya pucat masuk | ✅ |

## Teks BUKAN dari naskah
- HUD: "Periksa kotak kaca di tengah ruangan", "Alirkan arus ke tiga simpul (n/3)", "Menuju Dek Tambat-9". Label bar "ARUS".
- Nara: "Simpul ini butuh arus. Ambil dulu dari sel cadangan, Aksa.", "Arusnya memudar. Ambil lagi dari sel cadangan."
- Petunjuk objek (sistem petunjuk Nara): kotak kaca, sel cadangan, simpul.

## Gambar
Rak (lemari kaca Bab 3), props City Ruins, simpul (Bab 1 Adegan 5), Nara tertidur (`Umum/Nara/Gambar/nara_bola.png`), pipa (Bab 3).
Aset CC0 Ruang Artefak (`Bab0_Prolog/Adegan5_RuangArtefak/Gambar/`):
- `sel_cadangan.png`, `sel_cadangan_energi.png` (Foozle Sci-Fi Labs `barrier_idle`, diwarnai amber),
- `kotak_kaca_tabung.png` (Foozle Sci-Fi Labs `full decor tiles`, cairan dibersihkan jadi kaca transparan + `kotak_kaca_retak.png`),
- `pipa_h.png`, `pipa_v.png`, `pipa_siku.png` (16x16 Pipe Tileset oleh ARoachIFoundOnMyPillow) untuk konduit dinding (`KonduitDinding`) dan sorot jalur `[R]` (`Jalur`).
Digambar script: bar arus, aksara emas di lengan.

## Keputusan tim 6 Des 2026 (mengubah naskah)
- Kristal di kotak kaca diganti **Nara yang tertidur**: bola Nara redup melayang, naik-turun pelan (kain pembungkus dihapus). Saat simpul menyala ia berdenyut,
  makin terang, kaca retak, lalu bola itu sendiri terangkat menjadi Nara (tidak ada kristal terpisah yang diambil).
- Spanduk naskah "Kristal Inti diperoleh." diganti **"Nara bergabung."** Dialog NARA / AKSA tetap persis naskah.
