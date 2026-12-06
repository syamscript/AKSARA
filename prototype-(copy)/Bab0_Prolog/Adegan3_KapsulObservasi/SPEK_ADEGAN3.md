# SPEK Prolog Adegan 3: Kapsul Observasi (gameplay, Sektor 07, Saranjana, 3187)

Scene: `Bab0_Prolog/prolog_saranjana.tscn` (x 0–1088), script `adegan3_kapsul.gd` pada node `Adegan3`.

## Alur
1. Layar hitam, detak jantung makin cepat (bunyi detak diturunkan nadanya). Layar terang; tutup kapsul terbuka berdesis.
   Lampu darurat merah berdenyut, ledakan jauh & guncangan. Aksa keluar kapsul. AKSA (bergumam) "Ini bukan jadwal bangunku."
2. Interkom menyala: SAGARA (interkom) / AKSA (7 baris, persis naskah). Interkom putus; panel pintu berkedip merah **TERKUNCI**.
   Kendali ke pemain: tutorial "[A] [D] Bergerak", tujuan HUD "Keluar dari ruang observasi".
3. **Opsional** — kaca observasi [E]: ruang pengamatan kosong; monolog AKSA (4 baris persis naskah); kamera pengawas
   mengikuti (bunyi motor halus); panel "SUBJEK 07" berkedip; ledakan dari luar mengguncang kaca.
4. **Opsional** — terminal [E]: "LOG SEKTOR 07, HARI KE-6.940 …" dan catatan yang tidak diarsipkan (persis naskah).
5. Panel pintu [E]: panel mati (daya cadangan putus) → Aksa menempelkan telapak → **aksara emas menjalar dari telapak ke
   lengan** (Resonansi pertama), lampu ruangan berkedip serempak, panel biru "TERBUKA", pintu terbuka.
   AKSA "Apa yang barusan kulakukan?" → bisikan dari dinding SUARA "Subjek 07. Akhirnya." (layar sedikit membiru) →
   lampu kembali merah → AKSA "Siapa di sana? ...Siapa?" → raungan jauh. Tujuan "Cari jalan keluar dari Sektor 07".

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Gelap, detak jantung makin cepat, mata terbuka, tutup kapsul berdesis | layar hitam + detak, pudar, tutup kapsul naik |
| ✅ | Lampu darurat merah, guncangan, ledakan jauh, debu | lampu merah berdenyut, `ledakan_jauh()` (bunyi + guncangan) |
| ✅ | Tutorial [A/D] Bergerak | `Umum_Prolog/tutorial_prolog.gd` |
| ✅ | AKSA / SAGARA (interkom) ×7 | persis naskah |
| ✅ | Panel berkedip merah: TERKUNCI | label & layar panel |
| ✅ | Kaca observasi [E] Interaksi, pantulan, goresan hitungan hari, kamera pengawas, SUBJEK 07, monolog | opsional; pantulan = kaca transparan (➖ refleksi sungguhan) |
| ✅ | Terminal log + catatan tidak diarsipkan | opsional, persis naskah |
| ✅ | Panel pintu [E]: mati, telapak, aksara emas menjalar, lampu berkedip serempak, panel biru, pintu terbuka | ✅ |
| ✅ | AKSA / SUARA / AKSA, raungan jauh | persis naskah |

## Teks BUKAN dari naskah
- HUD: "Keluar dari ruang observasi", "Cari jalan keluar dari Sektor 07". Label panel "TERBUKA".
- Petunjuk objek (dipakai bila ada sistem petunjuk): "Kaca observasi itu memantulkan bayanganmu.", "Terminal di dinding masih menyala.", "Panel pintu itu padam. Coba sentuh panelnya."

## Gambar
Kapsul (Warped Sci-Fi Lab), monitor & neon (Indoor Office Appliances), pintu (Tech Base Modules), brankar (Bab 1).
Digambar script: goresan hitungan hari, kaca & bingkai, kamera pengawas, interkom, panel pintu, aksara emas di lengan.

## Revisi (7 Des 2026)
- Pembuka: Aksa berdiri **di dalam tabung kapsul** (kaki x 150, y 582, di balik kaca), bukan di depan dasar kapsul. Kaca naik masuk ke kepala kapsul sambil memudar, lalu Aksa melangkah turun ke lantai (x 196) dan berjalan ke x 210. Tanpa sinematik: Aksa mulai di x 196.
- Tembakan Aron: sinar **oranye** (beda dari mutan bot toska); tembakan penjaga bot: **merah** (mata bot merah). Sinar keluar dari tangan sprite tim. `siluet_tokoh.gd` → `warna_tembakan`.
