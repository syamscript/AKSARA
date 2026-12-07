# SPEK Bab 2 Adegan 3: Makhluk yang Belajar (gameplay ↻, Lembah Spora)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (Hulu) (Lembah, x 3830–5400, lantai y 736). Script `adegan3_makhluk.gd` pada node `Adegan3`.
Sistem: `Umum_Bab2/mutan_adaptif.gd` (turunan `mutan_kristal.gd` Bab 1), `Umum_Bab2/jerat_akar.gd`, Gelombang Resonansi (`Umum_Bab2/gelombang_resonansi.gd`, pengganti Sword Saber — keputusan tim 6 Des 2026).
Skema yang disetujui: `Dokumen/skema_a3.png`, `Dokumen/skema_mutan_adaptif.png` (pilihan **A · Silau Saber & Pola**).

↻ **Revisi dosen: tanpa pertarungan.** Tidak ada HP, tidak ada serangan yang melukai. Saber hanya *menyilaukan* mutan.
Terjangan mutan hanya mendorong Aksa mundur (`dorong_mundur`). Mutan tidak "mati": ia ditahan jerat akar, lalu menjadi debu energi yang diserap akar (sesuai naskah).

## Tata letak
| x | Bagian |
|---|---|
| 3640–3830 | turunan dari lantai 640 ke lantai lembah y 736; kabut tipis (alfa 0,07), spora bercahaya, kepompong kristal di batang pohon |
| 3800 | **PemicuSunyi**: akar patah; suara hutan & lonceng berhenti |
| 3858–4962 | **arena**: dinding akar kiri (x 3858) & kanan (x 4962) tumbuh menutup saat mutan menerjang; akar besar tempat mutan bersembunyi (x 4430) |
| 4580 | **jerat akar** (sangkar + 3 simpul penahan) |
| 4640 | **sisa kristal** (pindai, muncul setelah mutan lenyap) |
| 5130–5400 | **kolam** di kejauhan; PemicuKolam x 5230 → `bab2_rimba.tscn` (WilayahKolam, geser x +5400) |

## Alur
1. Aksa melewati akar patah: hutan sunyi, lonceng berhenti. ALYA / NARA.
2. Kamera sinematik (dibatasi ke arena). Mutan keluar dari balik akar, kepalanya mengikuti Aksa (`_mengamati`). 3 baris naskah.
3. Aksa berjalan turun ke lantai lembah (x 3990) dan Alya ke titik jaganya (x 3905), lalu dinding akar menutup arena, saber aktif, mutan menerjang. Prompt **"[Klik Kiri/K] Gelombang Resonansi    [Shift] Menghindar"** (naskah: "Sword Saber" — diganti keputusan tim, lihat bawah). Kamera mundur ke zoom 1,2 selama arena.
4. Saber menyilaukan mutan → mundur. Tebasan dari **sisi yang sama 2×** → sisi itu mengeras (lapisan ungu), tebasan berikutnya **tertahan**.
   Mutan juga belajar arah hindar Aksa (terjangan digeser ±90 px). Saat pertama tertahan: 3 baris naskah.
5. Setelah terjangan, punggung mutan terbuka ±1,8 dt (berkilau). 2 tebasan punggung → **goyah/pusing** 7 dt.
6. Mutan yang goyah didorong saber ke **jerat akar**; 3 simpul penahan diputus → sangkar akar menutup, cahaya meredup, mutan menjadi debu energi.
7. 7 baris naskah; Alya tertawa pendek (lompatan kecil). Sisa kristal bisa dipindai (**[Q]**): pola gelombang kristal = pola akar. 3 baris naskah.
8. Kamera ke kolam di kejauhan (pantulan bangunan). Tujuan naskah **"Selidiki Kolam Memori"** → pindah ke `bab2_rimba.tscn` (WilayahKolam, geser x +5400).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Jalur menurun ke lembah berspora; kabut tipis dekat tanah | lantai lembah y 736, partikel spora, kabut tipis |
| ✅ | Kepompong kristal menempel di batang pohon | kristal Hexagonal Gemstones di batang |
| ✅ | Suara hutan menghilang saat melewati akar patah | `suasana_ke(0)`, lonceng dimatikan |
| ✅ | Sosok berkaki empat dari balik akar; tidak langsung menyerang; kepala mengikuti Aksa | mutan bangkit, `_mengamati` |
| ✅↻ | Mutan menerjang; prompt Gelombang Resonansi & [Shift] Menghindar | prompt naskah dengan "Sword Saber" diganti (keputusan tim); tanpa HP |
| ✅↻ | Serangan dasar membuat mutan mundur | silau → mundur |
| ✅ | Kombinasi sama berulang → lapisan kristal di sisi itu mengeras, serangan tertahan | 2× sisi sama → `keras[sisi]`, lapisan ungu, sinyal `tertahan` |
| ✅ | Mutan mengubah arah serangan untuk menekan kebiasaan Aksa | prediksi arah hindar |
| ✅↻ | Hindari, ubah ritme, serang saat lapisan terbuka; mutan kehilangan kestabilan | jendela punggung → goyah → jerat |
| ✅ | Cahaya meredup, jatuh diam, menjadi debu energi yang terserap akar | `lenyap()`: partikel debu mengalir ke akar |
| ✅ | Alya tertawa pendek | lompatan kecil + jeda |
| ✅ | Pindai sisa kristal: pola energi identik dengan akar | panel pindai 2 gelombang yang sama |
| ✅ | Kolam bercahaya memantulkan bangunan yang tidak ada; tujuan "Selidiki Kolam Memori" | kamera ke kolam; tujuan persis naskah |

