# SPEK Prolog Adegan 4: Koridor Sektor 07 (gameplay, Saranjana, 3187) — tanpa pertarungan

Scene: `Bab0_Prolog/prolog_saranjana.tscn` (x 1152–3968), script `adegan4_koridor.gd` pada node `Adegan4`.

## Alur
1. Koridor rusak: kabel memercik (x 1290, lewat saat padam atau menghindar), tumpukan brankar (x 1430, tutorial "[Space] Melompat").
   Dari balik kaca retak (x 1500–1700) mutan pincang berjalan. AKSA (berbisik) "Makhluk apa itu...?"
2. **Menyelinap** (pengganti "[S] Jongkok"): satu mutan berpatroli x 1790–2250 dengan kerucut pandang merah. Prompt
   "Dekati ceruk lalu tekan [E] untuk bersembunyi saat mutan mendekat". Ceruk x 1900 & 2150 ([E] masuk/keluar, A/D juga keluar).
   Terlihat = spanduk "MUTAN MELIHATMU", kembali ke titik cek x 1730 (tanpa HP).
3. **Ventilasi** (pengganti "[W] Panjat"): reruntuhan 3 tile (x 2304–2912, lantai y 544), tutorial "[Space] lagi di udara: Lompat Ganda".
   Jendela ke luar (x 2560): puluhan mutan memanjat tiang tambat. AKSA "Mereka tidak menuju gerbang kota…"
4. Mutan menerjang (x 3020): waktu melambat ×0,25 + prompt **[Shift] Menghindar** (naskah) → Aksa berguling. Tembakan energi,
   mutan terjungkal. Aron berlari dari ujung koridor. ARON / AKSA / ARON.
5. Gelombang kedua: Aron menarik Aksa ke ceruk (x 3330); tiga mutan lewat tanpa menoleh. Dialog panjang (persis naskah,
   termasuk "sembilan belas tahun" sesuai naskah). Raungan mendekat; Aron siaga; "Dengar. Lorong utama sudah runtuh…" … "Ayo."
6. Berlari (pemain memegang kendali, Aron menyusul di belakang). Lewat x 3720: **pintu pembatas besi jatuh** (x 3660) memisahkan
   Aron di sisi lain; gerombolan mutan dari belakang Aron. ARON / AKSA / ARON (dari balik pintu). Tujuan "Lari ke Sayap Artefak".
7. Pintu Sayap Artefak (x 3936) terbuka saat Aksa mendekat → Adegan 5.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ✅ | Koridor rusak: kabel berpercik, kaca berserakan | kabel memercik, pecahan kaca, tumpukan brankar |
| ✅ | Mutan pincang di balik kaca retak; AKSA | ✅ |
| 🔁 | Prompt [S] Jongkok, menyelinap melewati mutan | **diubah:** bersembunyi di ceruk [E] (jongkok belum ada di player.gd) |
| 🔁 | [W] Panjat ventilasi | **diubah:** naik dengan lompat ganda ke saluran ventilasi |
| ✅ | Jendela: mutan memanjat tiang tambat; AKSA | ✅ |
| ✅ | Mutan menerjang, prompt [Shift] Menghindar, Aksa terguling, tembakan energi | ✅ (waktu melambat sampai Shift ditekan) |
| ➖ | Aron: pria paruh baya, bekas luka, senapan energi, gelang komunikasi | **siluet sementara** + laras senapan; detail menunggu sprite tim |
| ✅ | ARON / AKSA ×3, gelombang kedua, berdempetan di ceruk, dialog panjang | persis naskah |
| ✅ | Pintu pembatas besi jatuh memisahkan Aron; gerombolan mutan; ARON / AKSA / ARON | ✅ |

## Teks BUKAN dari naskah
- Prompt "Dekati ceruk lalu tekan [E] untuk bersembunyi saat mutan mendekat", spanduk "MUTAN MELIHATMU".
- Tutorial "[Space] Melompat", "[Space] lagi di udara: Lompat Ganda". HUD "Cari jalan keluar dari Sektor 07", "Lari ke Sayap Artefak".
- Label "SAYAP ARTEFAK".

## Gambar
Mutan: The Guard (knekko, CC0) + akar & serat cahaya digambar script. Aron: siluet Echo (Warped City 2, CC0).
Saluran ventilasi & tiang tambat: panel poros/rel Bab 1. Langit malam: GradientTexture2D + awan CraftPix.
