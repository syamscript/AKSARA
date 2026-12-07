# SPEK Bab 2 Adegan 2: Jejak yang Berubah (gameplay, Jalur Bioluminesen)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (Hulu) (x 1150–3880), script `adegan2_jejak.gd` pada node `Adegan2`.
Node level: `Simpang` (terowongan, tangga, panel, simpul, lintasan, jembatan, aliran, terminal, pemicu), `Tanah` (G1–G3, U1–U3).
Naskah: `STORYLINE_BAB2_RIMBA_NISKALA.md` Adegan 2. Denah: `Dokumen/denah_1_hulu.png` (disetujui pengguna).

## Tata letak (lantai y 640, jalur atas y 448)
| x | Bagian |
|---|---|
| 1500–1564 | **jalur runtuh** (celah 64 px): lompat sambil berlari atau lompat ganda. Jatuh = kembali ke x 1460 (tanpa HP) |
| 1660–1760 | **terowongan "jalur kiri"** (latar): mulut terowongan bercahaya di bawah lengkung akar; tertutup akar saat persimpangan |
| 1862 | **panel akar** di pangkal akar (Resonansi, `[E]`) |
| 1906–2012 | **tangga akar**: 3 pijakan satu arah (y 588 / 536 / 484, selisih 52 px = lompatan biasa), tumbuh dari dinding |
| 2010–2300 | jalur atas U1, **simpul 1** (x 2230). Di bawah jalur atas: jurang (jatuh = kembali ke titik aman jalur atas) |
| 2296–2564 | **lintasan akar yang bergerak**: memanjang–memendek 30–60 % (tidak bisa diseberangi, juga dengan lompat ganda) |
| 2560–2780 | jalur atas U2, **simpul 2** (x 2690) |
| 2776–3044 | **jembatan akar** di atas jurang, terbentuk setelah simpul 2 |
| 3040–3440 | jalur atas U3, **terminal tua berlumut** (x 3210) |
| 3440–3880 | turun ke lantai 640, lalu ke Lembah Spora (Adegan 3, lantai y 736). Batas sementara batch 1 sudah dihapus |
Lonceng rendah: `gong_ageng.wav` diperlambat (0,62×) tiap 6,5 dt dari arah Lembah Spora (AudioStreamPlayer2D x 4200, makin dekat makin jelas).

## Alur
1. Menyusuri jembatan akar alami; jalur runtuh dilompati.
2. **Persimpangan** (pemicu x 1830): bilah sinematik, akar menutup terowongan di kiri (2,4 dt, cahaya di dalamnya padam),
   lalu 3 pijakan akar tumbuh dari dinding. ALYA / AKSA / ALYA / NARA. Alya berjaga di dekat panel. Prompt naskah **"[E] Interaksi"**.
3. **Puzzle Resonansi**: E di panel → inti panel menyala, garis aliran merambat dari panel ke simpul 1 (titik cahaya menunjukkan arah).
   - Simpul 1 `[E]` → arus dialihkan: **lintasan berhenti bergerak** dan memanjang penuh; aliran berlanjut ke simpul 2.
   - Simpul 2 `[E]` → **akar menahan posisi dan membentuk jembatan** di atas jurang. Bunyi puzzle selesai.
   Tanpa batas waktu (berbeda dengan Bab 1 A5). HUD: "Alirkan Resonansi ke dua simpul (n/2)".
4. AKSA / NARA / ALYA / AKSA → Alya menoleh ke Aksa, berjalan mendekat → ALYA. Tujuan kembali "Capai Menara Pemeliharaan".
5. **Terminal** (prompt **"[E] Arsip"**): Resonansi menghidupkan layar (terminal mati → aktif), log catatan 018 diketik.
   Tercatat sebagai **FRAGMEN ARSIP bab2 n/3** (jurnal J). NARA / AKSA / NARA / ALYA → Nara berkedip (diam lebih lama),
   baris rusak **"AKTIVITAS PENJAGA — STATUS: TIDAK STABIL"** berkedip merah, layar padam → AKSA / NARA.
