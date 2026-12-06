# SPEK Prolog Adegan 6: Dek Tambat-9 (gameplay lalu sinematik, tepi Saranjana, fajar 3187) — tanpa pertarungan

Scene: `Bab0_Prolog/prolog_saranjana.tscn` (x 5440–6400), script `adegan6_dek.gd` pada node `Adegan6`.

## Alur
1. Dek terbuka ke langit fajar; di bawah lautan awan; lift kargo tergantung di tiang tambat raksasa (x 6352).
   Cahaya berubah dari gelap fasilitas ke fajar saat Aksa keluar (`prolog_saranjana.gd`). Aksa berhenti:
   AKSA "Jadi ini langit..." / NARA (persis naskah). HUD "Menuju lift kargo".
2. Aksa berjalan ke tengah dek (x 5880): kontrol dikunci saat langkah bot terdengar. Dr. Sagara + empat penjaga bersenjata
   keluar dari pintu dek. SAGARA / AKSA ×10 (persis naskah).
3. Aron & Alya muncul dari lorong samping (x 6110); senapan Aron terarah ke penjaga. ARON / SAGARA / ALYA / SAGARA / ARON.
4. Raungan: mutan memanjat naik ke dek dari tepi; penjaga panik & menembak; dek berguncang. SAGARA "Mundur ke pintu!…" /
   ARON "Sekarang, Aksa, Alya! Naik!" — Aksa & Alya didorong ke lift. AKSA / ALYA.
5. Gelang komunikasi: ARON "Pakai ini." → spanduk lima nama **RATRI · WULAN · BIMO · SEKAR · DIRGA** → ARON ×3 / ALYA
   (menangis) / NARA / ARON. Nara menyatu dengan gelang: kilat gelang + Nara menyala, spanduk **"Perangkat Komunikasi diperoleh."**
   AKSA / ARON ×6 (persis naskah).
6. Aron menarik tuas; pintu pengaman lift menutup perlahan. Aron berbalik menghadapi mutan, Sagara berlari ke tepi,
   tembakan & kilatan cahaya, pintu lift tertutup rapat. AKSA "ARON!"
7. Sementara (sampai tahap 3): layar hitam + kartu "PROLOG / Bersambung: Adegan 7 - Turun".

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Dek ke langit, angin, lautan awan, langit fajar, lift kargo di tiang tambat | ✅ (bunyi angin ➖) |
| ✅ | Aksa berhenti, pertama melihat langit; AKSA / NARA | ✅ |
| ✅ | Kontrol dikunci saat langkah bot; Sagara + 4 penjaga | ✅ (siluet sementara) |
| ✅ | SAGARA / AKSA; Aron & Alya dari lorong samping; dialog | persis naskah |
| ➖ | Aron berdarah di bahu, jas lab Sagara compang-camping | menunggu sprite tim |
| ✅ | Mutan memanjat ke dek, penjaga panik, tembakan, dek berguncang | ✅ (tanpa HP) |
| ✅↻ | Gelang berukir lima nama, kristal di gelang, Nara di atas pergelangan, notifikasi | Nara menyatu dengan gelang; 2 kalimat Aron diubah (lihat bawah) |
| ✅ | Tuas, pintu lift menutup, Aron menghadapi mutan, Sagara di tepi (tanpa suara), tembakan, kilatan, AKSA "ARON!" | ✅ |

## Teks BUKAN dari naskah
- HUD "Menuju lift kargo". Kartu sementara "PROLOG / Bersambung: Adegan 7 - Turun" (diganti di tahap 3).
- Baris "ALYA: (Menangis)" ditampilkan sebagai gelembung "...".

## Gambar
Langit fajar (GradientTexture2D), awan (CraftPix Clouds), tiang tambat & lift (Bab 1 Adegan 1), pelat dek (Tech Base).
Sagara, penjaga, Aron: siluet Echo (Warped City 2). Mutan: The Guard + akar digambar script. Alya: sprite tim.

## Keputusan tim 6 Des 2026
- **Lift kargo disamakan dengan lift Bab 1** (kontinuitas Adegan 7 → Bab 1 Adegan 1): kabin `lift_kabin.png` diperbesar 2× (192 px,
  sama dengan `bab1_fasilitas.tscn`), dicermin supaya bukaan menghadap dek; pintu pengaman `lift_pintu.png` 2× menutup bukaan penuh.
  Lift digeser ke x 6304 (ruang dalam x 6208–6352), tuas ke x 6186 di luar kabin. Aksa berdiri di x 6276 (tepat di balik pintu, tidak tertimpa pintu), Alya di x 6322; pintu menutup penuh dan buram.
- **Tali/kabel lift dihapus**; lift berjalan di **poros** seperti Bab 1: panel poros, rel kiri & kanan, kisi tiang
  (`panel_poros.png`, `rel_poros.png`, `kisi_tiang.png` Bab 1), node `Dek/Poros`, mulai sedikit di atas kabin (y 480) ke bawah sampai dasar turunan Adegan 7 (tidak menjulang ke langit).
- Karena kristal di Adegan 5 diganti Nara yang tertidur, dua kalimat Aron diubah sedikit (sisanya persis naskah):
  | Naskah | Di game |
  |---|---|
  | ARON: "Itu kristal dari Inti. Wulan menyerahkannya padaku. …" | ARON: "Itu cahaya dari Inti. Wulan menyerahkannya padaku. …" |
  | ARON: "Pasang kristalnya di gelang itu. Dia yang akan memandumu." | ARON: "Satukan cahayanya dengan gelang itu. Dia yang akan memandumu." |

## Revisi (7 Des 2026, keputusan tim)
- Spanduk "RATRI · WULAN · BIMO · SEKAR · DIRGA" (lima nama di gelang) dihapus. Lima nama tetap disebut dalam dialog.
- Pintu lift turun seperti rana dari atas bukaan dengan ukuran tetap (2x), bukan membesar dari garis tipis.
- Sesudah "ARON!" Prolog berakhir di lift: lift tersentak dan mulai turun, layar menggelap, judul AKSARA, lalu Bab 1 (`adegan7_turun.gd` → `turun_penuh = false`). Perjalanan turun 16 dt yang lama masih bisa dinyalakan dengan `turun_penuh = true`.
- Prompt "[R] Petunjuk" dari puzzle Ruang Artefak ditutup saat tiga simpul menyala (dulu terbawa sampai Dek).
