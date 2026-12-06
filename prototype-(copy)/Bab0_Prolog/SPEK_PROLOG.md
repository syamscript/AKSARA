# SPEK Prolog (Bab 0) — "The Child Beneath the World"

Sumber cerita: naskah Prolog (storyline & script dialog, GDD v1.2).
**Keputusan tim 6 Des 2026: seluruh Prolog berupa layar teks** (aset tokoh belum ada; teks panjang dibuat ringkas), lalu langsung Bab 1.
Versi gameplay Saranjana (Adegan 3–7, `prolog_saranjana.tscn`) dan sinematik siluet (Adegan 1–2) dihapus; tersimpan di riwayat git.

## Scene
| Scene | Isi |
|---|---|
| `prolog_inti.tscn` + `prolog_inti.gd` | memutar tiga bagian teks berurutan, lalu pindah ke `Bab1_GerbangKhatulistiwa/Adegan1_TitikJatuh/bab1_fasilitas.tscn` |
| `Adegan1_IntiAksara/adegan1_teks.gd` | Adegan 1 Inti Aksara (3170) — dialog lengkap persis naskah, arahan dari kurung siku naskah |
| `Adegan2_Pulang/adegan2_teks.gd` | Adegan 2 Pulang (Dermaga Saranjana) — dialog lengkap persis naskah, montase sebagai arahan |
| `Adegan3_7_Saranjana/adegan3_7_teks.gd` | Adegan 3–7 Saranjana 3187 — **ringkas**: baris dialog pilihan (kutipan persis naskah) + ringkasan kejadian (bukan kutipan naskah) |
| `Umum_Prolog/layar_teks.gd` | mesin layar teks gaya 1: layar hitam, mesin tik, nama berwarna, baris lama meredup |

Alur game: Menu [Mulai] (`Script/opening.gd`) → `prolog_inti.tscn` → Bab 1 Adegan 1 (kabin lift jatuh).
Kendali: [E]/[Enter]/klik = lanjut (saat mengetik: baris tampil penuh); tahan [E] = lewati seluruh Prolog ke Bab 1.
Tutorial kontrol dasar (gerak, lompat, lompat ganda, interaksi) kembali sepenuhnya di Bab 1 (`Umum_Bab1/tutorial_kontrol.gd`).

## Format naskah (`layar_teks.gd`)
`#judul` kartu judul · `~arahan` narasi abu-abu · `NAMA|teks|(catatan)` dialog · `!musik:kunci` / `!bunyi:kunci` / `!kilat:merah|putih` / `!halaman` / `!jeda:detik` isyarat suasana (BUKAN dari naskah).

## Keputusan tim
| Hal | Keputusan |
|---|---|
| Bentuk Prolog | seluruhnya layar teks gaya 1 (6 Des 2026) |
| Adegan 3–7 | dibuat singkat supaya pemain tidak bosan membaca |
| Tahun | ekspedisi 3170 (naskah Adegan 2 menulis "3168"/"31670" → dipakai 3170) |
| Pertarungan | tidak ada di Prolog (Fight Mode hanya di Bab 1) |
