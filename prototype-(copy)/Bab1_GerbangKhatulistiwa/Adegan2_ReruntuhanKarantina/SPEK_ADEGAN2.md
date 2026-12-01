# SPEK Bab 1 Adegan 2: Reruntuhan Karantina (gameplay, Lorong Gate of Equator)

Dibuat dengan bantuan AI (Claude); silakan direvisi tim.
Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (x 1150–3520), script `adegan2_karantina.gd` pada node `Adegan2`.
Script pendukung: `neon_kedip.gd`, `kabel_memercik.gd`, `aksara_emas.gd`. Peta: `../Dokumen/PETA_BAB1.png`.

## Tata letak (lantai y 640, plafon y 416 = 7 tile; Aksa ±58 px)
| No | x | Isi | Cara lewat (TANPA HP) |
|---|---|---|---|
| – | 1150 | mulut koridor, neon berkedip (9 lampu, 2 rusak total) | – |
| – | 1220–1450 | 3 brankar berkarat (dekor) | dilewati |
| 1 | 1570–1630 | tumpukan brankar ±50 px | lompat |
| 2 | 1760–1856 | lubang 3 tile | lompat ganda dari tepi / lari + lompat ganda. Jatuh → layar gelap sesaat, kembali ke tepi kiri, Nara memberi petunjuk |
| 3 | 1984–2240 | ceruk terminal, brankar kosong | [E] → urutan terminal (di bawah) |
| 4 | 2432, 2560 | 2 kabel memercik (menyala 1,5 dt / padam 1 dt, fase berbeda, percikan kecil 0,3 dt sebelum menyala) | lewat saat padam, atau **ketuk Shift (menghindar)** tepat saat melintas. Tersentuh = terdorong mundur + layar berkedip |
| 5 | 2752–2912 | reruntuhan 3 tile + fragmen arsip opsional di atasnya | lompat ganda (Alya ikut naik) |
| N | 3168 | pemicu peringatan Nara (aktif setelah terminal) | – |
| P | 3376 | pintu ruang dekontaminasi | terbuka setelah peringatan Nara saat Aksa mendekat (diatur `adegan3_dekontaminasi.gd`) |

## Urutan terminal
1. [E] → AKSA "Terminal ini masih memiliki daya." / NARA "Coba sentuh panelnya…" (gerak terkunci).
2. Gelang menyala, **aksara emas menjalar** dari tangan Aksa ke panel (1,9 dt), terminal berganti ke versi menyala, cahaya ceruk naik.
3. Layar holografis di atas terminal mengetik **CATATAN LOG 442** (isi kutipan dari naskah).
4. Nara bergeser ke kiri bawah (gelembung tidak menutupi layar log). NARA membaca Log 442 / AKSA.
5. Alya berjalan ke brankar kosong & menghadapnya → ALYA "Membayangkan hidup…" → menoleh ke Aksa → ALYA "Ugh, maaf maaf…" / AKSA / ALYA / AKSA.
6. NARA (tertawa kecil: Nara memantul 2× & menyala sesaat) / AKSA (heran).
7. NARA (terdiam sejenak: berkedip + jeda 1,4 dt) "Tentu saja…". Gerak dibuka, layar log memudar.
8. HUD: "Menuju ruang dekontaminasi". Di pemicu N: NARA "Ada pergerakan di ruang dekontaminasi di depan. Hati-hati, Aksa, Alya."

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Kontrol diserahkan; lorong remang, lampu neon berkedip mati-nyala | `neon_kedip.gd`: kedip acak + bunyi neon; dinding digelapkan |
| ✅ | Koridor dipenuhi brankar medis berkarat | 6 brankar (dekor, tumpukan, brankar kosong) |
| ✅ | Prompt [E] di terminal usang; AKSA / NARA (Resonansi) | `objek_interaktif.gd` + prompt E |
| ✅ | Aksa menempelkan tangan, aksara emas menjalar, layar menampilkan log | kilat gelang + `aksara_emas.gd` + layar log diketik |
| ✅ | NARA Log 442 / AKSA | persis naskah |
| ✅ | ALYA (melihat-lihat brankar kosong) … (menoleh ke Aksa) | Alya berjalan ke brankar kosong lalu berbalik; baris dipecah dua gelembung di titik menoleh |
| ✅ | AKSA (tersenyum kecil) / ALYA / AKSA | persis naskah; ekspresi ➖ |
| ✅ | NARA (tertawa kecil secara holografis) | Nara memantul & menyala |
| ✅ | AKSA (heran) / NARA (terdiam sejenak) | jeda + kedip sebelum baris Nara |
| 🟡 | NARA "…Ada pergerakan di ruang dekontaminasi di depan. Hati-hati, Aksa, Alya." | kalimat terakhir Nara dipindah ke pemicu dekat pintu (sesuai denah yang disetujui); kata-kata tidak diubah |
| ✅ | (fungsi naskah) melompat dan menghindar rintangan | rintangan 1, 2, 4, 5; menghindar = ketuk Shift |

