# SPEK Bab 2 Adegan 1: Ambang Kanopi (sinematik ke gameplay, Gerbang Rimba Niskala)

Scene: `Bab2_RimbaNiskala/bab2_rimba.tscn` (Hulu) (x 0–1150), script `adegan1_ambang_kanopi.gd` pada node `Adegan1`.
Naskah: `STORYLINE_BAB2_RIMBA_NISKALA.md` Adegan 1. Denah: `Dokumen/denah_1_hulu.png` (disetujui pengguna).
Masuk dari Bab 1: kartu "BAB 1 SELESAI" kini punya tombol **Lanjut ke Bab 2** (`adegan5_pintu_rimba.gd`, export `scene_bab2`).

## Tata letak
- Gerbang Rimba (bingkai & daun Tech Base yang sama dengan Bab 1, dilihat dari sisi hutan) di x 0–288, tertanam di dinding batu.
  Daun gerbang **menutup** di awal adegan; penghalang gerbang aktif sesudahnya (tidak bisa kembali ke Bab 1).
- Hutan: lantai berumput (x 0–1500), 3 pilar logam (x 430, 860, 1290) dililit batang & akar, latar dua lapis hutan,
  8 pohon tinggi yang puncaknya "ditelan" kubah, kubah batu dengan stalaktit (y < 200), akar bercahaya di dinding,
  jamur/lavender/koral bercahaya, spora melayang, tetesan air dari kubah.
- Daun bercahaya (`DaunBercahaya`, x 560): menutup saat Aksa/Alya mendekat, membuka lagi 5 dt setelah ditinggal.

## Alur
1. Layar hitam (bilah sinematik). Bunyi gerbang menutup (`blast_door.wav`) + daun gerbang bergeser menutup, nada panjang
   (`resonance_note_1.wav` diperlambat) memudar, lalu suasana hutan masuk: `amb_overgrown_loop` (dedaunan),
   `amb_underground_hum_loop` (dengung mesin jauh), tetesan air, dan lagu `bab2_rimba_niskala.ogg` pelan.
2. Layar terang; kamera mengikuti Aksa berjalan dari ambang gerbang (Alya mengikuti). Kamera mundur (zoom 0,62)
   menampilkan hutan & kubah batu, kartu judul **BAB 2 / RIMBA NISKALA**.
3. Alya berjalan ke daun bercahaya, condong (*) — daun menutup perlahan. ALYA / AKSA / ALYA.
4. Aksa menoleh ke pilar & akar; gelang berkedip lemah 3× (cahaya lengan berdenyut). Dialog AKSA … ALYA (13 baris).
5. Alya melonjak kecil (*), menoleh ke Aksa; gelang berkedip; getar kecil (*) — senyum meredup. ALYA / AKSA / NARA.
6. Kontrol ke pemain. Tujuan **"Capai Menara Pemeliharaan"**; petunjuk **"[A/D] Bergerak [Space] Melompat"** 4 dt.
Seluruh sinematik bisa dilewati: **tahan E** (keadaan akhir: gerbang tertutup, Aksa x 470, daun tertutup).

(*) Ekspresi yang belum ada sprite-nya diganti cara sederhana (slot animasi tim): mengangkat tangan = sprite Alya condong
sedikit; tersenyum kecil = lonjakan 3 px; senyum meredup = getar kecil + jeda.

