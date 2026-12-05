# SPEK Prolog Adegan 5: Ruang Artefak (gameplay, Sayap Artefak, Saranjana 3187)

Scene: `Bab0_Prolog/prolog_saranjana.tscn` (x 4032–5376, plafon y 256), script `adegan5_artefak.gd` pada node `Adegan5`.
Mekanik (naskah): puzzle aliran energi dengan Resonansi, petunjuk [R]; Nara bergabung.

## Alur
1. Pintu Sayap Artefak terbuka saat Aksa datang dari koridor. Rak pecah, benda kuno berserakan, setengah lampu menyala.
   Kotak kaca di tengah (x 4520) berisi kristal terbungkus kain; dua simpul panelnya padam. Prompt "[E] Interaksi" (naskah).
2. [E] kotak kaca: AKSA "Dua simpul padam…" → aksara emas di lengan, arus berpindah: simpul 1 lalu 2 menyala.
   Ruangan bergetar, kristal berdenyut seirama detak jantung, kaca retak. AKSA "Kau... mengenaliku?"
3. Cahaya memadat menjadi **NARA** (bola cahaya Nara yang sama dengan bab lain; sosok perempuan holografis = slot tim).
   NARA / AKSA ×9 (persis naskah). Aksa mengambil kristal: spanduk **"Kristal Inti diperoleh."** (naskah). Nara mengikuti Aksa.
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
| ✅ | Rak pecah, benda kuno, setengah lampu menyala, kotak kaca + kristal terbungkus kain | ✅ |
| ✅ | Panel padam (dua simpul mati), [E] Interaksi | ✅ |
| ✅ | AKSA, aksara emas menjalar, simpul menyala satu lalu dua | ✅ |
| ✅ | Ruangan bergetar, kristal berdenyut, kaca retak, AKSA | ✅ |
| ➖ | Sosok perempuan holografis dengan aksara melayang | bola Nara + kilat cahaya; sosok holografis menunggu gambar tim |
| ✅ | NARA / AKSA (persis naskah) | ✅ (arahan "suara terputus-putus", "pelan" tidak ditampilkan) |
| ✅ | "Kristal Inti diperoleh.", pintu terkunci 3 simpul, [R] Petunjuk, NARA / AKSA / NARA | ✅ |
| ✅ | Pemain menyelesaikan puzzle tiga simpul; pintu terbuka, cahaya pucat masuk | ✅ |

## Teks BUKAN dari naskah
- HUD: "Periksa kotak kaca di tengah ruangan", "Alirkan arus ke tiga simpul (n/3)", "Menuju Dek Tambat-9". Label bar "ARUS".
- Nara: "Simpul ini butuh arus. Ambil dulu dari sel cadangan, Aksa.", "Arusnya memudar. Ambil lagi dari sel cadangan."
- Petunjuk objek (sistem petunjuk Nara): kotak kaca, sel cadangan, simpul.

## Gambar
Rak (lemari kaca Bab 3), props City Ruins, simpul (Bab 1 Adegan 5), kristal (fragmen arsip), pipa (Bab 3).
Digambar script: kotak kaca & retak, kain, sel cadangan, jalur energi, bar arus, aksara emas di lengan.