6. Tujuan **"Temukan sumber aktivitas di Lembah Spora"**; turun lewat platform akar & celah batu.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Menyusuri akar besar yang membentuk jembatan alami | jalur tanah berumput & jalur atas di atas jurang dengan akar menggantung |
| ✅ | Beberapa bagian jalur runtuh; tanaman merambat menutup celah | celah 64 px; sulur/akar di tepi |
| ✅ | Bunyi seperti lonceng rendah setiap beberapa detik, di kejauhan | `gong_ageng.wav` 0,62×, tiap 6,5 dt, sumber posisional di arah Lembah Spora |
| ✅ | Jalur yang tadi terbuka perlahan tertutup akar | terowongan di kiri persimpangan tertutup akar (`akar_tumbuh.gd`) |
| ✅ | Jalur lain tumbuh dari dinding membentuk tangga ke platform lebih tinggi | 3 pijakan akar tumbuh dari dinding |
| ✅ | ALYA / AKSA / ALYA / NARA | persis naskah |
| ✅ | Prompt [E] Interaksi | teks prompt persis naskah |
| ✅ | Resonansi pada panel akar, aliran energi mengikuti jalur bercahaya ke dua simpul | panel + garis aliran + 2 simpul berurutan |
| ✅ | Akar menahan posisi dan membentuk jembatan | lintasan berhenti (simpul 1) + jembatan terbentuk (simpul 2) |
| ✅ | AKSA / NARA / ALYA / AKSA | persis naskah |
| ✅ | Alya menoleh kepada Aksa, tidak membantah, hanya berjalan mendekat | Alya menghadap Aksa, jeda, berjalan ke sisinya |
| ✅ | ALYA | persis naskah |
| ✅ | Terminal tua terselubung lumut, prompt [E] Arsip | terminal Tech Base + lumut + sulur; prompt E + label "Arsip" |
| ✅ | Resonansi Aksa menghidupkan layar dengan beberapa baris catatan | gelang berkedip, layar aktif, log diketik |
| ✅ | NARA (catatan 018) / AKSA / NARA / ALYA | persis naskah |
| ✅ | Nara diam lebih lama; baris rusak berkedip; layar padam | Nara berkedip 1,4 dt; baris merah berkedip 8×; layar mati |
| ✅ | AKSA / NARA | persis naskah |
| ✅ | Tujuan "Temukan sumber aktivitas di Lembah Spora" | ✅ |
| ✅ | Melanjutkan melewati platform akar dan celah bebatuan | turunan 2 anak tangga tanah ke lantai 640, lalu ke Lembah Spora (Adegan 3) |

**18/18 baris dialog Adegan 2 cocok persis dengan naskah** (dicek otomatis `alat_bantu/cek_dialog_bab2.py`).

## Teks BUKAN dari naskah
- HUD: "Alirkan Resonansi ke dua simpul (n/2)".
- Petunjuk layar: "Ikuti jalur bercahaya: sentuh simpul dengan [E]".
- Petunjuk Nara bila Aksa diam lama di dekat panel/terminal: "Simpul di pangkal akar itu." / "Dekati panel akar lalu tekan E." /
  "Ada terminal tua di bawah lumut itu." / "Dekati terminal lalu tekan E."
- Judul fragmen jurnal "ARSIP PEMELIHARAAN: Catatan 018" dan baris "ARSIP PEMELIHARAAN · CATATAN 018" di layar terminal
  (isi catatannya persis naskah). Catatan "FRAGMEN ARSIP n/3 [J] Jurnal" (Bab 2 punya 3 fragmen: Catatan 018 + 2 fragmen ikon, lihat `Umum/Arsip/SPEK_FRAGMEN_PER_BAB.md`).

## Kredit & pengolahan gambar (tanpa AI)
- Terminal: `Bab3_.../GedungHunian/terminal_mati.png` / `terminal_aktif.png` (Tech Base Modules, Reactorcore, CC0) + lumut & sulur.
- Panel akar & simpul: `panel_rimba.png`, `simpul_mati/nyala.png` dari Bab 1 A5 (Tech Base Modules, CC0) dililit akar Line2D.
- Tangga, lintasan, jembatan, penutup terowongan: Line2D bertekstur kulit akar (Nature Props, Reactorcore, CC0), dibentuk script.
- Bukit terowongan: `batu_lumut_besar.png` (Legacy-Fantasy, aset tim) diperbesar.
- Bunyi: `wood_creak_01/02`, `resonance_charge_01`, `resonance_note_2/5`, `resonance_puzzle_solved`, `terminal_beep_01`,
  `glitch_01`, `archive_pickup`, `gong_ageng` (lihat `Kredit/CREDITS.md (bagian 4)`).

## Slot tim
- Sprite akar yang tumbuh/menutup, tangga & jembatan akar khusus (sekarang Line2D).
- Sprite terminal berlumut khusus Rimba Niskala.
