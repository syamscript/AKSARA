# SPEK Prolog Adegan 1: Inti Aksara (sinematik, Ruang Inti, tahun 3170)

Scene: `Bab0_Prolog/prolog_inti.tscn` (x 0–2600), script `adegan1_inti.gd` pada node `Adegan1`. Generator: `alat_bantu/buat_tscn_prolog_inti.py`.
Dibuka oleh tombol [Mulai]. Sinematik penuh; **tahan [E]** untuk melewati seluruh Adegan 1–2, **tekan [E]** mempercepat baris dialog.

## Alur (dialog persis naskah)
1. Layar hitam: tetes air, langkah di batu; teks "TAHUN 3170 · DASAR NUSANTARA".
2. Terowongan berakar bercahaya (x 0–800); enam anggota Ekspedisi Dirgantara berjalan dengan senter. RATRI / DIRGA / SEKAR / ARON.
3. Wulan memindai; aksara di pintu raksasa menyala satu per satu; pintu terbuka sendiri. WULAN / BIMO / WULAN.
4. Ruang Inti (x 920–1720): pilar cahaya, tujuh kapsul (enam retak berselimut akar, satu berdenyut). Nada panjang.
   SEKAR / BIMO / ARON; plat "AKSA·· 07" (WULAN / RATRI ×6); pemindai Sekar: detak jantung; rengekan & kristal berpendar; ARON.
5. Relay: SAGARA (relay) / RATRI (8 baris) → ARON / RATRI / BIMO.
6. Bimo memutus jalur: percikan, pilar & aksara menjadi merah, guncangan. SISTEM "PELANGGARAN INTI TERDETEKSI…". WULAN (salah baca).
7. THE ARCHITECT bangkit (musik `boss_architect.ogg`). RATRI / BIMO / DIRGA. Dirga menembak → lengan menyapu → potong ke hitam.
8. SEKAR membuka kapsul, menyerahkan bayi ke Aron, berbalik menghadang (kilat merah/putih). BIMO membuka lorong timur → potong.
   WULAN menyerahkan kristal ("Simpul-simpul di punggungnya…") → terhempas → potong. RATRI menghadang dengan bilah energi.
9. Aron berlari ke lorong timur; dentang & kilatan di belakang, lalu sunyi. The Architect mengejar dan **berhenti di garis cahaya
   perimeter** (x 2400). Telapak bayi berpendar emas. SISTEM "SUBJEK 07 KELUAR DARI PERIMETER…". Simpul meredup; Aron berlari ke gelap.

## Checklist naskah
| | Arahan | Implementasi |
|---|---|---|
| ✅ | Teks tahun, terowongan akar biru-hijau, enam orang, pintu berukir aksara | ✅ (akar & aksara = garis digambar script) |
| ✅ | Ruang Inti: pilar cahaya, tujuh kapsul, nada panjang | ✅ |
| ✅ | Plat "A, K, S, A … Subjek 07", detak jantung, kristal berpendar seirama tangis | ✅ |
| ✅ | Relay Sagara, Bimo memutus jalur, merah, SISTEM | ✅ |
| ➖ | The Architect: tulang logam, otot biomekanis, mata berpola aksara | **siluet sementara** (`Umum_Prolog/architect.gd`) |
| ✅ | Tim gugur "layar memotong ke siluet" | potongan layar hitam/kilat; tokoh lenyap |
| ✅ | Perimeter: Architect berhenti, telapak bayi emas, simpul meredup | ✅ |
| ➖ | Motif senandung Aron | belum ada aset musik khusus; lagu prolog dipakai di Adegan 2 |

## Teks/elemen BUKAN dari naskah
- Label plat "AKSA·· 07". Arahan dalam kurung (mis. "(berbisik)") tidak ditampilkan sebagai teks.
- Tokoh = siluet sementara (Echo, Warped City 2); bayi = bentuk sederhana (`Umum_Prolog/bayi.gd`). **Slot tim**: sprite tokoh & The Architect.
