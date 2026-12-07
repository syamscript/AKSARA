# Panduan rilis AKSARA di itch.io

Daftar kerja sebelum dan saat mengunggah game. Centang `[x]` bila selesai.

## A. Keputusan tim (tertunda)
- [x] **Font menu**: diganti Pixelify Sans (judul) + Silkscreen (menu), keduanya OFL (6 Des 2026).
- [x] **Golem**: tetap Golems Pack (MonoPixelArt), dipakai apa adanya — karena itu repo harus privat (di bawah).
- [x] **Prolog visual teks**: Adegan 1–2 jadi layar teks gaya 1 (layar hitam); Adegan 3–7 tetap gameplay.
- [ ] **Jadikan repo GitHub privat** (keputusan tim): ketentuan CraftPix Clouds, Golems Pack (MonoPixelArt),
      dan Mossy Cavern (Maaot) melarang file aslinya
      disebarkan ulang sebagai aset lepas; memakainya di game rilis boleh. Pemilik repo: Settings → General → Danger Zone →
      Change visibility → Private. Lalu Settings → Collaborators → undang anggota tim & dosen.
- [ ] **Aset praktikum** (`Assets/Character/Player/`, `Assets/Collection/`, `lorong_ananta.png`): tanyakan asalnya ke dosen/asisten,
      lalu lengkapi `Kredit/CREDITS.md` bagian 1b.

## B. Isi yang harus dilengkapi tim
- [ ] Nama anggota tim di `Kredit/daftar_kredit.gd` → `ANGGOTA_TIM` (contoh `"Nama — Programmer"`).
- [ ] Bila aset berubah, perbarui `Kredit/CREDITS.md`, `Kredit/Lisensi/`, dan `Kredit/daftar_kredit.gd` bersamaan.

## C. Ekspor dari Godot
1. Project → Export → tambah preset **Windows Desktop** dan/atau **Web**.
2. Tab **Resources** → kolom *Filters to export non-resource files/folders* isi:
   `Kredit/Lisensi/*, Kredit/CREDITS.md`
   (file `.txt`/`.md` tidak ikut ekspor tanpa filter ini; Artistic License 2.0 gamelan CDM wajib ikut tersebar).
3. Windows: ekspor ke folder `build/windows/`, lalu zip **isi** foldernya (exe + pck) dan sertakan salinan folder `Kredit/Lisensi/` + `Kredit/CREDITS.md`.
4. Web: ekspor `index.html` ke folder `build/web/`, zip isinya. Di halaman itch pilih "This file will be played in the browser".
   Bila preset Web memakai thread, centang *SharedArrayBuffer support* di pengaturan embed itch.
5. Jalankan hasil ekspor (bukan dari editor): cek menu → **KREDIT** tampil dan bergulir, font benar, musik/SFX berbunyi,
   Prolog → Bab 1 → Bab 2 → Bab 3 bisa dimainkan.
6. Folder `build/` jangan di-commit (tambahkan ke `.gitignore` bila perlu).

## D. Halaman itch.io
- [ ] Judul, deskripsi singkat, 3–5 screenshot, genre Platformer/Adventure, tag (pixel-art, indonesia, typing, story-rich).
- [ ] Tempel bagian **Kredit** di bawah ke deskripsi halaman.
- [ ] Kolom **AI generation disclosure**: isi sesuai keadaan proyek (jenis yang ditanyakan: Graphics, Sound, Text & Dialog, Code).
      Semua gambar dan suara adalah aset tim / aset buatan manusia (lihat `Kredit/CREDITS.md`).
- [ ] Lisensi game AKSARA sendiri (mis. "semua hak dilindungi — Chill Chamber Studio"), dan harga (gratis / name your own price).

### Teks kredit untuk halaman itch (salin)
```
AKSARA — Chill Chamber Studio
Dibuat dengan Godot Engine (MIT).

Gambar (CC0, OpenGameArt.org): ArlanTR, Kutejnikov, Emcee Flesher, FabinhoSC, Quantiset, Septh, Reactorcore,
ansimuz, semtex99, matepore, Blind Harpy Gamedev, GotMop, knekko, binarystep, simranzenov, Pixel Archer, Pixel 3D X.
Gambar (lisensi pembuat): Legacy-Fantasy High Forest — Anokolisa; Clouds — CraftPix.net;
Golems Pack — MonoPixelArt; Floating Demon — locotegames; Evil Tree Pixel Art — Jose Moyano; Mossy Cavern — Maaot.
Gambar (CC0): Monsters Creatures Fantasy — Luiz Melo (Mutan Penerjang).
"Free Glowing Crystal" oleh Frakassets, CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/), diwarnai ulang.
Font (SIL OFL 1.1): Pixelify Sans, Silkscreen.

Musik (CC0, OpenGameArt.org): Tsorthan Grove, Gena Sealov, vitalezzz, beardalaxy, sperrylion (Sperry Lion LLC),
Eldritch Grim, Umplix, Centurion_of_war.

Efek suara: CDM Gamelan Sample Library © 2014 Digitopia – Casa da Música (Artistic License 2.0);
Thimras, Kresiek The Furry (CC0, OpenGameArt.org); Kenney (kenney.nl, CC0).

Daftar lengkap dan teks lisensi ada di dalam game (menu KREDIT) dan di file Kredit/CREDITS.md dan folder Kredit/Lisensi.
```
