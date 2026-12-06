# AUDIT Bab 1 (Adegan 1–4) — 1 Des 2026

Mengikuti ATURAN TETAP di `Bab3_KotaAnanta/Dokumen/AUDIT_BAB3.md`.

## Aturan yang dipatuhi
- Await memakai `(Engine.get_main_loop() as SceneTree)`; tidak ada `await get_tree()...` di script Bab 1.
- Kamera sinematik Adegan 1 memakai batas yang sama dengan kamera pemain (`batas_kamera`); tidak ada objek yang diperbesar untuk menutupi sesuatu.
- Scene ditulis generator teks (`alat_bantu/buat_tscn_bab1.py`); ubin diisi `alat_bantu/buat_bab1_tile.gd` yang **hanya menyisipkan baris `tile_map_data`** (tanpa `PackedScene.pack`).
- Tidak ada gambar buatan AI; pengolahan script & bentuk digambar script disebut di SPEK dan `Kredit/CREDITS.md`.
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

## Adegan 3–4 (tambahan 1 Des 2026, malam)
| Uji | Alat | Hasil |
|---|---|---|
| Alur Adegan 3–4 dengan input simulasi | `uji_bab1_a34.gd` | pintu dekontaminasi terbuka; mutan jatuh; QTE waktu ×0,25 → ketuk Shift → normal; klik kiri menyalakan saber; tebasan dini ditolak (kabel tetap 3); mutan menerjang & pusing di bilik (x 4086); 3 tebasan → rana jatuh, terkurung; Alya berjaga di dekat pintu & di luar bilik; pintu aula terbuka setelah dialog; aula: 3 mutan bangkit; Perfect Dodge → waktu ×0,3; mutan terperosok sel 1, 2, 3 → 3/3 terkurung; tujuan akhir terpasang; jeruji sel menjadi lantai (Aksa berjalan dari x 4960 ke 5101) |
| Dialog vs naskah | skrip cocok-teks | 17/17 gelembung Adegan 3–4 = teks naskah persis; prompt naskah "[Shift] Menghindar…Perfect Dodge" persis |
| Regresi | alur A1–A2, gerak, lewati, transisi & Alya Bab 3 | semua lolos |

Ditemukan & diperbaiki selama audit Adegan 3–4: mutan siluet tak terlihat di ruang gelap (dicerahkan + kristal merah muda); pemicu masuk terlalu sempit; `pivot_offset` pada AnimatedSprite2D menghentikan alur; klik kiri terlewat (`is_action_just_pressed` → tunggu dilepas lalu ditekan); petunjuk layar bertumpuk (satu petunjuk aktif); Alya ikut masuk bilik (kini berjaga di dekat pintu selama tutorial); sel di lantai menutup jalan → diganti sel lubang.

## Adegan 5 (tambahan 1 Des 2026, malam)
| Uji | Alat | Hasil |
|---|---|---|
| Alur Adegan 5 dengan input simulasi | `uji_bab1_a5.gd` | pemicu → dialog awal, Alya berjalan ke panel & jongkok; E di panel → puzzle aktif, simpul 1 siap; energi habis → gagal 1, simpul padam, panel bisa dipakai lagi; simpul 1 (lantai) ✓; lompat ganda lantai → pijakan A (kaki y 556) ✓; A → B (y 470) ✓; B → C (y 384) ✓; 4/4 simpul, sisa energi ±30 dt; akar mundur, gerbang terbuka (penghalang mati); adegan hutan: Alya bergetar, terduduk, Aksa berlutut, Nara meredup & berbisik; musik Rimba Niskala diputar; kartu "BAB 1 SELESAI" |
| Lewati adegan emosional (tahan E) | `uji_bab1_a5.gd -- lewati` | langsung ke layar hitam + kartu penutup |
| Dialog vs naskah | skrip cocok-teks | 19/19 baris Adegan 5 = teks naskah persis (kalimat Alya dipecah di titik arahan) |
| Regresi | `uji_bab1_a34.gd`, `uji_bab1_gerak.gd`, `audit_path.py`, `audit_muat.gd` | lolos; Adegan 4 kini membuka pintu ke Adegan 5; 82 file 0 masalah; 79 file dimuat 0 gagal |

Ditemukan & diperbaiki selama audit Adegan 5: `Arsip` belum di-preload (parse error); coroutine `gerbang.buka()` disimpan ke variabel (diganti sinyal `terbuka`);
kamera di atas pijakan C tidak memperlihatkan gerbang saat terbuka (rombongan dipindah ke depan gerbang dengan layar hitam sebentar);
lubang gerbang tampak hitam (lapisan hutan diperpanjang ke kiri); hutan terlalu terang (warna diturunkan); lumut bawah menutupi Aksa (dihapus, lumut diperkecil).

