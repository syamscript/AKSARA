# SPEK Bab 1 Adegan 5: Pintu Rimba (gameplay lalu sinematik, Akses Lift Niskala)

Dibuat dengan bantuan AI (Claude); silakan direvisi tim.
Scene: `Bab1_GerbangKhatulistiwa/bab1_fasilitas.tscn` (x 6080–8448), script `adegan5_pintu_rimba.gd` pada node `Adegan5`.
Node level: `Rimba` (lorong, ruang gerbang, panel, pijakan akar, simpul, gerbang) dan `Hutan` (di balik gerbang).
Puzzle: **Opsi 2 "Jalur Akar"** (dipilih pengguna dari `denah_adegan5.png`).

## Tata letak
- Pintu di ujung aula (x 6048) terbuka setelah Adegan 4 selesai (`Adegan4.adegan5_siap = true`) → lorong pendek (x 6080–6336).
- Ruang gerbang (x 6336–6976, plafon tinggi 16 tile). Panel besar di x 6440; akar jalur energi merambat dari panel ke 4 simpul.
- Tiga **pijakan akar** satu arah (bisa dilompati dari bawah): A (atas y 556), B (y 470), C (y 384). Tiap pijakan ±85 px di atas
  sebelumnya → perlu **lompat ganda** (diajarkan di Adegan 2).
- Simpul: 1 di lantai (x 6560), 2 di atas pijakan A, 3 di atas B, 4 di atas C dekat bingkai gerbang.
- Gerbang: bingkai lengkung 288×288 px (x 6976–7264), lubang 144×216, dua daun pintu, lumut, 5 akar bercahaya hijau melilit.
- Hutan Rimba Niskala (x 7264–8448): dua lapis siluet hutan, 7 pohon, semak, 5 cahaya biru-hijau, partikel kunang. Gelap sampai gerbang terbuka.

## Alur
1. Masuk ruang gerbang → bilah sinematik. NARA / AKSA "Panelnya mati total." / ALYA "Biar kulihat." → Alya berjalan ke panel & jongkok memeriksa kabel (*) → ALYA "Kabel fisiknya terputus…" / AKSA "Biar aku yang coba.". Alya berjaga di samping panel.
2. Prompt naskah **"[E] Interaksi"** di panel. Tekan E → energi Resonansi terisi (**35 dt**, bar "RESONANSI" di atas layar). Aliran energi (garis cahaya) menjalar dari panel; sebuah titik cahaya merambat ke simpul berikutnya sebagai penunjuk arah.
3. Aksa menyentuh simpul **berurutan** dengan E (hanya simpul berikutnya yang berdenyut & menampilkan prompt E). Tiap simpul: nada Resonansi, indikator di panel menyala, aliran memanjang. Energi < 8 dt: bar berkedip merah.
4. **Energi habis** = semua simpul padam, panel bisa dipakai lagi (tanpa hukuman). Nara: petunjuk (gagal ke-2 dan seterusnya: petunjuk lompat ganda).
5. Simpul 4 menyala → bunyi puzzle selesai, semua simpul terang → **akar menggeliat lalu mundur** (Line2D memendek dari ujung ke pangkal) → bingkai menyala hijau, daun gerbang bergeser masuk ke tiang → hutan menyala perlahan (cahaya, partikel, ambience hutan).
6. Layar berkedip hitam sebentar; Aksa & Alya berdiri di ambang gerbang menatap hutan. ALYA (terpana) / NARA / AKSA / NARA.
7. Adegan emosional (bisa dilewati: **tahan E**): Aksa menoleh ke Alya; bahu Alya bergetar (*) … ALYA (suara pecah) → **Alya terduduk** (*) → Aksa merapat & **berlutut memeluk** (*) → AKSA → Nara bergeser menjauh & meredup → NARA berbisik → tangis mereda (getar berkurang), keduanya berdiri.
8. AKSA (menggenggam Sword Saber: bilah menyala) / ALYA → berjalan berdampingan masuk hutan → layar hitam; musik Bab 1 memudar, **`bab2_rimba_niskala.ogg`** masuk pelan → kartu **"BAB 1 SELESAI"** (Fragmen Arsip n/2, tombol Ulangi Bab 1 / Kembali ke Menu).