## Checklist naskah
| | Arahan / dialog | Implementasi |
|---|---|---|
| ➖ | Layar hitam, tangis Alya yang mereda terdengar samar | layar hitam ✅; tidak ada rekaman tangis di SFX → getar sprite Alya mereda 4,5 dt (**slot SFX tim**) |
| ✅ | Suara mesin gerbang menutup di belakang mereka | `blast_door.wav` + daun gerbang menutup |
| 🟡 | Musik Bab 1 berakhir pada satu nada panjang | nada `resonance_note_1` diperlambat 0,5× lalu memudar (lagu Bab 1 sudah berhenti di akhir Bab 1) |
| ✅ | Suara tetesan air dan dengung organik mengambil alih | tetesan (bunyi buatan script) + `amb_overgrown_loop` + `amb_underground_hum_loop` |
| ✅ | Kamera mengikuti Aksa & Alya melewati gerbang | kamera sinematik mengikuti, lalu mundur |
| ✅ | Batang pohon melingkari pilar logam, akar bercahaya di dinding, spora melayang, kubah menelan kanopi, cahaya biru-hijau | pilar MegaBot + batang + akar Line2D, akar berpendar, partikel spora, kubah & stalaktit, cahaya PointLight biru-hijau |
| ➖ | Alya berhenti, menatap, mengangkat tangan menyentuh daun | berhenti & menghadap daun ✅; angkat tangan = condong (*) |
| ✅ | Daun menutup perlahan saat jarinya mendekat | `daun_bercahaya.gd` (1,6 dt) |
| ✅ | ALYA / AKSA / ALYA | persis naskah |
| ✅ | Aksa memperhatikan akar ke pilar; cahaya di lengannya berdenyut lemah | Aksa menoleh ke pilar, kamera ke pilar, gelang berkedip 3× |
| ✅ | AKSA / NARA / AKSA / NARA / ALYA / NARA / AKSA / NARA / ALYA / NARA / ALYA / AKSA / ALYA | persis naskah |
| ➖ | Alya tersenyum kecil, ekspresi lebih ringan | lonjakan kecil (*) |
| ➖ | Melihat gelang komunikasi Aksa, senyum meredup | menoleh ke Aksa, gelang berkedip, getar kecil (*) |
| ✅ | ALYA / AKSA / NARA | persis naskah |
| ✅ | Kontrol ke pemain, tujuan "Capai Menara Pemeliharaan" | ✅ |
| ✅ | Prompt [A/D] Bergerak dan [Space] Melompat singkat | petunjuk layar 4 dt |

**16/16 baris dialog Adegan 1 cocok persis dengan naskah** (dicek otomatis `alat_bantu/cek_dialog_bab2.py`).

## Teks BUKAN dari naskah
- Kartu judul "BAB 2" / "RIMBA NISKALA" (mengikuti kartu judul Bab 1 & 3).
- Petunjuk gabungan "[A/D] Bergerak    [Space] Melompat" (isi dari naskah, digabung satu baris).
- Tombol "Lanjut ke Bab 2" di kartu penutup Bab 1.

## Kredit & pengolahan gambar (tanpa AI)
Gambar baru dipotong dengan `alat_bantu/buat_gambar_bab2.py` ke `Bab2_RimbaNiskala/Umum_Bab2/Gambar/` (hanya crop; stalaktit dibalik vertikal):
| Gambar | Asal | Pengolahan |
|---|---|---|
| `tanah_atas/isi/isi_atas/ujung_*/tepi_*.png` | Legacy-Fantasy High Forest (Anokolisa, aset tim) `Assets/Tiles.png` | dipotong per ubin 16 px; diulang & diwarnai biru-hijau di Godot (skala 2) |
| `jamur_*`, `lavender`, `koral`, `koral_bunga`, `daun_lebar` | Legacy-Fantasy `Assets/Tiles.png` | dipotong; diwarnai biru-hijau/ungu, `light_mode` unshaded (bercahaya) |
| `batu_lumut_*`, `stalaktit_1/2` | Legacy-Fantasy `Assets/Props-Rocks.png` | dipotong; stalaktit = batu tegak dibalik vertikal |
| `batang_pohon`, `cabang_akar` | Legacy-Fantasy `Assets/Tiles.png` | dipotong |
| gerbang, panel, simpul, latar hutan, pohon, semak, lumut | dipakai ulang dari `Bab1_.../Adegan5_PintuRimba/Gambar/` | lihat SPEK Bab 1 Adegan 5 |
| pilar logam | `Bab3_.../Adegan4_.../Gambar/pipa_besar.png` (MegaBot Areas Pack 1, ansimuz, CC0) | diskala & diwarnai |
| kulit akar | `Bab1_.../Gambar/kulit_akar.png` (Nature Props, Reactorcore, CC0) | tekstur Line2D |

Bentuk digambar script: akar (Line2D dua lapis + pendar), partikel spora & tetesan (`cahaya_radial`), gradasi latar & jurang (GradientTexture2D).
Bunyi dibuat script: tetesan air (`Umum_Bab2/bunyi_tetesan.gd`).

## Slot tim
- Animasi Alya: mengangkat tangan menyentuh daun, tersenyum, menangis mereda. SFX isak tangis samar.
- Sprite daun bercahaya yang menutup (sekarang sprite koral dipendekkan), sprite akar/pilar khusus Rimba Niskala.
- SFX tetesan air rekaman (pengganti bunyi buatan script).

## Fragmen arsip (tambahan, BUKAN dari naskah)
- `FragmenHulu` x 1250, y 640 (lantai hutan, antara pilar 2 dan 3): "FRAGMEN ARSIP: Catatan Petugas Taman", ikon tanaman kristal (`fragmen_6.png`), `bab = "bab2"`.
