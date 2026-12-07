# Pembagian folder per bab

| Folder | Bab | Isi |
|---|---|---|
| `Bab0_Prolog/` | Prolog (Bab 0) - The Child Beneath the World | Sinematik `prolog_inti.tscn` (Adegan 1–2) + level Saranjana 3187 `prolog_saranjana.tscn` (Adegan 3–7). Dibuka tombol [Mulai]. Generator: `alat_bantu/buat_tscn_prolog.py`, ubin: `alat_bantu/buat_prolog_tile.gd`. Rencana & keputusan: `SPEK_PROLOG.md` |
| `Bab0_Prolog/Adegan1_IntiAksara/` | Prolog (Adegan 1) | Layar teks `prolog_inti.tscn`: ekspedisi 3170, tujuh kapsul, The Architect, Aron membawa bayi. Lihat `SPEK_ADEGAN1.md` |
| `Bab0_Prolog/Adegan2_Pulang/` | Prolog (Adegan 2) | Sinematik dermaga Saranjana, nama "Aksa", montase 17 tahun. Lihat `SPEK_ADEGAN2.md` |
| `Bab0_Prolog/Adegan3_KapsulObservasi/` | Prolog (Adegan 3) | Bangun di kapsul observasi, interkom Dr. Sagara, kaca observasi & terminal (opsional), Resonansi pertama membuka pintu, bisikan "Subjek 07". Lihat `SPEK_ADEGAN3.md` |
| `Bab0_Prolog/Adegan4_KoridorSektor07/` | Prolog (Adegan 4) | Koridor rusak, bersembunyi di ceruk dari mutan berpatroli, ventilasi (lompat ganda), [Shift] menghindar, Aron & kisah ekspedisi, pintu pembatas. Lihat `SPEK_ADEGAN4.md` |
| `Bab0_Prolog/Adegan5_RuangArtefak/` | Prolog (Adegan 5) | Kotak kaca berisi Nara yang tertidur, Nara bangun, puzzle tiga simpul (bawa arus dari sel cadangan, [R] sorot jalur). Lihat `SPEK_ADEGAN5.md` |
| `Bab0_Prolog/Adegan6_DekTambat9/` | Prolog (Adegan 6) | Langit fajar, konfrontasi Dr. Sagara, Aron & Alya, mutan naik ke dek, gelang lima nama, pintu lift menutup. Lihat `SPEK_ADEGAN6.md` |
| `Bab0_Prolog/Adegan7_Turun/` | Prolog (Adegan 7) | Lift turun menembus awan, judul AKSARA, lanjut ke Bab 1. Lihat `SPEK_ADEGAN7.md` |
| `Bab0_Prolog/Umum_Prolog/` | Prolog | Pembantu adegan, siluet tokoh sementara, mutan akar, ceruk, tutorial kontrol Prolog |
| `Bab1_GerbangKhatulistiwa/` | Bab 1 - Gate of Equator | Level fasilitas karantina `bab1_fasilitas.tscn` (satu scene untuk Adegan 1-5). Alat ubin: `alat_bantu/buat_bab1_tile.gd`. Peta & audit di `Dokumen/` |
| `Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/` | Bab 1 (Adegan 1) | Sinematik Lift Tambat-9 turun di kaki tiang tambat, judul bab, Nara muncul dari gelang. Lihat `SPEK_ADEGAN1.md` |
| `Bab1_GerbangKhatulistiwa/Adegan2_ReruntuhanKarantina/` | Bab 1 (Adegan 2) | Koridor karantina: neon berkedip, brankar, rintangan tanpa HP (lubang, kabel memercik), terminal Log 442 dengan aksara emas, fragmen arsip. Lihat `SPEK_ADEGAN2.md` |
| `Bab1_GerbangKhatulistiwa/Adegan3_RuangDekontaminasi/` | Bab 1 (Adegan 3) | Ruang bundar: mutan jatuh dari ventilasi, QTE menghindar, Sword Saber dari mayat penjaga, Fight Mode latihan (TANGKIS / PUKUL / HANTAM, tanpa kalah). Lihat `SPEK_ADEGAN3.md` |
| `Bab1_GerbangKhatulistiwa/Adegan4_UjianPertama/` | Bab 1 (Adegan 4) | Aula merah: 1 mutan, Fight Mode mengetik (HINDAR = mundur lalu maju lagi, PUKUL / HANTAM; mutan tumbang di serangan ke-3). Lihat `SPEK_ADEGAN4.md` |
| `Bab1_GerbangKhatulistiwa/Adegan5_PintuRimba/` | Bab 1 (Adegan 5) | Gerbang berlumut & panel 4 simpul: puzzle Resonansi Jalur Akar (lompat ganda, batas waktu), akar mundur, hutan biru-hijau, adegan emosional Alya, penutup bab. Lihat `SPEK_ADEGAN5.md` |
| `Bab1_GerbangKhatulistiwa/Umum_Bab1/` | Bab 1 | Sistem bersama Adegan 3–5: Sword Saber (alat potong, klik kiri/K), mutan kristal, zona kurung (bilik/lubang), kabel penahan, petunjuk layar |
| `Bab2_RimbaNiskala/` | Bab 2 - Rimba Niskala | 3 scene (pilihan pengguna): `bab2_rimba.tscn` (Hulu) (Adegan 1–3), `bab2_rimba.tscn` (WilayahKolam, geser x +5400) (Adegan 4–5), `bab2_rimba.tscn` (WilayahSanctum) (Adegan 6–7). Generator: `alat_bantu/buat_tscn_bab2_hulu.py`, `buat_tscn_bab2_kolam.py`, `buat_tscn_bab2_sanctum.py` (+ `gen_bab2.py`), gambar: `alat_bantu/buat_gambar_bab2.py`. Dokumen di `Dokumen/` |
| `Bab2_RimbaNiskala/Adegan1_AmbangKanopi/` | Bab 2 (Adegan 1) | Sinematik pembuka: gerbang menutup di belakang, hutan bawah tanah & kubah batu, daun bercahaya menutup, tujuan "Capai Menara Pemeliharaan". Lihat `SPEK_ADEGAN1.md` |
| `Bab2_RimbaNiskala/Adegan2_JejakYangBerubah/` | Bab 2 (Adegan 2) | Jalur Bioluminesen: jalur runtuh, persimpangan yang berubah (terowongan tertutup, tangga akar tumbuh), puzzle Resonansi panel + 2 simpul (lintasan berhenti bergerak, jembatan akar), terminal catatan 018. Lihat `SPEK_ADEGAN2.md` |
| `Bab2_RimbaNiskala/Adegan3_MakhlukYangBelajar/` | Bab 2 (Adegan 3) ↻ | Lembah Spora: Mutan Adaptif tanpa pertarungan (silau Saber, sisi mengeras, punggung → goyah → jerat akar), pindai sisa kristal, tujuan "Selidiki Kolam Memori". Lihat `SPEK_ADEGAN3.md` |
| `Bab2_RimbaNiskala/Adegan4_KolamMemori/` | Bab 2 (Adegan 4) | Puzzle 3 simpul sesuai relief, Fragmen Memori I di Ruang Memori (laboratorium, pintu besar, 7 lingkaran). Lihat `SPEK_ADEGAN4.md` |
| `Bab2_RimbaNiskala/Adegan5_JalurDiBawahAkar/` | Bab 2 (Adegan 5) ↻ | Kawasan pemeliharaan: akar penyapu, katup uap, 2 panel + panel manual Alya, jembatan, 2 Mutan Adaptif + jerat, panel utama. Lihat `SPEK_ADEGAN5.md` |
| `Bab2_RimbaNiskala/Adegan6_SangPenjagaRimba/` | Bab 2 (Adegan 6) ↻ | Bos tanpa pertarungan "Simpul pada Jeda": hindari serangan (dorongan tanpa HP), tahan E di simpul arena saat jeda, simpul pusat di fase akhir; Penjaga berlutut. Lihat `SPEK_ADEGAN6.md` |
| `Bab2_RimbaNiskala/Adegan7_IngatanYangTertinggal/` | Bab 2 (Adegan 7) | Sinematik penutup: peta, memori terakhir, senandung, pesan sistem terputus, jalur kereta menyala; kartu "BAB 2 SELESAI" → Bab 3 (titik sambung Balairung: `scene_balairung`). Lihat `SPEK_ADEGAN7.md` |
| `Bab2_RimbaNiskala/Umum_Bab2/` | Bab 2 | Sistem bersama: level (`bab2_level.gd`), pembantu adegan (`bantu_adegan.gd`), mutan perfect reflect (`arena_reflect.gd`, `mutan_peludah.gd`, `mutan_penerjang.gd`, `spora_peludah.gd`), akar tumbuh/mundur/bergerak (`akar_tumbuh.gd`), bunyi tetesan buatan script, potongan gambar hutan (Legacy-Fantasy) di `Gambar/` |
| `Bab2_RimbaNiskala/Balairung/` | Bab 2 (prototipe, terpisah; belum masuk storyline) | Prototipe puzzle Balairung Lima Nadi (THE LAST CONSENSUS): 5 hologram, gerbang, lorong ke Kota Ananta. Scene: `balairung_lima_nadi.tscn` |
| `Bab3_KotaAnanta/CityRuins/` | Bab 3 - Jakarta City | Level City Ruins: tileset, props, background Kota Ananta, data level. Scene level tetap di `Scene/city_ruins_level.tscn` |
| `Bab3_KotaAnanta/GedungHunian/` | Bab 3 - Jakarta City | Dekorasi gedung hunian, terminal Resonansi, pintu Unit 07, kapsul, lampu, papan arsip, titik rekaman Echo, slot relief aksara |
| `Bab3_KotaAnanta/Adegan1_GerbangKota/` | Bab 3 - Jakarta City (Adegan 1) | Sinematik pembuka Kota Ananta, terowongan akar, kanal kering, jembatan bertingkat, papan holo, tujuan awal. Lihat `SPEK_ADEGAN1.md` |
| `Bab3_KotaAnanta/Adegan2_KotaTanpaPenghuni/` | Bab 3 - Jakarta City (Adegan 2) | Pengumuman kota, kendaraan berdebu, rumah keluarga + Echo Anak/Ibu (pindai Q), bingkai foto, gerbang distrik. Lihat `SPEK_ADEGAN2.md` |
| `Bab3_KotaAnanta/Adegan3_HariTerakhirAnanta/` | Bab 3 - Jakarta City (Adegan 3) | Alun-alun Arsip: 3 terminal Resonansi, monumen kristal, proyeksi sejarah Peleburan, pilar relief & patung aksara (slot tim), pantulan anak. Lihat `SPEK_ADEGAN3.md` |
| `Bab3_KotaAnanta/Adegan4_YangTersisaDariManusia/` | Bab 3 - Jakarta City (Adegan 4) | Kanal & Distrik Industri: menyelinap melewati 3 Mutan Kota (pengganti pertarungan, revisi dosen), lencana pekerja, terminal evakuasi, peta holografis. Lihat `SPEK_ADEGAN4.md` |
| `Bab3_KotaAnanta/Adegan5_SimpulYangTerputus/` | Bab 3 - Jakarta City (Adegan 5) | Menara Distribusi (scene terpisah `menara_distribusi.tscn`, masuk dari pintu blast Adegan 4): puzzle 3 simpul, percabangan, konduktor merah, platform bergerak, sinkronisasi identitas. Lihat `SPEK_ADEGAN5.md` |
| `Bab3_KotaAnanta/Adegan6_7_PusatArsip/` | Bab 3 - Jakarta City (Adegan 6 + 7) | Pusat Arsip (scene terpisah `pusat_arsip.tscn`): pilar aksara emas, pilihan A/B/C (variabel relasi), identifikasi SUBJEK AWAL, peta arsip identitas, lift arsip + relief tujuh kapsul, lorong putih, "BAB 3 SELESAI". Lihat `SPEK_ADEGAN6_7.md` |
| `Umum/Relasi/`, `Umum/Dialog/pilihan.gd` | Umum | Variabel relasi antar scene dan kotak pilihan dialog (1/2/3) |
| `Umum/Tujuan/` | semua bab | HUD tujuan (objective) |
| `Umum/Nara/` | semua bab | NARA (bola bermata): scene, gambar, script, gelombang pindai, slot cincin aksara |
| `Umum/Alya/` | semua bab | Alya pendamping (memakai `alya-right.png` milik tim) |
| `Umum/Dialog/` | semua bab | Percakapan saat gameplay (`percakapan.gd`), objek interaktif E/Q (`objek_interaktif.gd`), lapisan sinematik (bilah hitam, kartu judul, lewati), gelembung teks, aksi input E/R/Q, prompt tombol, pemicu komentar |
| `Umum/Cahaya/` | semua bab | `cahaya_radial.tres` (GradientTexture2D bawaan Godot) |

Kredit pusat semua aset: `Kredit/CREDITS.md`.

Catatan: Nara dan Alya saat ini masih dipasang di level Bab 3 (`GedungHunian/dekor_ananta.tscn`) dan di Balairung.
Saat scene Prolog/Bab 1 dibuat, cukup instance `Umum/Nara/nara.tscn` dan `Umum/Alya/alya_pendamping.tscn` di sana
(atau jadikan autoload).