**18/18 baris dialog Adegan 3 cocok persis dengan naskah** (`alat_bantu/cek_dialog_bab2.py`).

## Teks BUKAN dari naskah
- HUD: "Hadapi organisme yang beradaptasi".
- Petunjuk Nara saat mutan goyah: "Ia kehilangan keseimbangan. Dorong ke jerat akar, lalu putus simpul penahannya!"
- Prompt tombol "[Q] Pindai".

## Kredit & pengolahan gambar (tanpa AI)
- Mutan: rangka `mutan_kristal` Bab 1 (sprite & kristal Hexagonal Gemstones, binarystep, CC0) dengan lapisan mengeras (modulasi ungu).
- Jerat & dinding arena: Line2D bertekstur kulit akar (Nature Props, Reactorcore, CC0); simpul penahan `simpul_nyala.png` (Tech Base Modules, CC0).
- Lembah: potongan Legacy-Fantasy (aset tim) dari `Umum_Bab2/Gambar/`.
- Pola gelombang pindai & debu energi: **digambar script** (Line2D/partikel), bukan AI.
- Bunyi: `energy_hit_01`, `energy_hit_metal_02`, `glass_break_01`, `glass_crunch_02`, `resonance_activate` (mutan); `metal_clang_02`, `rubble_fall_02`, `wood_creak_01/02` (jerat); `scanner_sweep` (lihat `Kredit/CREDITS.md (bagian 4)`).

## Slot tim
- Sprite Mutan Adaptif khusus (berkaki empat, serat tumbuhan), termasuk animasi mengeras dan pusing.
- Sprite jerat/sangkar akar.

## Keputusan tim 6 Des 2026 (mengubah naskah)
- **Sword Saber tidak dipakai lagi di Bab 2**, diganti **Gelombang Resonansi** (`Umum_Bab2/gelombang_resonansi.gd`):
  Aksa mendorong telapak (pose `aksa_pukul.png` milik tim), gelang menyala, busur cahaya meluncur ±96 px ke arah hadap.
  Aturan tidak berubah: gelombang hanya *menyilaukan* (sisi sama 2× mengeras, punggung menyala 2× → goyah → jerat akar).
  Kontrol tetap [Klik Kiri]/[K]. Sword Saber Bab 1 belum diubah (menyusul).
- Perubahan teks naskah karena pedang dihapus (lainnya tetap persis naskah):
  | Naskah | Di game |
  |---|---|
  | Prompt "[Klik Kiri/K] Sword Saber    [Shift] Menghindar" | "[Klik Kiri/K] Gelombang Resonansi    [Shift] Menghindar" |
  | AKSA: "Pedangku tidak lagi menembus lapisannya!" | AKSA: "Gelombangku tidak lagi menembus lapisannya!" |
- **Sprite Mutan Adaptif = serigala kristal** (Winter Canines, Admurin; diwarnai ulang + serpih kristal, `Umum_Bab2/Gambar/Mutan/`),
  berkaki empat sesuai naskah. Dipasang lewat slot `frames_tim` (skala 0,8). Lapisan keras ungu pindah ke dada/pinggul,
  punggung menyala = sprite berpendar emas, goyah = sprite bergoyang kebiruan.