(*) Ekspresi yang belum ada sprite-nya diganti cara sederhana: **getar** = sprite Alya bergoyang beberapa piksel;
**jongkok/terduduk/berlutut** = sprite dipendekkan dengan kaki tetap di lantai; **pelukan** = Aksa merapat & merendah di samping Alya.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Tiba di ujung fasilitas: gerbang besar berlumut tebal & akar bercahaya hijau | bingkai Tech Base + lumut + 5 akar berpendar (berdenyut) |
| ✅ | Panel besar dengan empat simpul energi yang mati | panel + 4 indikator abu-abu |
| ✅ | NARA / AKSA / ALYA (memeriksa kabel di bawah panel) / AKSA | persis naskah; kalimat Alya dipecah di titik arahan "(Alya memeriksa kabel-kabel…)" |
| ✅ | Prompt [E] Interaksi | teks prompt persis naskah |
| ✅ | Resonansi mengarahkan aliran energi menyusuri empat simpul dalam waktu terbatas | Opsi 2 Jalur Akar, 35 dt, berurutan |
| ➖ | "mirip mekanik puzzle di prolog" | Prolog belum dibuat; mekanik dibuat mandiri |
| ✅ | Keempat simpul menyala terang | simpul & aliran diperterang |
| ✅ | Akar melonggar & bergerak mundur seolah memiliki nyawa | akar menggeliat lalu memendek ke pangkal |
| ✅ | Gerbang terbuka perlahan, hutan bercahaya biru-hijau | daun bergeser 2,4 dt; hutan terang 3,5 dt |
| ✅ | ALYA (terpana) / NARA / AKSA / NARA | persis naskah |
| ➖ | Bahu bergetar hebat, mengepalkan tangan | getar sprite; kepalan tangan belum ada (slot tim) |
| ✅ | AKSA / ALYA (mengusap mata, memaksakan senyum) | persis naskah; ekspresi ➖ (getar berhenti, Alya melangkah ke hutan) |
| ✅ | AKSA (menahan lengan Alya) | Aksa melangkah ke sisi Alya; Alya menoleh |
| ✅ | ALYA / AKSA (lembut namun tegas) | persis naskah |
| ➖ | Pertahanan runtuh, air mata tumpah | getar makin kuat |
| ✅ | ALYA (suara pecah) → jatuh terduduk, menutup wajah | dialog persis; terduduk (*) |
| ✅ | ALYA (terisak hebat) | persis naskah |
| ➖ | Aksa berlutut memeluk Alya | Aksa merapat & merendah (*) |
| ✅ | AKSA (mengelus punggung) | persis naskah |
| ✅ | Nara memperhatikan dari proyeksi gelang, sedih | Nara bergeser menjauh & meredup |
| ✅ | NARA (berbisik lirih pada dirinya sendiri) | persis naskah |
| ✅ | Tangis mereda, Aksa membantu Alya berdiri | getar mereda 2,5 dt, keduanya berdiri |
| ✅ | AKSA (menggenggam Sword Saber) / ALYA | bilah menyala; persis naskah |
| ✅ | Melangkah berdampingan masuk hutan, layar memudar hitam | ✅ |
| ✅ | Musik melankolis → tekstur organik menenangkan namun misterius | lagu Bab 1 memudar, `bab2_rimba_niskala.ogg` masuk |

19/19 baris dialog cocok persis dengan naskah (dicek otomatis).

## Teks BUKAN dari naskah
- HUD: "Alirkan Resonansi ke empat simpul (n/4)"; bar "RESONANSI".
- Petunjuk layar: "Ikuti aliran di akar: sentuh simpul 1-4 dengan [E] sebelum energi habis".
- Nara saat gagal: "Resonansinya terputus. Kembali ke panel dan coba lagi, Aksa." / "Naik lewat akar-akar itu. Lompat dua kali, lalu sentuh simpulnya berurutan."
- Petunjuk Nara di panel (saat Aksa diam lama): "Panel itu butuh lonjakan daya dari Resonansimu." / "Dekati panel lalu tekan E."
- Kartu penutup: "BAB 1 SELESAI", "Gate of Equator", "Fragmen Arsip: n / 2", tombol "Ulangi Bab 1" / "Kembali ke Menu" (mengikuti penutup Bab 3).

## Kredit & pengolahan gambar (tanpa AI)
Dibuat ulang dengan `alat_bantu/buat_gambar_adegan5.py`.
| Gambar (`Adegan5_PintuRimba/Gambar/`) | Asal | Pengolahan |
|---|---|---|
| `gerbang_bingkai.png`, `gerbang_bingkai_nyala.png` | Tech Base Modules (Reactorcore, CC0), solid 1 & 32 | diskala 3 di Godot |
| `gerbang_daun_kiri/kanan.png` | Tech Base Modules, solid 6 (pintu ledak) | dibelah dua, ditinggikan 66→72 px |
| `panel_rimba.png`, `simpul_nyala.png`, `simpul_mati.png` | Tech Base Modules, bg 23 & bg 5 | simpul mati = versi abu-abu |
| `hutan_jauh.png`, `hutan_tengah.png` | Legacy-Fantasy High Forest (Anokolisa, aset tim) `Trees/Background.png` | potongan disusun berjajar; di-tint biru-hijau di Godot |
| `pohon_rimba.png`, `pohon_siluet.png` | Legacy-Fantasy `Trees/Green-Tree.png` | dipotong; di-tint |
| `semak.png`, `lumut.png` | Legacy-Fantasy `Assets/Tree-Assets.png` | dipotong; lumut = semak hijau tua di-tint |
| akar | `Bab1_GerbangKhatulistiwa/Gambar/kulit_akar.png` (Nature Props, Reactorcore, CC0) | Line2D bertekstur, di-tint hijau |

Bentuk digambar script: akar (Line2D dua lapis + lapisan pendar), garis aliran energi, kabel panel, bar energi,
partikel kunang (tekstur `cahaya_radial`).

## Slot tim
- Animasi Alya: bergetar/menangis, mengusap mata, terduduk menutup wajah, berdiri; animasi Aksa berlutut & memeluk; Aksa menggenggam saber.
- Ekspresi Nara sedih. Sprite akar/gerbang khusus Rimba bila tim punya.
- SFX akar bergerak (sekarang `wood_creak_01.wav`) & gerbang (`blast_door.wav`).
