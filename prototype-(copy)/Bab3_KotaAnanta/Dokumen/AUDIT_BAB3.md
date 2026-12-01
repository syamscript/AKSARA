# Audit Bab 3 · Kota Ananta (30 Nov 2026)

Dibuat dengan bantuan AI (Claude). Peta keseluruhan ada di `PETA_BAB3.png`, folder yang sama. Folder ini memakai `.gdignore`, jadi tidak diimpor Godot.

## Yang diperiksa
| Pemeriksaan | Cara | Hasil |
|---|---|---|
| Path `res://` di semua `.gd`, `.tscn`, `.tres` Bab 3 + Umum | `alat_bantu/audit_path.py` | ✅ 62 file, 0 hilang. Cincin aksara Nara memang opsional, karena slot tim |
| Semua scene & script bisa dimuat dan di-instansiasi | `alat_bantu/audit_muat.gd` | ✅ 60 file, 0 gagal (setelah revisi UX) |
| Header "Dibuat dengan bantuan AI" di setiap script | `audit_path.py` | ✅ (sebelumnya 7 script lama di `CityRuins/` belum punya header, sekarang sudah) |
| Pindah scene Adegan 4 → Menara → Pusat Arsip | `alat_bantu/uji_transisi.gd` | ✅ berpindah, tujuan HUD tersambung, Player ada |
| Rantai tujuan HUD antar adegan | baca script | ✅ sambung (lihat peta) |
| Tampilan seluruh level dan scene | `alat_bantu/render_peta.gd` → `PETA_BAB3.png` | ✅ setelah perbaikan di bawah |
| Lift Adegan 7 (masalah sebelumnya) | uji ulang lift sampai "BAB 3 SELESAI" | ✅ |

## Temuan & perbaikan
| # | Temuan | Perbaikan |
|---|---|---|
| 1 | Adegan 7: pintu lift dibuat ±170 px, sehingga lorong putih tertutup kotak abu-abu (terlihat "terpotong") | Pintu tipis 18 px. Kamera dibatasi di dalam lift. Ada dinding luar gelap yang memudar saat pintu terbuka sedikit, dan cahaya masuk dari celah |
| 2 | Error berulang saat pindah scene: coroutine `await get_tree()...` masih berjalan setelah scene lama dibuang (Adegan 1, Alya, dll.) | Semua `get_tree().create_timer` dan `await get_tree().process_frame` di script Bab 3 + Umum diganti menjadi `(Engine.get_main_loop() as SceneTree)`. Uji transisi bersih |
| 3 | Menara: pijakan antara (x 864–960) menempel di atas kusen pintu keluar | Digeser ke x 800–896. Titik kembali saat tersengat ikut diubah ke (848, 544) |
| 4 | Menara: kabel akar menutupi bingkai jendela | Dipindah ke x 460 |
| 5 | Menara: HUD tujuan tetap tampil saat sinematik jendela, tidak konsisten dengan adegan lain | HUD disembunyikan saat sinematik |
| 6 | `CityRuins/Tools/test_route_bot.gd` memuat path lama `CityRuins/Scenes/city_ruins_level.tscn` | Diganti ke `res://Scene/city_ruins_level.tscn` |
| 7 | 7 script lama `CityRuins/` tanpa tanda bantuan AI | Diberi header "script lama, silakan direvisi/diganti tim" |

## Audit ulang setelah revisi UX (lihat `REVISI_UX_BAB3.md`)
| Pemeriksaan | Hasil |
|---|---|
| `audit_path.py` | ✅ 62 file, 0 masalah |
| `audit_muat.gd` | ✅ 60 file, 0 gagal |
| `uji_transisi.gd` | ✅ Adegan 4 → Menara → Pusat Arsip |
| Adegan 4 penuh (menyelinap → zona aman → panel alarm → lencana → terminal → peta → pintu) | ✅ render sebelum/tengah/sesudah dilihat utuh |
| Adegan 6+7 penuh sampai "BAB 3 SELESAI" | ✅ |
| Pintu keluar Menara, lift Pusat Arsip | ✅ bukaan gelap, daun tidak keluar bingkai |
| Alya menyusul di 5 ruang (lorong, ruang kotak, tangga, atap, teras) | ✅ jarak ±117 px dari Aksa |

