# Pembagian folder per bab

| Folder | Bab | Isi |
|---|---|---|
| `Bab2_RimbaNiskala/Balairung/` | Bab 2 - Noetic Jungle (akhir bab) | Prototipe puzzle Balairung Lima Nadi (THE LAST CONSENSUS): 5 hologram, gerbang, lorong ke Kota Ananta. Scene: `balairung_lima_nadi.tscn` |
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

Catatan: Nara dan Alya saat ini masih dipasang di level Bab 3 (`GedungHunian/dekor_ananta.tscn`) dan di Balairung.
Saat scene Prolog/Bab 1 dibuat, cukup instance `Umum/Nara/nara.tscn` dan `Umum/Alya/alya_pendamping.tscn` di sana
(atau jadikan autoload).
