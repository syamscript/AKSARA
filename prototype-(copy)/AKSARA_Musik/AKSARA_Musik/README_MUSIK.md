# Musik AKSARA (BGM & Menu), buatan manusia, gratis, tanpa AI

13 trek OGG siap pakai di Godot 4, semuanya **CC0** (boleh dipakai bebas, termasuk komersial, tanpa atribusi wajib).

## Pemetaan per bab

| Slot | File | Trek / Komposer | Kenapa cocok |
|---|---|---|---|
| Menu utama | `BGM/menu_utama.ogg` | Melancholic Void – Gena Sealov | Synth ambient muram; tenang untuk Mulai / Lanjutkan / Pengaturan |
| Bab 0 – Prolog (Saranjana diserang) | `BGM/bab0_prolog_saranjana.ogg` | Claimed by the Void – vitalezzz | Sci-fi sinematik, ada ketegangan |
| Bab 1 – Permukaan / Karantina / City Ruins | `BGM/bab1_permukaan_karantina.ogg` | Lone Scavenger – vitalezzz | Sepi, dunia yang sekarat |
| Bab 2 – Rimba Niskala | `BGM/bab2_rimba_niskala.ogg` | Mysterious Cave Theme Loop – beardalaxy | Perkusi bilah, rasanya dekat dengan gamelan |
| Bab 3 – Kota Ananta | `BGM/bab3_kota_ananta.ogg` | Ancient Mysteries – sperrylion | Mallet percussion seperti saron/bonang |
| Bab 3 (alternatif: kuil) | `BGM/bab3_kota_ananta_kuil.ogg` | Hidden Temple – Eldritch Grim | Perkusi kuil kuno |
| Bab 4 – Ruang Arsip | `BGM/bab4_ruang_arsip.ogg` | Osmotic Memory – Tsorthan Grove | Ambient bertema ingatan |
| Bab 5 – Jantung Aksara | `BGM/bab5_jantung_aksara.ogg` | Moonlit Lullaby for the Lost – Tsorthan Grove | Ethereal, sedikit mencekam |
| Pertarungan biasa | `BGM/combat.ogg` | Battle for Mars (2025) – sperrylion | Elektronik + orkestra + perkusi logam |
| Boss: The Guardian | `BGM/boss_guardian.ogg` | Epic Trial – Eldritch Grim | Drum & timpani, penjaga kuno |
| Boss: The Architect | `BGM/boss_architect.ogg` | The Final Mega Boss – Umplix | Elektronik berat, cocok boss biomekanik |
| Boss alternatif / mini-boss / fase 2 | `BGM/boss_alt_mini.ogg` | The Boss Approaches – Umplix | Gitar listrik |
| Ending / Epilog / Kredit | `BGM/ending_epilog.ogg` | Space Echo – Centurion_of_war | Harpa & piano yang pelan |

Volume sudah disamakan: eksplorasi dan menu sekitar −18 sampai −16 LUFS, pertarungan dan boss sekitar −14 LUFS. Jadi saat pindah lagu tidak ada yang tiba-tiba terlalu keras.

## Bagaimana saya memastikan tidak ada yang dibuat AI

1. **Sumber**: OpenGameArt.org, lewat mirror GitHub `zuujis-cc0`, yang isinya hanya entri CC0. Tidak ada satu pun trek yang saya buat atau saya ubah dengan AI.
2. **Jejak komposer manusia**. Setiap trek dicek halaman dan riwayat komposernya. Satu trek dipilih hanya jika ada bukti seperti berikut:
   - **Tsorthan Grove**: menulis proses kerjanya (VST DS Thorn, Valhalla Supermassive) dan bercerita lagunya berasal dari mimpi. Aktif sejak 2021.
   - **vitalezzz**: rutin mengunggah musik orkestra sejak 2022.
   - **Gena Sealov**: bercerita sebagian besar lagu terpikir saat mandi.
   - **beardalaxy**: semua loop-nya berasal dari game yang ia buat lebih dari 10 tahun lalu, sebelum ada musik AI.
   - **sperrylion (Sperry Lion LLC)**: menyertakan file **MIDI** komposisinya (ada di `Sumber_asli_tambahan/`). Battle for Mars punya versi 2024 dan revisi 2025.
   - **Umplix**: di halaman The Boss Approaches (2022) ia menjelaskan bahwa ia menggubah sendiri dengan gitar listrik, lalu menanggapi masukan pendengar.
   - **Eldritch Grim** (2023) dan **Centurion_of_war** (2023): komposer OGA yang rutin mengunggah, dengan deskripsi buatan sendiri.
3. **Yang saya buang**: unggahan massal dengan deskripsi bergaya AI (misalnya "Core Theme"), file bernama aplikasi generator ("handacompose_…"), dan trek yang pembuatnya tidak bisa saya pastikan (Epic Combat, Main Menu – Dark, Crystal Caves). Urban Battle dan Urban Boss Battle juga dibuang karena bergaya jazz/swing, tidak cocok dengan AKSARA.
4. **Catatan jujur**: AI hanya saya pakai untuk mengecek, bukan untuk membuat. Saya tidak bisa mendengar, jadi saya memakai model klasifikasi audio Google (YAMNet) untuk mengecek gaya musik dan instrumen tiap trek. Musiknya sendiri tetap asli.

## Cara pakai di Godot 4

1. Salin folder `BGM/` ke `res://Audio/BGM/`.
2. Pilih semua file `.ogg`, buka tab **Import**, centang **Loop**, lalu klik **Reimport**.
3. Putar di `AudioStreamPlayer` dengan bus `Music`. Contoh pergantian lagu dengan fade:

```gdscript
func play_bgm(path: String, fade := 1.0) -> void:
	var next := load(path) as AudioStream
	if $Music.stream == next: return
	var tw := create_tween()
	tw.tween_property($Music, "volume_db", -40.0, fade)
	await tw.finished
	$Music.stream = next
	$Music.play()
	create_tween().tween_property($Music, "volume_db", 0.0, fade)
```

Kalau dosen juga melarang kode buatan AI, abaikan contoh di atas dan tulis kode pemutarnya sendiri. File musiknya tetap aman dipakai.

## Opsional: trek CC-BY (unduh manual, wajib cantumkan nama)

Trek berikut tidak ada di mirror, jadi harus diunduh langsung dari OpenGameArt. Semuanya dibuat manusia (sebagian besar diunggah sebelum 2023).

- Tsorthan Grove: *Machines* (dibuat dengan synth U-he Repro-1), *Somber Temple*, *Shades of a Forest*, *Moongate* (CC-BY 4.0)
- Alexandr Zhelanov: *Ancient Temple*, *Ritual Traps* (CC-BY 4.0)
- cynicmusic: *Crystal Cave + Mysterious Ambience (seamless loop)* (CC-BY 3.0, 2015) cocok untuk Rimba Niskala atau Ruang Arsip
- Brandon75689: *Cave Theme* dan *Tragic ambient main menu* (CC0, 2010)
- Nikke: *Dark Intro* (CC0, 2012)
- Eric Matyas (soundimage.org): *Ominous Sci-fi Menu* (CC-BY)