## Konsistensi & Fight Mode (5 Des 2026)
Pilihan pengguna: tutorial kontekstual + satu gaya prompt; musik tegang `combat.ogg`; **pertarungan memakai sistem kombat ketik PR #10** (dosen/tim setuju) dengan kata Indonesia dan musuh golem PR #10; bilik & sel lubang diganti Fight Mode.
| Perubahan | Rincian |
|---|---|
| Tutorial kontrol (`Umum_Bab1/tutorial_kontrol.gd`, node `Tutorial`) | muncul sekali saat pertama dibutuhkan, hilang setelah tombol dipakai; disembunyikan saat dialog/sinematik/jurnal atau saat adegan menampilkan prompt lain: "[A] [D] Bergerak" (setelah kendali di Adegan 1), "[Space] Melompat" (x ≥ 1470), "[Space] lagi di udara: Lompat Ganda" (x 1650–1880), "[E] Interaksi" (terminal, teks naskah), "Tahan [Shift] Berlari" (x 2280–2760), "[R] Baca fragmen arsip" → "[J] Buka Jurnal". Bila pemain datang dari Prolog (`Engine.meta "prolog_selesai"`), gerak/lompat/lompat ganda/interaksi dilewati karena sudah diajarkan di Prolog |
| Perbaikan 5 Des 2026 (malam) | Serangan Fight Mode = animasi **pukulan** (aset tim `Umum/Aksa/Gambar/aksa_pukul.png`; saber disembunyikan selama bertarung). Nyawa latihan Adegan 3 kini **berkurang** saat salah (berhenti di 1, tidak bisa kalah). **Tembus dinding** diperbaiki: gerak tween (berjalan/berguling/HINDAR) dipotong di dinding (`Umum/Gerak/gerak_aman.gd`); Adegan 4 dulu menembus langkan Alya, kini Aksa melompatinya. Sprite Alya baru (`alya_final.png`). |
| Gaya prompt (`petunjuk_layar.gd`) | kotak gelap di tepi bawah, "[Tombol]" jadi chip, baris baru "\n", teks panjang dibungkus, lapis 45; dipakai juga oleh Bab 2 |
| Fight Mode (`Umum_Bab1/fight_mode.gd`) | di atas `Script/Combat/combat_manager.gd`; nyawa Aksa 3 hati di kanan atas (nyawa musuh tidak ditampilkan; musuh tumbang tepat di serangan ke-3), kata di tengah atas. Adegan 3 = latihan (TANGKIS / PUKUL / HANTAM, 4 dt, HP mutan 3, tanpa kalah). Adegan 4 = 1 mutan (naskah: tiga; dikurangi atas keputusan tim) (HINDAR / PUKUL / HANTAM, 3 dt, nyawa Aksa 3 hati, mutan tumbang di serangan ke-3, HINDAR berhasil = Aksa mundur lalu maju lagi; tanpa Perfect Dodge, kalah = ulangi pertarungan) |
| `combat_manager.gd` / `golem.gd` (PR #10) | ditambah pengaturan per pertemuan (kata, HP, `tanpa_kalah`, `baca_keyboard`, `lukai_monster`, `hentikan`) dan golem `walk`/`hadap`/`jalan_ke`/`padam`; default PR #10 tidak berubah |
| Dihapus dari level | `CombatAkhir` (lorong Adegan 5, tidak ada di naskah), bilik dekontaminasi + kabel (A3), 3 sel lubang + kabel (A4; lantai aula kembali utuh) |
| Musik | `musik_tegang()` di `bab1_fasilitas.gd`: `combat.ogg` saat mutan jatuh (A3) & lampu merah aula (A4), kembali ke lagu Bab 1 sesudahnya |
| Teks | prompt A3 "[Klik Kiri] / [K] untuk Serang" (naskah + K); kartu penutup "GATE OF EQUATOR"; tujuan akhir A4 "Cari jalan menuju Rimba Niskala"; isi fragmen Papan Prosedur Aula disesuaikan |

Uji: `uji_bab1_kombat.gd` (A3 latihan: salah ketik tidak mengurangi HP, 3 serangan → menang; A4: HINDAR membuat Aksa mundur lalu kembali, kalah → ulangi dengan nyawa penuh, 1 mutan tumbang, dialog akhir & pintu Rimba terbuka), `uji_bab1_tutorial.gd`, `uji_bab1_a5.gd`, `audit_path.py`, `audit_muat.gd`. `uji_bab1_a34.gd` lama tidak berlaku lagi (bilik/sel sudah dihapus).
**Tidak disentuh (Prioritas 1, dikerjakan pengguna/tim):** scene utama proyek, tombol "Mulai" Opening, tombol "Kembali ke Menu" (→ `Scene/menu.tscn` lama), menu jeda (Esc).

## Belum / untuk adegan berikutnya
- Bab 1 **belum disambungkan** ke alur menu (Menu → Opening → Bab 3 tetap). Untuk mencoba: buka `bab1_fasilitas.tscn` lalu F6. Sambungan Prolog/menu → Bab 1 menunggu keputusan tim.