Temuan baru selama audit:
| # | Temuan | Perbaikan |
|---|---|---|
| 8 | Kabut Adegan 4 terlalu tebal: script menimpa alpha kabut menjadi 0,5–1,0 | alpha dasar disimpan di metadata, script mengalikan (±0,06) |
| 9 | Panel peta Pusat Arsip terlalu ke kanan, terpotong layar | dipindah ke (588, 232), skala 0,9 |
| 10 | Tanda arah tertutup ubin dinding gedung (z −4) | z 0 + material unshaded |
| 11 | `percakapan.gd`: tipe `kunci` tidak bisa disimpulkan (parse error) | diberi tipe `bool` |

## Audit ulang setelah revisi UX tahap 2
| Pemeriksaan | Hasil |
|---|---|
| `audit_path.py` | ✅ 62 file, 0 masalah |
| `audit_muat.gd` | ✅ 60 file, 0 gagal |
| `uji_transisi.gd` | ✅ Adegan 4 → Menara → Pusat Arsip |
| Adegan 4 kanal dua tingkat: lampu menyala = ketahuan; sekring memadamkan; sembunyi di peti; naik tangga girder (lompat ganda); lompat menyeberangi celah gagal (reruntuhan); titik simpan maju; panel alarm → lencana → terminal → peta → pintu | ✅ |
| Adegan 5 penuh sampai pintu keluar (jendela kota baru) | ✅ |
| Alya saat Aksa bolak-balik 6× | ✅ 0 lompatan, tidak berpindah sisi |
| Kamera rombongan (Aksa di lantai atas, Alya 290 px di bawah) | ✅ keduanya terlihat |

Temuan baru selama audit tahap 2:
| # | Temuan | Perbaikan |
|---|---|---|
| 12 | Alya bertabrakan dengan badan Aksa → dianggap dinding → melompat | `add_collision_exception_with(Aksa)` |
| 13 | Instance Alya/Nara di Menara & Pusat Arsip menyimpan z lama (2 / −1) sehingga perubahan z di scene asli tidak berlaku | override z dihapus |
| 14 | Bingkai relief 5–6 dan 2 lampu dinding berada di posisi lantai lama Adegan 4 | dipindah ke dinding lantai bawah kanal |
| 15 | Menyimpan level lewat `PackedScene.pack` menghapus uid dan mem-"bake" properti instance | hanya baris `tile_map_data` yang diganti di file asli |

## Catatan (bukan bug, perlu diketahui tim)
- **Jangan jalankan** `CityRuins/Tools/build_city_ruins.gd`. Alat lama ini masih menulis ke `CityRuins/Scenes/city_ruins_level.tscn`, bukan ke `Scene/city_ruins_level.tscn`, dan bisa membuat level ganda.
- **Pesan error "Controller" (`coin_ui.gd`)** hanya muncul saat uji otomatis (`godot -s`). Autoload `Controller` ada di `project.godot`, jadi game biasa tidak terpengaruh.
- **Area kosong di kota:** x 6100–6990 (antara gedung hunian dan alun-alun) dan x 7940–8320 (antara alun-alun dan kanal). Ini jalan transit tanpa isi cerita. Ruang kosong lain (lorong awal, ruang kotak, tangga gedung, teras) sekarang berisi fragmen arsip.
- **Uji otomatis per adegan** memakai teleport dan memanggil fungsi langsung. Belum ada uji yang dimainkan manual dari awal sampai akhir. Tim sebaiknya memainkan Bab 3 penuh sekali.

## ATURAN TETAP supaya tidak terulang
1. **Setiap perubahan visual:** render ulang keadaan *sebelum, tengah, dan sesudah* animasi, lalu lihat **seluruh gambar**, bukan hanya bagian yang diubah.
2. **Kamera sinematik:** batasi kamera (`limit_*`) ke ruangan aktif. Set lain di scene yang sama tidak boleh ikut terlihat.
3. **Ukuran objek:** objek seperti pintu atau penutup tidak boleh diperbesar hanya untuk menyembunyikan sesuatu. Sembunyikan lewat kamera atau dinding yang memang masuk akal.
4. **Await:** pakai `(Engine.get_main_loop() as SceneTree)`, jangan `get_tree()`.
5. **Sebelum mengirim:** jalankan `audit_path.py`, `audit_muat.gd`, dan `uji_transisi.gd`. Render ulang `PETA_BAB3.png` bila susunan berubah.
6. **Konvensi:**
   - z-index: dekor adegan −2, latar −6/−5, HUD tersembunyi saat sinematik, pemain dikunci saat sinematik.
   - Kaki pemain dihitung dari CollisionShape (kapsul).
