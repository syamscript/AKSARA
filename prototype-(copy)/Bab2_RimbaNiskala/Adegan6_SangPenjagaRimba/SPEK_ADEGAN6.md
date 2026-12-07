# SPEK Bab 2 Adegan 6: Sang Penjaga Rimba (bos ↻, Sanctum Akar)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (WilayahSanctum, geser +10170, +1000) (x 0–1960). Script `adegan6_penjaga.gd` pada node `Adegan6`.
Bos: `sang_penjaga.gd`. Simpul arena: `simpul_tahan.gd` (tahan [E] 1 dt).
Skema yang disetujui: `Dokumen/skema_a6.png`, `Dokumen/skema_sang_penjaga.png` (pilihan **A · Simpul pada Jeda**).

↻ **Revisi dosen: tanpa pertarungan.** Penjaga tidak punya HP dan tidak dipukul. Sapuan akar, hentakan, dan duri hanya **mendorong** Aksa
(tanpa HP, hindar menembus gelombang). Kemenangan = aliran energinya diganggu lewat simpul arena sampai ia tenang dan berlutut (sesuai catatan naskah: "dinonaktifkan sementara").

## Tata letak
| x | Bagian |
|---|---|
| 0–640 | koridor masuk; lampu koridor padam satu per satu |
| 640–1940 | **arena** melingkar; pohon purba menyatu dengan struktur logam di tengah |
| 720 | **simpul kiri** (lantai) |
| 1840 | **simpul kanan** (lantai) |
| 1040–1150 / 1400–1510 | **pijakan akar** y 528 (naik ke struktur) |
| 1155–1395 | **struktur logam** y 420 dengan **simpul pusat** x 1275 (fase akhir) |
| 1960 | **pintu inti** (akar besar), ke Adegan 7 |

## Alur
1. Koridor: lampu padam satu per satu. Masuk arena: tanah bergetar, Penjaga muncul dari balik pohon. 4 baris naskah.
2. Akar menutup jalan keluar; musik bos (`boss_guardian.ogg`). Penjaga menunduk, siklus serangan dimulai. Satu baris petunjuk NARA.
3. **Fase 1**: sapuan, hentakan (gelombang), sapuan → **jeda 2,6 dt** (lapisan luar redup). Saat jeda, simpul kiri & kanan menyala; tahan [E] 1 dt.
4. Simpul terisi → Penjaga goyah, **menutup simpul itu** (ungu) dan berjaga di sisi tersebut. Pertama kali: 3 baris naskah, lalu serangan berlanjut.
5. 2 simpul terpakai → **fase 2** (simpul dibuka lagi, nada musik naik, ditambah serangan duri).
6. 2 simpul lagi → **fase akhir**: Penjaga mengumpulkan energi di pusat tubuh (bar "ENERGI PENJAGA" 14 dt). Aksa naik pijakan akar ke struktur logam dan tahan [E] di simpul pusat.
   Bila bar habis: gelombang besar ke dua arah (hanya mendorong), lalu fase akhir diulang (tidak ada kalah).
7. Cahaya menyebar ke akar; musik berhenti; Penjaga berlutut, simpul tubuh berubah biru-hijau. 4 baris naskah.
8. Kepala terangkat: baris SANG PENJAGA (gema berlapis) diselingi AKSA. Penjaga menunduk, pintu inti terbuka. 3 baris naskah.
9. Notifikasi naskah **"Sang Penjaga Rimba dikalahkan."** + **"Akses ke Ruang Inti Rimba terbuka."**

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Ruang melingkar; pohon purba menyatu ke struktur logam | latar pohon + struktur logam di tengah |
| ✅ | Tiga simpul energi di sekeliling akar utama | simpul kiri, kanan, pusat |
| ✅ | Cahaya padam satu per satu | `LampuKoridor` dipadamkan berurutan |
| ✅ | Tanah bergetar; sosok gabungan akar, batu, rangka biomekanis; simpul cahaya di tubuh | guncangan kamera; tubuh dari batu lumut, pipa, akar; 3 simpul di tubuh |
| ✅ | Berdiri di antara Aksa dan inti memori | posisi di depan pintu inti |
| ✅ | Menunduk; akar menutup jalan keluar | `AkarMasuk` menutup |
| ✅↻ | Fase 1: sapuan akar & hentakan dengan gelombang energi; amati jeda | pola serangan + jeda; hanya mendorong |
| ✅ | Mengubah pola, melindungi bagian yang sering diserang | menutup simpul yang baru dipakai & berjaga di sisi itu |
| ✅ | Simpul arena menyala bergantian | simpul hanya SIAP saat jeda |
| ✅↻ | Aktifkan simpul dengan Resonansi, hindari serangan balasan | tahan [E] saat jeda; serangan berikutnya harus dihindari |
| ✅ | Fase terakhir: energi terkumpul di pusat tubuh; Resonansi ke simpul terakhir | bar energi + simpul pusat di struktur |
| ✅ | Cahaya menyebar ke akar, gerakan berhenti | akar arena berpendar, `berlutut()` |
| ✅ | Berlutut, simpul biru-hijau tenang; musik berhenti, tersisa air & dedaunan | modulasi biru-hijau; musik dihentikan; ambience hutan + tetesan |
| ✅ | Kepala terangkat; gema rendah berlapis | `angkat_kepala`, suara dilapis (2 nada) |
| ✅ | Menunduk lagi; akar membuka pintu ruang inti | `tunduk`, `PintuInti` terbuka |
| ✅ | Notifikasi & reward | persis naskah |
| ✅ | Tanpa adegan kematian eksplisit | Penjaga tetap di arena, berlutut |

