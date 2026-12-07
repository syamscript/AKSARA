# SPEK Bab 2 Adegan 7: Ingatan yang Tertinggal (sinematik penutup, Ruang Inti Rimba)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (WilayahSanctum, geser +10170, +1000) (Inti, x 1960–3400; Ruang Memori x 6000). Script `adegan7_ingatan.gd` pada node `Adegan7`.
Skema yang disetujui: `Dokumen/skema_a7.png`. Bisa dilewati dengan **tahan [E]**.

## Alur
1. Ruang inti sunyi; bunga raksasa dari logam & akar, kristal menggantung di pusat. Saat Aksa mendekat, kristal menyala dan **peta** terbuka. 5 baris naskah.
2. Aksa menyentuh kristal → **Ruang Memori**: ilmuwan sendirian di depan peta jaringan yang sama, wajah tertutup gangguan cahaya;
   siluet anak kecil di belakang (rusak). 2 baris SUARA MEMORI.
3. Gambar berhenti pada sosok anak; **senandung** singkat yang berulang (nada Resonansi). Nara membeku, proyeksi berkedip, tangan terangkat. 5 baris naskah.
4. Aksa menatap peta; cahaya emas di lengannya berdenyut mengikuti satu titik di pusat peta; mengepal lalu menurunkan tangan. 5 baris naskah.
5. Gelang berbunyi statis; teks sistem **"SINKRONISASI TERDETEKSI — AKSES AWAL..."** muncul lalu terputus; Nara mematikan tampilan. 2 baris naskah.
6. Alya melihat Nara dan memilih diam. Kamera menjauh: akar bercahaya stabil; **jalur kereta bawah tanah** menyala satu per satu.
7. Aksa & Alya berjalan berdampingan; musik berpindah ke motif kota purba (`bab3_kota_ananta.ogg`). Layar memudar.
8. Kartu **"BAB 2 SELESAI"** · Rimba Niskala · Fragmen Arsip n/1, tombol: **Lanjut ke Bab 3**, **Ulangi Bab 2**, **Kembali ke Menu**.

## Titik sambung Balairung
`adegan7_ingatan.gd` punya `@export var scene_balairung`. Bila diisi (mis. `res://Bab2_RimbaNiskala/Balairung/balairung_lima_nadi.tscn`),
tombol "Lanjut ke Bab 3" membuka Balairung dulu. Kosong (sekarang) → langsung `res://Scene/city_ruins_level.tscn` (Bab 3).

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Ruang inti lebih sunyi | suasana diturunkan, hanya tetesan |
| ✅↻ | Bunga raksasa dari logam & akar; kristal menggantung di pusat | bunga raksasa dari akar (Mossy Cavern) + benih cahaya di cawan daun (keputusan tim, lihat bawah) |
| ✅ | Kristal menyala & membuka peta tiga dimensi | peta berlapis (kota jauh/tengah/dekat) muncul berurutan |
| ✅ | Memori terakhir: ilmuwan sendirian, peta jaringan sama, wajah terganggu cahaya | Ruang Memori + `Gangguan` berkedip |
| ✅ | Siluet anak kecil, rusak | sprite gelap + kotak rusak |
| ✅ | Berhenti pada anak; senandung lembut berulang | kamera ke anak, `_senandung` |
| ✅ | Nara membeku, berkedip, tangan terangkat | Nara diam + kedip + pose |
| ✅ | Cahaya emas di lengan berdenyut mengikuti titik di pusat peta | denyut emas + titik peta |
| ✅ | Mengepal lalu menurunkan tangan | pose Aksa |
| ✅ | Gelang statis; "SINKRONISASI TERDETEKSI — AKSES AWAL..." terputus; Nara mematikan tampilan | teks persis naskah, terpotong, dihapus |
| ✅ | Alya melihat Nara, menyimpan pertanyaannya | hadap Nara + jeda |
| ✅ | Kamera menjauh; akar bercahaya stabil; jalur kereta menyala satu per satu | `JalurKereta` lampu berurutan |
| ✅ | Berjalan berdampingan; Nara di gelang; musik berubah ke motif kota purba; layar memudar | jalan bersama, `ganti_lagu`, pudar |

**19/19 baris dialog Adegan 7 cocok persis dengan naskah.** Batas pengungkapan lore dijaga: tidak ada teks tambahan tentang Subjek Awal/AKSARA/Nara.

## Teks BUKAN dari naskah
- Kartu akhir: "BAB 2 SELESAI", "Rimba Niskala", "Fragmen Arsip: n / 3", tombol "Lanjut ke Bab 3", "Ulangi Bab 2", "Kembali ke Menu".
- (Petunjuk lewati memakai sistem `Sinematik` bersama dari Bab 1, tidak ada teks baru.)

## Kredit & pengolahan gambar (tanpa AI)
- Peta: `kota_jauh/tengah/dekat.png` (Bab 3 Adegan 5, Quantiset, lihat `Kredit/CREDITS.md`). Kristal: `kristal.png` (Hexagonal Gemstones, CC0).
- Ruang Memori: `echo_2.png`, `echo_anak_1.png` (Bab 3), `panel_dinding.png`, `balok_plafon.png` (Tech Base Modules, CC0).
- Bunga: `pipa_besar.png` (MegaBot Areas Pack 1, CC0) + akar Line2D (Nature Props, CC0). Jalur kereta: `balok_plafon.png` + titik cahaya.
- **Digambar script / dibuat script** (bukan AI): garis peta jaringan, gangguan cahaya, senandung (rangkaian nada `resonance_note_*`).
- Musik: `bab2_rimba_niskala.ogg` → `bab3_kota_ananta.ogg` (CC0, lihat `Kredit/CREDITS.md (bagian 3)`). Bunyi: `glitch_02` (statis gelang), `neon_flicker_01`, `scanner_ping`, `resonance_activate`, `resonance_note_1/3/5` (senandung).

## Slot tim
- Ilustrasi ruang inti/bunga raksasa & peta 3D khusus; motif senandung buatan tim (sekarang nada Resonansi).

## Keputusan tim 6 Des 2026 (mengubah arahan naskah)
- **Bunga raksasa** diganti susunan tanaman Mossy Cavern (Maaot): tiga sulur berpilin sebagai tangkai, enam daun melengkung
  sebagai kelopak, tunas bercahaya & rumput di pangkal (`Gambar/bunga_inti.png`, node `Inti/Bunga/Tanaman`). **Tanpa rangka logam**
  (pilihan tim); pipa logam & 7 kelopak Line2D lama dihapus.
- **Fragmen kristal diganti benih cahaya** (`Gambar/benih_cahaya.png`) yang duduk di cawan daun (`Gambar/cawan_daun.png`) di puncak
  tangkai, tanpa tali gantung. Benih berdenyut pelan dan makin terang saat menyala (`adegan7_ingatan.gd`). Dialog naskah tidak
  menyebut kristal, jadi tidak ada teks yang berubah; nama node `Inti/Kristal` dipertahankan.