Semua 13 gelembung dialog dicek otomatis: persis teks naskah.

## Teks BUKAN dari naskah
- HUD: "Periksa terminal yang masih menyala" (muncul saat mendekati ceruk), "Menuju ruang dekontaminasi".
- Nara saat Aksa jatuh ke lubang: "Lubangnya terlalu lebar. Coba lompat dua kali, Aksa." (`bab1_fasilitas.gd`).
- Petunjuk Nara bila Aksa diam lama dekat terminal: "Terminal itu masih menyala samar." / "Dekati terminal lalu tekan E." (meta `petunjuk` node `Koridor/Terminal`).
- Fragmen arsip opsional "FRAGMEN ARSIP: Jadwal Sif Sektor Bawah" (judul & isi). Penghitung Bab 1: 2 fragmen (yang kedua untuk Adegan 4).

## Mekanik bersama yang ditambahkan (ditandai `# ditambah dengan bantuan AI`)
- `Script/player.gd`: **Shift ketuk = menghindar** (360 px/dt selama 0,22 dt, jeda 0,45 dt, sprite transparan, bunyi `dash`), **Shift tahan = lari** (mulai setelah 0,18 dt). `dorong_mundur(dari_x)` untuk rintangan/mutan: terdorong + kilat, tanpa HP. Sinyal `menghindar_dimulai` dan flag `menghindar` (dipakai Adegan 4 untuk Perfect Dodge).
- `Umum/Alya/alya_pendamping.gd`: `pergi_ke(x)` / `lepas_arahan()` / `hadap_paksa` untuk arahan adegan; perbaikan menyusul Aksa ke lantai lebih tinggi (lompatan kedua memakai kaki Alya, zona tenang tidak berlaku bila beda lantai, cadangan "macet" → menyusul). Uji Bab 3 (`uji_alya.gd`, `uji_transisi.gd`) tetap lolos.
- `Umum/Arsip/arsip.gd`, `fragmen_arsip.gd`: penghitung per bab (`bab = "bab1"`/`"bab3"`).

## Kredit & pengolahan gambar (tanpa AI)
| Gambar | Asal | Pengolahan |
|---|---|---|
| `Gambar/percikan.png` | Plasma Electric Effect Animations — "Loop Electrical Charging" (Reactorcore, CC0) | 9 frame disusun satu lembar & dijadikan abu-abu terang; di Godot diberi warna kuning |
| `../Gambar/panel_dinding.png`, `panel_peringatan.png`, `balok_plafon.png`, `pita_bahaya.png` | Tech Base Modules (Reactorcore, CC0) | disalin; diulang & digelapkan di Godot |
| terminal, kusen & daun pintu, lampu neon | dari `Bab3_KotaAnanta/GedungHunian/` (Tech Base Modules; Indoor Office Appliances) | dipakai ulang |
| batu, lempeng, peti | `CityRuins/Props/props_urban.png` (Reactorcore) | AtlasTexture |
| fragmen | `Umum/Arsip/fragmen_arsip.tscn` (Hexagonal Gemstones, binarystep) | dipakai ulang |

Bentuk digambar script: **brankar** (`Gambar/brankar.png`, `brankar_sobek.png`, digambar `buat_gambar_bab1.py` — tidak ada aset CC0 brankar), **aksara emas menjalar** (garis & titik, bukan huruf aksara), panel layar log (ColorRect + Label), kabel (Line2D), akar plafon (Line2D bertekstur).

## Slot tim
- Sprite brankar medis berkarat (ganti `Gambar/brankar*.png`, ukuran ±56×30).
- Huruf aksara emas: isi `tekstur_tim` di `aksara_emas.gd` (PNG ±8–12 px).
- Animasi tangan Aksa menempel ke panel; ekspresi tersenyum/heran.
- Animasi menghindar Aksa (sekarang sprite jalan + transparan).