**20/20 baris dialog Adegan 6 cocok persis dengan naskah** (baris SANG PENJAGA dirangkai lewat `gema.call(...)`, juga dicek).

## Teks BUKAN dari naskah
- HUD: "Ganggu aliran energi Penjaga", "Ganggu aliran energi Penjaga (fase 2)", "Salurkan Resonansi ke simpul pusat", "Masuki Ruang Inti Rimba".
- Bar "ENERGI PENJAGA".
- Petunjuk Nara fase akhir: "Energinya terkumpul di pusat! Naik ke simpul di struktur logam itu!"

## Kredit & pengolahan gambar (tanpa AI)
- Tubuh Penjaga: `batu_lumut_besar/sedang.png`, `batang_pohon.png` (Legacy-Fantasy, aset tim), `pipa_besar.png` (MegaBot Areas Pack 1, CC0),
  lengan Line2D bertekstur kulit akar (Nature Props, CC0), simpul `simpul_nyala.png` (Tech Base Modules, CC0).
- Simpul arena: `simpul_mati/nyala.png` (Tech Base Modules, CC0). Struktur: `balok_plafon.png`.
- **Digambar script** (bukan AI): gelombang energi, duri, busur pengisian simpul, bar energi.
- Musik: `boss_guardian.ogg` (Epic Trial, Eldritch Grim, CC0). Bunyi: `land_heavy_02`, `metal_debris_02`, `rubble_fall_01/02`, `wood_creak_01/02` (Penjaga); `resonance_charge_01`, `resonance_note_6` (simpul); `neon_flicker_02` (lampu padam), `gong_ageng` (diperlambat, gema), `resonance_puzzle_solved`.

## Slot tim
- Sprite & animasi Sang Penjaga Rimba khusus (sekarang: Evil Tree, Jose Moyano — lihat bawah).
- Efek gelombang energi & duri akar khusus.

## Keputusan tim 6 Des 2026
- **Tubuh Sang Penjaga = pohon jahat "Evil Tree"** (Jose Moyano, `Gambar/penjaga_*.png`, `penjaga_frames.tres`), skala 4,5 (±216 px).
  Dipasang lewat slot `frames_tim` di `sang_penjaga.gd`; potongan lama (kaki, rangka, badan, lapisan, lengan, kepala) disembunyikan.
  **Mekanik tidak berubah**: 3 simpul tubuh tetap tampil, gelombang/duri/jeda/kumpul energi sama.
  Simpul tubuh = kristal getah kecil (Hexagonal Gemstones, binarystep, CC0) yang tertanam di kulit pohon: mahkota kiri, dahi kanan,
  batang kiri (ikut tercermin saat pohon menghadap kiri). Tiap frame sprite rata dasar supaya akar selalu menapak tanah;
  hentakan = tubuh memendek lalu kembali (tidak melompat), berlutut = merunduk tanpa masuk ke tanah.
  | Aksi | Animasi |
  |---|---|
  | diam / berlutut (pelan) | diam |
  | muncul, pindah jaga | jalan |
  | sapuan akar | serang (menghadap arah sapuan) |
  | hentakan, akar duri, kumpul energi | raung |
  | goyah (simpul arena dipakai) | kena |
  | lapisan luar menyala | sprite memanas jingga |
- Lisensi Evil Tree belum tercantum di halaman pembuat — minta izin sebelum rilis (`Kredit/CREDITS.md` bagian 6).
- **Kamera arena** berdasar zoom 1,2 (melebar sampai ±1,02 bila jauh) dan digeser 45 px ke atas, supaya pohon terlihat utuh.
  Kamera rombongan Alya tidak ikut mengatur selama arena.
