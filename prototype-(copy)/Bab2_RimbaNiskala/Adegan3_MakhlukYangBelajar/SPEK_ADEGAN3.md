# SPEK Bab 2 Adegan 3: Makhluk yang Belajar (gameplay ↻, Lembah Spora)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (Hulu) (Lembah, x 3830–5400, lantai y 736). Script `adegan3_makhluk.gd` pada node `Adegan3`.
Sistem: **perfect reflect** — `Umum_Bab2/arena_reflect.gd` + `Umum_Bab2/mutan_peludah.gd` (`adaptif = true`) + `Umum_Bab2/spora_peludah.gd`; Gelombang Resonansi (`Umum_Bab2/gelombang_resonansi.gd`) sebagai tombol pantul. **Keputusan tim 7 Des 2026**: menggantikan `mutan_adaptif.gd` (serigala kristal) + `jerat_akar.gd` (keduanya dihapus).
Skema tata letak: `Dokumen/skema_a3.png`. Mekanik: prototipe perfect reflect (penanda **C · bar ritme** + pilihan arah) yang disetujui 7 Des 2026.

↻ **Revisi dosen (Aksa tanpa HP) tetap berlaku untuk Aksa:** terkena bola spora = terdorong mundur & berkedip (`dorong_mundur`, `kedip_merah`).
Mutan Peludah punya **3 HP** (keputusan tim 7 Des 2026) yang hanya berkurang oleh bola sporanya sendiri yang dipantulkan. HP habis: jatuh, cahaya meredup, menjadi debu energi yang terserap akar (sesuai naskah).

## Tata letak
| x | Bagian |
|---|---|
| 3640–3830 | turunan dari lantai 640 ke lantai lembah y 736; kabut tipis (alfa 0,07), spora bercahaya, kepompong kristal di batang pohon |
| 3800 | **PemicuSunyi**: akar patah; suara hutan & lonceng berhenti |
| 3858–4962 | **arena**: dinding akar kiri (x 3858) & kanan (x 4962) tumbuh menutup saat mutan menerjang; akar besar tempat mutan bersembunyi (x 4430) |
| 3858–4962 | **arena**: dinding akar kiri (x 3858) & kanan (x 4962) tumbuh menutup saat pertarungan mulai; Mutan Peludah muncul dari balik akar besar (x 4430) dan melayang ±165 px dari Aksa, ±118 px di atas lantai |
| ~~4580~~ | ~~jerat akar~~ (dihapus 7 Des 2026) |
| 5130–5400 | **kolam** di kejauhan; PemicuKolam x 5230 → `bab2_rimba.tscn` (WilayahKolam, geser x +5400) |

## Alur
1. Aksa melewati akar patah: hutan sunyi, lonceng berhenti. ALYA / NARA.
2. Kamera sinematik (dibatasi ke arena). Mutan keluar dari balik akar, kepalanya mengikuti Aksa (`_mengamati`). 3 baris naskah.
3. Aksa berjalan turun ke lantai lembah (x 3990) dan Alya ke titik jaganya (x 3905), lalu dinding akar menutup arena dan gelang menyala. Prompt **"[Klik Kiri/K] Gelombang Resonansi    [Shift] Menghindar"** (naskah: "Sword Saber" — diganti keputusan tim). Mutan meludahkan **bola spora** (lengkung, 1,3 dt). Bar ritme di bawah kaki Aksa: zona kuning = 0,18 dt terakhir. Tekan di zona kuning = **PERFECT**: bola tertahan di telapak, lalu dilepas ke mutan ([W]/[↑]/[K] atau klik; 2 dt, habis = otomatis).
4. Pantulan pertama mengenai (3 → 2 HP), lalu **lapisan kristal tumbuh di depan tubuhnya**. Pantulan berikutnya ke depan **tertahan** → 3 baris naskah (giliran serangan berhenti selama dialog).
   Anti-spam: tekan di luar zona = perisai pulih 0,55 dt (bar abu-abu); menekan lagi saat pulih +0,25 dt. Menekan terus-menerus = pasti terkena.
