# SPEK Prolog (Bab 0) — "The Child Beneath the World"

Sumber cerita: naskah Prolog (storyline & script dialog, GDD v1.2). 7 adegan: 2 pembuka berupa **layar teks** (keputusan tim 6 Des 2026, karena aset tokoh belum ada), 4 gameplay, 1 sinematik penutup.
**Tanpa pertarungan** (sesuai naskah; Fight Mode hanya di Bab 1). Dialog dipakai persis naskah.

## Rencana scene
| Scene | Adegan | Status |
|---|---|---|
| `prolog_inti.tscn` | 1 Inti Aksara (3170), 2 Pulang (Dermaga Saranjana) — **layar teks gaya 1** (layar hitam, mesin tik, nama berwarna; [E] lanjut, tahan [E] = lewati). Mesin `Umum_Prolog/layar_teks.gd`, isi `Adegan1_IntiAksara/adegan1_teks.gd`, `Adegan2_Pulang/adegan2_teks.gd` | ✅ 6 Des 2026 |
| `prolog_saranjana.tscn` | 3 Kapsul Observasi, 4 Koridor Sektor 07 | tahap 1 ✅ |
| `prolog_saranjana.tscn` (lanjutan) | 5 Ruang Artefak, 6 Dek Tambat-9 | tahap 2 ✅ |
| `prolog_saranjana.tscn` (lanjutan) | 7 Turun (lift Tambat-9) → Bab 1 Adegan 1 | tahap 3 ✅ |

Alur game: Menu [Mulai] (`Script/opening.gd`) → `prolog_inti.tscn` (Adegan 1–2) → `prolog_saranjana.tscn` (Adegan 3–7)
→ Bab 1 Adegan 1 (kabin lift jatuh = sambungan langsung). Tanda `Engine.meta "prolog_selesai"` membuat tutorial Bab 1
melewati kontrol dasar yang sudah diajarkan Prolog. Adegan 1–2 kini dibaca pemain sendiri (tiap baris menunggu [E]);
[E] mempercepat baris, tahan [E] melewati.

## Keputusan tim (5 Des 2026)
| Hal | Keputusan |
|---|---|
| Tokoh Aron, Dr. Sagara, penjaga (Adegan 4 & 6) | Adegan 1–2 jadi layar teks (tanpa tokoh). Adegan 3–7: **sprite tim** (lembar NPC `Umum_Prolog/Gambar/Tokoh/npc_tim.png`, 6 Des 2026) lewat `frames_tim` di `Umum_Prolog/siluet_tokoh.gd`: Aron (diam & lari), Sagara (diam; jalan memakai diam), penjaga bot. Sagara/Aron "terluka" dari naskah belum digambar |
| Mutan | **Bot terinfeksi** (keputusan tim 6 Des 2026, menggantikan "tubuh manusia yang ditumbuhi akar"): bot dari lembar NPC tim diwarnai ulang toska/karat (`Umum_Prolog/Gambar/Mutan/`) lewat `frames_tim` di `Umum_Prolog/mutan_akar.gd`; cahaya serat toska & mata merah, tanpa garis akar. Mekanik (patroli, ceruk, menerjang, ditembak Aron) tidak berubah |
| [S] Jongkok & [W] Panjat (belum ada di `Script/player.gd`) | **diganti di Prolog**: bersembunyi di ceruk dengan [E]; ventilasi dicapai dengan lompat ganda. `player.gd` tidak diubah |
| Adegan 7 (naskah belum punya dialog) | sinematik tanpa dialog: lift turun menembus awan, judul AKSARA, lanjut ke Bab 1 |
| Tombol [Mulai] | diarahkan ke Prolog; tutorial kontrol dasar pindah ke Prolog (Bab 1 tetap mengajarkan lari, baca fragmen, jurnal) |
| Tahun | ekspedisi 3170 (naskah Adegan 2 menulis "3168"/"31670" → dipakai 3170) |

## Koordinat level (tahap 1–2)
1 tile = 32 px, lantai y 640, kaki Aksa = posisi Player + (70, 142). Kamera: x −96..6480, y 0..768.
Gravitasi proyek 2300: satu lompatan ±66 px, lompat ganda ±130 px (pijakan 3 tile = 96 px butuh lompat ganda).
| x | Bagian |
|---|---|
| 0–1088 | Kamar observasi (plafon y 352): kapsul x 150, ranjang & goresan x 280–330, interkom x 410, kaca x 500–760, terminal x 860, panel pintu x 1040, pintu x 1120 |
| 1152–1500 | Koridor rusak: kabel memercik x 1290, tumpukan brankar x 1430 (lompat), jendela retak x 1500–1700 |
| 1730–2260 | Patroli mutan (x 1790–2250), ceruk x 1900 & 2150, titik cek x 1730 |
| 2304–2912 | Reruntuhan 3 tile = lantai ventilasi (y 544), jendela ke tiang tambat x 2560 |
| 3020–3330 | Mutan menerjang (QTE [Shift]), Aron, ceruk Aron x 3330 |
| 3660 | Pintu pembatas besi (jatuh) |
| 3936 | Pintu Sayap Artefak (terbuka saat Aksa datang) |
| 4032–5376 | Ruang Artefak (plafon y 256): sel cadangan x 4220, kotak kaca x 4520, simpul lantai x 4760, konduit bawah x 4864–4991 (y 544, simpul x 4928), konduit atas x 5056–5183 (y 448, simpul x 5120), pintu dek x 5408 |
| 5440–6304 | Dek Tambat-9 (platform tipis, tanpa plafon): pemicu langit x 5500, tengah dek x 5880, lorong samping x 6110, tuas x 6286 |
| 6304–6400 | Lift kargo (x 6352), tiang tambat x 6400+ |

Uji: `alat_bantu/uji_prolog_tahap1.gd` (Adegan 3–6; headless atau xvfb untuk foto).

## Keputusan tim 6 Des 2026: efek Resonansi
Garis zigzag kuning di lengan Aksa (Adegan 3 panel pintu, Adegan 5 kotak kaca & membawa arus) diganti `Umum_Prolog/efek_resonansi.gd`:
cincin cahaya emas di telapak, empat titik aksara mengorbit, guratan aksara berdenyut ke arah siku, serbuk cahaya naik.
Efek mengikuti arah hadap Aksa saat membawa arus.
