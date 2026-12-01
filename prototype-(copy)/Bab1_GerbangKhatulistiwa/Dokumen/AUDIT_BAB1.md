# AUDIT Bab 1 (Adegan 1–2) — 1 Des 2026

Dibuat dengan bantuan AI (Claude). Mengikuti ATURAN TETAP di `Bab3_KotaAnanta/Dokumen/AUDIT_BAB3.md`.

## Aturan yang dipatuhi
- Await memakai `(Engine.get_main_loop() as SceneTree)`; tidak ada `await get_tree()...` di script Bab 1.
- Kamera sinematik Adegan 1 memakai batas yang sama dengan kamera pemain (`batas_kamera`); tidak ada objek yang diperbesar untuk menutupi sesuatu.
- Scene ditulis generator teks (`alat_bantu/buat_tscn_bab1.py`); ubin diisi `alat_bantu/buat_bab1_tile.gd` yang **hanya menyisipkan baris `tile_map_data`** (tanpa `PackedScene.pack`).
- Tidak ada gambar buatan AI; pengolahan script & bentuk digambar script disebut di SPEK dan `CREDITS.md`.
- Tidak ada serangan/HP. Rintangan hanya mendorong mundur (`dorong_mundur`) atau mengembalikan ke tepi (jurang).

## Hasil uji (Godot 4.7, xvfb, `--fixed-fps 30`)
| Uji | Alat | Hasil |
|---|---|---|
| Path & await | `audit_path.py` (kini ikut memeriksa Bab 1 + `Script/player.gd`) | 0 masalah |
| Muat & instansiasi | `audit_muat.gd` (kini ikut Bab 1) | 67 file, 0 gagal |
| Transisi Bab 3 4→5→6/7 | `uji_transisi.gd` | lolos |
| Alya Bab 3 (bolak-balik, kamera rombongan) | `uji_alya.gd` | lolos (lompat 0, ganti sisi 0) |
| Alur Adegan 1 penuh → Adegan 2 (terminal, kabel, jurang, pemicu Nara) | `uji_bab1_alur.gd` | Adegan 1 selesai ±103 dt; kaki Aksa x 330; terminal selesai & gerak terbuka; kabel mendorong mundur; jurang kembali ke x 1716; peringatan Nara + tujuan "Menuju ruang dekontaminasi" |
| Lewati sinematik (tahan E) di detik 3 / 9 / 40 | `uji_bab1_lewati.gd` | keadaan akhir benar di ketiganya (kabin di dasar, pintu terbuka, kamera pemain aktif) |
| Rintangan dengan input simulasi | `uji_bab1_gerak.gd` | tumpukan: lompat ✓; lubang: lompat ganda dari tepi ✓, lari+lompat ganda ✓, lompat tunggal gagal ✓; reruntuhan: lompat ganda ✓, tunggal tidak naik ✓; Alya ikut menyeberang lubang & naik reruntuhan ✓; hindar 81 px ✓; lari ±186 px/dt, jalan 120 px/dt ✓; hindar menembus kabel menyala ✓ |
| Dialog vs naskah | skrip cocok-teks | 24/24 gelembung = teks naskah persis |

Catatan uji: proyek memakai **200 tick fisika/detik**; uji gerak menghitung waktu dalam detik, bukan jumlah `physics_frame`.

## Render yang diperiksa
Sebelum/tengah/sesudah: lift turun (4,2 / 5,6 / 7,5 / 10,5 dt), judul bab, kamera naik ke awan, Nara muncul, dialog; terminal (aksara emas, log diketik, gelembung Nara tidak menutupi log), kabel menyala, jurang, pintu. Ditemukan & diperbaiki selama audit:
- akar memakai `akar_plafon.png` diperbesar → tampak tunggul kotak → diganti Line2D bertekstur dua lapis;
- tiang tambat terlihat di depan awan → lapisan awan di depan tiang;
- kamera lift mengikuti kabin terus (turun tak terasa) / bingkai akhir terlalu tinggi → kamera berhenti di dasar, kabin turun masuk bingkai;
- gelembung Nara menutupi layar log → Nara bergeser saat membaca log;
- tumpukan brankar 64 px = tinggi lompat → diturunkan ±50 px;
- Alya macet melompat-lompat di depan reruntuhan 3 tile → perbaikan `alya_pendamping.gd`;
- tween kabin tetap berjalan setelah sinematik dilewati → dihentikan di keadaan akhir.

## Belum / untuk adegan berikutnya
- Adegan 3–5 belum dibuat. Pintu ruang dekontaminasi terkunci (`Adegan2.adegan3_siap = false`).
- Bab 1 **belum disambungkan** ke alur menu (Menu → Opening → Bab 3 tetap). Untuk mencoba: buka `bab1_fasilitas.tscn` lalu F6. Sambungan Prolog/menu → Bab 1 menunggu keputusan tim.
- Fragmen arsip Bab 1 ke-2 (Adegan 4).