5. Setelah dialog: tiap kali bola tertahan di telapak, mutan **berbalik & berpindah posisi** sambil membelakangi Aksa; **punggungnya menyala emas** (±1,6 dt). Bola yang dilepas saat itu mengenai punggung. 2 kali → HP habis.
6. Mutan jatuh, cahaya meredup, menjadi debu energi yang terserap akar (`mutan_reflect.gd` `lenyap()`).
7. 7 baris naskah; Alya tertawa pendek (lompatan kecil). Sisa kristal bisa dipindai (**[Q]**): pola gelombang kristal = pola akar. 3 baris naskah.
8. Kamera ke kolam di kejauhan (pantulan bangunan). Tujuan naskah **"Selidiki Kolam Memori"** → pindah ke `bab2_rimba.tscn` (WilayahKolam, geser x +5400).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Jalur menurun ke lembah berspora; kabut tipis dekat tanah | lantai lembah y 736, partikel spora, kabut tipis |
| ✅ | Kepompong kristal menempel di batang pohon | kristal Hexagonal Gemstones di batang |
| ✅ | Suara hutan menghilang saat melewati akar patah | `suasana_ke(0)`, lonceng dimatikan |
| ✅ | Sosok berkaki empat dari balik akar; tidak langsung menyerang; kepala mengikuti Aksa | mutan bangkit, `_mengamati` |
| ✅↻ | Mutan menyerang; prompt Gelombang Resonansi & [Shift] Menghindar | prompt naskah dengan "Sword Saber" diganti; serangan = ludah bola spora (keputusan tim 7 Des 2026) |
| ✅↻ | Serangan dasar mengenai mutan | pantulan pertama mengurangi HP |
| ✅↻ | Kombinasi sama berulang → lapisan kristal di sisi itu mengeras, serangan tertahan | setelah pantulan pertama lapisan ungu tumbuh di depan; pantulan ke depan → sinyal `tertahan` |
| ✅↻ | Mutan mengubah arah serangan untuk menekan kebiasaan Aksa | mutan berpindah sisi tiap bola tertahan (posisi layang berubah) |
| ✅↻ | Hindari, ubah ritme, serang saat lapisan terbuka; mutan kehilangan kestabilan | tahan bola, lepas saat punggung menyala → HP habis |
| ✅ | Cahaya meredup, jatuh diam, menjadi debu energi yang terserap akar | `lenyap()`: partikel debu mengalir ke akar |
| ✅ | Alya tertawa pendek | lompatan kecil + jeda |
| ✅ | Pindai sisa kristal: pola energi identik dengan akar | panel pindai 2 gelombang yang sama |
| ✅ | Kolam bercahaya memantulkan bangunan yang tidak ada; tujuan "Selidiki Kolam Memori" | kamera ke kolam; tujuan persis naskah |

**18/18 baris dialog Adegan 3 cocok persis dengan naskah** (`alat_bantu/cek_dialog_bab2.py`).

## Teks BUKAN dari naskah
- HUD: "Hadapi organisme yang beradaptasi".
- Petunjuk Nara pada perfect pertama: "Bola sporanya tertahan. Arahkan kembali kepadanya!"
- Prompt setelah dialog adaptasi: "Bola tertahan di telapak: lepas [W]/[↑]/[K] saat punggungnya menyala".
- Teks umpan balik di atas Aksa: "PERFECT!", "TERLALU CEPAT", "TERLAMBAT", "PERISAI BELUM PULIH", "TERTAHAN".
- Prompt tombol "[Q] Pindai".

## Kredit & pengolahan gambar (tanpa AI)
- Mutan: rangka `mutan_kristal` Bab 1 (sprite & kristal Hexagonal Gemstones, binarystep, CC0) dengan lapisan mengeras (modulasi ungu).
- Jerat & dinding arena: Line2D bertekstur kulit akar (Nature Props, Reactorcore, CC0); simpul penahan `simpul_nyala.png` (Tech Base Modules, CC0).
- Lembah: potongan Legacy-Fantasy (aset tim) dari `Umum_Bab2/Gambar/`.
- Pola gelombang pindai & debu energi: **digambar script** (Line2D/partikel), bukan AI.
- Bunyi: `energy_hit_01`, `energy_hit_metal_02`, `glass_break_01`, `glass_crunch_02`, `resonance_activate` (mutan); `metal_clang_02`, `rubble_fall_02`, `wood_creak_01/02` (jerat); `scanner_sweep` (lihat `Kredit/CREDITS.md (bagian 4)`).

## Slot tim
- Sprite Mutan Peludah khusus (bila tim ingin mengganti Floating Demon).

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
- ~~**Sprite Mutan Adaptif = serigala kristal**~~ (dihapus 7 Des 2026) (Winter Canines, Admurin; diwarnai ulang + serpih kristal, `Umum_Bab2/Gambar/Mutan/`),
  berkaki empat sesuai naskah. Dipasang lewat slot `frames_tim` (skala 0,8). Lapisan keras ungu pindah ke dada/pinggul,
  punggung menyala = sprite berpendar emas, goyah = sprite bergoyang kebiruan.

## Keputusan tim 7 Des 2026: perfect reflect (mengganti sistem silau & jerat akar)
- Prototipe disetujui: penanda **C · bar ritme** di bawah kaki Aksa + **pilihan arah** setelah perfect.
- **Mutan Peludah Terbang** (Floating Demon, locotegames; tanpa AI) menggantikan serigala kristal. Melayang di luar jangkauan
  pukul, meludahkan bola spora. 3 HP, hanya berkurang oleh pantulan.
- Adegan 3 = pengenalan (satu mutan, sesuai naskah "Satu organisme mendekat"). Penerjang baru muncul di Adegan 5.
- Naskah menyebut sosoknya "berkaki empat" dan Alya menyebutnya "seekor kadal"; sprite Peludah melayang. Dialog tetap persis
  naskah; perbedaan rupa dicatat di sini sebagai keputusan tim.
- Aturan anti-spam & angka (`arena_reflect.gd`): JENDELA 0,18 dt, JEDA 0,55 dt, PENALTI 0,25 dt, bola terbang 1,3 dt, memilih 2 dt.
- Uji: `alat_bantu/uji_reflect.gd -- a3` (6/6 OK: arena jalan, tertahan → dialog naskah, punggung aktif, mutan tumbang, sisa kristal muncul).
