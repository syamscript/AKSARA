# Chapter Environment — ABANDONED CITY RUINS

Catatan: semua gambar di chapter ini sudah diganti dengan aset gratis buatan manusia. Daftar sumber dan lisensi ada di Kredit/CREDITS.md (bagian 2a) dan Kredit/CREDITS.md (bagian 2b). Bagian README di bawah yang menyebut _source/ dan Preview/ sudah tidak berlaku.

Aset environment pixel art dan level untuk AKSARA (Godot 4.7, renderer GL Compatibility).
Chapter ini cocok dipakai sebagai **Bab 3 – Jakarta City**: kota modern yang ditinggalkan
dan perlahan diambil alih alam. Sesuai brief, aset ini tidak berisi karakter maupun musuh.

## Isi folder `Bab3_KotaAnanta/CityRuins/`

| Folder / file | Isi |
|---|---|
| `Tilesets/terrain_city.png` | 1. Main terrain tileset: 7 material, masing-masing autotile 47 tile + variasi |
| `Tilesets/building_city.png` | 2. Building structures: 3 material dinding (autotile) + 50 detail |
| `Props/props_urban.png` | 3. Props urban: infrastruktur, kendaraan, sisa teknologi, detail lingkungan (45 objek) |
| `Props/nature.png` | 4. Elemen alam: pohon, akar, sulur, lumut, semak, rumput (18 objek) |
| `Backgrounds/` | 5. Parallax: `bg_0_sky`, `bg_1_skyline`, `bg_2_midground`, `bg_3_atmosphere`, `fg_4_foreground` (masing-masing 1152×324, bisa diulang horizontal) + `dust_particle.png` |
| `Preview/` | 6. Preview level: peta penuh dan screenshot dari engine per area |
| `city_ruins_tileset.tres` | TileSet siap pakai: 4 atlas source, terrain set, collision, animasi |
| `Scenes/city_ruins_level.tscn` | Level lengkap dengan 5 area |
| `Scenes/city_ruins_preview.tscn` | Level + kamera bebas untuk melihat-lihat tanpa player |
| `Scripts/` | `city_ruins_level.gd`, `secret_wall_layer.gd`, `flicker_light.gd`, `chapter_end.gd`, `preview_camera.gd` |
| `Tools/build_city_ruins.gd` | Builder: membuat ulang `.tres` dan `.tscn` dari PNG + JSON |
| `Tools/test_route_bot.gd` | Tes otomatis: bot dengan fisika player berjalan dari spawn sampai akhir chapter |
| `Data/*.json` | Metadata tile (posisi atlas, collision, bit terrain) dan data level |
| `_source/` | Generator Python (Pillow + numpy) untuk semua gambar. Diabaikan Godot (`.gdignore`) |

## Art direction yang dipakai

- Grid **32×32** untuk semua terrain. Props disusun dalam kotak kelipatan 32 px dan rata bawah.
- Palet terbatas (±50 warna). Gradasi dibuat bertingkat dengan dithering, tanpa smooth gradient. Kelompok warnanya:
  - Abu beton `#16181d → #aeb4b9`
  - Biru gelap `#0a0e18 → #6a83a3`
  - Hijau lumut `#141f14 → #93b65e`
  - Cokelat kusam `#221813 → #9a8160`
  - Karat `#4e2418 → #bd6c35`
  - Aksen teknologi cyan `#0b3a44 → #b8fff8`
  - Cahaya hangat `#8c7a52 → #efe0b0`
- Cahaya datang dari kiri atas: tepi kiri diberi highlight, tepi kanan dan bawah diberi bayangan.
- Dinding latar dibuat lebih gelap dan rendah kontras. Jalur yang bisa diinjak memakai tutup permukaan yang lebih terang, jadi pemain mudah membedakannya.

## Struktur level (300 × 46 tile = 9600 × 1472 px)

| Area | Tile X | Isi | Rahasia |
|---|---|---|---|
| 1 Abandoned Highway | 2–59 | Jalan layang retak penuh kendaraan, celah putus diseberangi girder baja, jalan bawah dengan tiang penyangga | Ruang di bawah jalan layang, di balik dinding palsu x=6 |
| 2 Collapsed Downtown | 60–129 | Gedung A bisa dipanjat lewat lantai-lantai beton sampai atap, jembatan girder ke gedung B, gundukan puing | Basement di bawah gedung B, lantai palsu x=102–103 |
| 3 Commercial District | 130–199 | Mall gelap 2 lantai, sisa eskalator, lantai runtuh, neon dan hologram yang berkedip, jalur skylight ke atap dengan billboard | Rute atap (opsional) |
| 4 Overgrown City | 200–259 | Pohon menembus gedung, pohon tumbuh di dalam mobil, reruntuhan berlumut melayang untuk eksplorasi vertikal | Ceruk di kanopi, di balik dinding lumut palsu x=251–253 |
| 5 Underground Entrance | 260–297 | Turunan bertingkat ke struktur beton raksasa, pipa, kabel, lampu cyan redup, pintu blast | `ChapterEnd` (Area2D) di depan pintu blast |

**Batas lompatan.** Angka dihitung dari `player.gd`: gravitasi 2300, lompat −550, double jump. Satu lompatan setinggi ±2 tile, double jump ±4 tile. Semua tanjakan di jalur utama paling tinggi 2 tile. Jalur opsional dan rahasia memakai anak tangga 3 tile, jadi butuh double jump.

**Sudah diuji.** `Tools/test_route_bot.gd` menjalankan bot dengan fisika yang sama dengan player. Bot berjalan dari `PlayerSpawn` sampai `ChapterEnd` tanpa tersangkut (±77 detik).

## Layer di `city_ruins_level.tscn`

| Node | z_index | Collision | Fungsi |
|---|---|---|---|
| `Parallax/Sky, Skyline, Midground, Atmosphere` | −100…−97 | – | Parallax2D, scroll_scale x = 0 / 0.08 / 0.25 / 0.45, y = 0 (vertikal tetap) |
| `BuildingBack` | −6 | tidak | Dinding latar (terrain set 1) |
| `BuildingDetail` | −5 | tidak | Jendela, pilar, baja, pipa, pintu |
| `Props` | −4 | **ya** | Props urban. Atap kendaraan, billboard, dan generator berupa platform one-way |
| `Nature` | −3 | tidak | Pohon, semak, rumput |
| `Ground` | 0 | **ya** | Terrain utama (terrain set 0) |
| `Platforms` | 0 | **ya** | Slab, girder, scaffold one-way |
| `SecretWalls` | 1 | tidak | Dinding palsu. Ikut memudar (fade) saat player masuk |
| `ForegroundDecor` | 6 | tidak | Sulur dan kabel di depan player, hanya di tepi, tidak menutup jalur |
| `Parallax/ForegroundParallax` | 20 | – | Siluet puing dan kabel di depan kamera (scroll 1.3) |
| `Lights/TechLight*` | – | – | PointLight2D cyan yang berkedip |
| `Dust` | 4 | – | CPUParticles2D debu melayang |
| `Markers/*`, `Areas/*`, `ChapterEnd` | – | – | Spawn, posisi rahasia, batas area, trigger akhir |

## Panduan implementasi di Godot

### Mencoba level
1. Buka project, lalu jalankan `Bab3_KotaAnanta/CityRuins/Scenes/city_ruins_preview.tscn` (F6).
2. Kontrol kamera:
   - Panah atau WASD: geser kamera. Tahan Shift untuk bergerak lebih cepat.
   - Q / E: zoom.
   - Tombol 1–5: lompat ke Area 1–5.

### Memasukkan Aksa ke level
1. Instance `city_ruins_level.tscn` di scene gameplay Anda.
2. Tambahkan player (CharacterBody2D) **sesudah** node level. Gunakan collision layer/mask 1, sama seperti player yang sekarang.
3. Masukkan player ke group `player`: Node → Groups → `player`. Langkah ini opsional, tapi membuat dinding rahasia lebih cepat menemukan player.
4. Di `_ready()` player atau GameManager:
   ```gdscript
   var level := $CityRuinsLevel
   $Player.global_position = level.get_spawn_position()
   level.apply_camera_limits($Player/Camera2D)
   level.get_node("ChapterEnd").chapter_finished.connect(_on_chapter_finished)
   ```
5. Pengaturan jendela yang disarankan untuk pixel art yang tajam: `Project Settings → Display → Window → Stretch → Mode = viewport`, `Scale Mode = integer`.
   - Project saat ini memakai `canvas_items`. Tetap berfungsi, tapi pixel bisa sedikit tidak rata saat di-scale.
   - Filter texture sudah Nearest di project Anda.

### Menggambar level baru dengan TileSet ini
1. Buat node `TileMapLayer` dan isi `tile_set` dengan `city_ruins_tileset.tres`.
2. **Terrain otomatis.** Buka panel TileMap → tab **Terrains** → pilih *Terrain Set 0* (tanah) atau *Terrain Set 1* (dinding latar) → pilih material → gambar dengan mode *Connect* atau *Rect*. Sudut, sisi, inner corner, dan outer corner otomatis terpilih (mode *Match Corners and Sides*, set 47 tile).
3. **Variasi.** Tiap material punya 8 variasi isi (retak, lubang, besi beton, potongan beton) dan 8 variasi permukaan atas (lubang jalan, marka pudar, rumput, tutup manhole, dan lain-lain). Godot memilihnya acak berdasarkan *probability*.
4. **Props.** Pilih tile besar dari source 2 (urban) atau 3 (alam) di tab *Tiles*. Titik tempelnya adalah **sel kiri-bawah** objek (`texture_origin` sudah diatur), jadi cukup klik sel tanah tempat objek berdiri. Letakkan props di layer tanpa collision, kecuali yang memang dibuat sebagai platform.
5. **Platform one-way.** Bagian `slab_L/M/R`, `girder_L/M/R`, `scaffold_L/R`, dan `balcony_*` dipasang kiri-tengah-kanan.
6. **Animasi.** `holo_ad`, `neon_sign`, dan `drain_water` sudah dianimasikan sebagai animasi tile (2 frame).
7. **Rahasia.** Gambar tile tanah di layer `SecretWalls` (pakai script `secret_wall_layer.gd`). Hasilnya terlihat seperti tembok, tetapi bisa ditembus.

### Membuat ulang aset
Semua gambar dibuat oleh skrip di `_source/`. Untuk mengubah warna atau bentuk lalu membangun ulang:
```bash
cd Bab3_KotaAnanta/CityRuins/_source
python3 gen_terrain.py OUT && python3 gen_building.py OUT && python3 gen_props.py OUT && python3 gen_bg.py OUT
python3 level.py OUT OUT          # tata letak level (edit fungsi build())
# salin PNG/JSON ke folder Tilesets/Props/Backgrounds/Data, lalu dari folder project:
godot --headless --path . --import
godot --headless --path . --script res://Bab3_KotaAnanta/CityRuins/Tools/build_city_ruins.gd
godot --headless --path . --script res://Bab3_KotaAnanta/CityRuins/Tools/test_route_bot.gd
```
Peringatan: builder menimpa `city_ruins_tileset.tres` dan `city_ruins_level.tscn`. Kalau Anda sudah mengedit level secara manual di editor, simpan dulu dengan nama lain.

### Ekspor
`Project → Export → Windows Desktop`. Unduh export templates 4.7 lewat *Manage Export Templates* bila diminta. Folder `Data/` hanya dipakai builder di editor, jadi tidak perlu ikut ekspor.

## Klasifikasi tile dan ukuran aset

Collision:
- `full`: kotak penuh 32×32
- `oneway`: 8 px bagian atas, satu arah
- `oneway_low`: lantai balkon
- `half`: setengah bawah
- `slope_R/L`: tanjakan 45°
- `oneway_top`: atap objek
- `none`: dekorasi

Urutan 47 tile per material:
- Kolom 0–3 baris 0–3: set 4×4 klasik (atas/tengah/bawah/tunggal × kiri/tengah/kanan/tunggal).
- Sisanya: kombinasi inner corner.
- Baris 6: variasi isi.
- Baris 7: variasi permukaan atas.

### Terrain (source 0 · `terrain_city.png` 512×1024)

| ID terrain | Nama | Blok atlas (kolom,baris) | Collision |
|---|---|---|---|
| 0 | `asphalt_road` | (0,0) – (7,7) | penuh 32×32 |
| 1 | `cracked_concrete` | (8,0) – (15,7) | penuh 32×32 |
| 2 | `sidewalk` | (0,8) – (7,15) | penuh 32×32 |
| 3 | `moss_concrete` | (8,8) – (15,15) | penuh 32×32 |
| 4 | `grass_asphalt` | (0,16) – (7,23) | penuh 32×32 |
| 5 | `rubble_ground` | (8,16) – (15,23) | penuh 32×32 |
| 6 | `underground_concrete` | (0,24) – (7,31) | penuh 32×32 |

**Tile khusus (blok kanan bawah, source 0):**

| Nama | Atlas | Collision |
|---|---|---|
| `slab_L` | (8,24) | oneway |
| `slab_M` | (9,24) | oneway |
| `slab_R` | (10,24) | oneway |
| `girder_L` | (11,24) | oneway |
| `girder_M` | (12,24) | oneway |
| `girder_R` | (13,24) | oneway |
| `scaffold_L` | (14,24) | oneway |
| `scaffold_R` | (15,24) | oneway |
| `concrete_slope_up_R` | (8,25) | slope_R |
| `concrete_slope_up_L` | (9,25) | slope_L |
| `asphalt_slope_up_R` | (10,25) | slope_R |
| `asphalt_slope_up_L` | (11,25) | slope_L |
| `broken_pavement_half_0` | (12,25) | half |
| `broken_pavement_half_1` | (13,25) | half |
| `drain_grate` | (8,26) | full |
| `drain_pipe_outlet` | (9,26) | full |
| `drain_channel_wall` | (10,26) | full |
| `drain_water_f0` | (11,26) | none |
| `drain_water_f1` | (12,26) | none |
| `ladder_bg` | (13,26) | none |

### Bangunan (source 1 · `building_city.png` 512×512)

| ID terrain | Nama | Blok atlas |
|---|---|---|
| 0 | `wall_facade` | (0,0) – (7,7) |
| 1 | `wall_interior` | (8,0) – (15,7) |
| 2 | `wall_underground` | (0,8) – (7,15) |

| Detail | Atlas | Ukuran (tile) | Collision |
|---|---|---|---|
| `window_dark` | (8,8) | 1×1 | none |
| `window_broken` | (9,8) | 1×1 | none |
| `window_boarded` | (10,8) | 1×1 | none |
| `window_lit` | (11,8) | 1×1 | none |
| `window_vines` | (12,8) | 1×1 | none |
| `shopfront_window_tall` | (13,8) | 1×2 | none |
| `doorway_tall` | (14,8) | 1×2 | none |
| `pillar_top` | (8,9) | 1×1 | none |
| `pillar_mid` | (9,9) | 1×1 | none |
| `pillar_bottom` | (10,9) | 1×1 | none |
| `pillar_broken` | (11,9) | 1×1 | none |
| `pillar_cracked` | (12,9) | 1×1 | none |
| `steel_beam_v_top` | (8,10) | 1×1 | none |
| `steel_beam_v_mid` | (9,10) | 1×1 | none |
| `steel_beam_v_bottom` | (10,10) | 1×1 | none |
| `steel_beam_v_snapped` | (11,10) | 1×1 | none |
| `steel_beam_h_L` | (12,10) | 1×1 | oneway |
| `steel_beam_h_M` | (13,10) | 1×1 | oneway |
| `steel_beam_h_R` | (14,10) | 1×1 | oneway |
| `steel_brace_diag` | (15,10) | 1×1 | none |
| `balcony_L` | (8,11) | 1×1 | oneway_low |
| `balcony_M` | (9,11) | 1×1 | oneway_low |
| `balcony_R` | (10,11) | 1×1 | oneway_low |
| `rooftop_parapet_L` | (11,11) | 1×1 | full |
| `rooftop_parapet_M` | (12,11) | 1×1 | full |
| `rooftop_parapet_R` | (13,11) | 1×1 | full |
| `rebar_mesh` | (14,11) | 1×1 | none |
| `stairs_up_R` | (8,12) | 1×1 | slope_R |
| `stairs_up_L` | (9,12) | 1×1 | slope_L |
| `stairs_underside_R` | (10,12) | 1×1 | none |
| `wall_broken_edge_R` | (11,12) | 1×1 | none |
| `wall_broken_edge_L` | (12,12) | 1×1 | none |
| `wall_broken_edge_T` | (13,12) | 1×1 | none |
| `wall_hole` | (14,12) | 1×1 | none |
| `underground_blast_door` | (8,13) | 2×2 | none |
| `cable_bundle_0` | (10,13) | 1×1 | none |
| `cable_bundle_1` | (11,13) | 1×1 | none |
| `pipe_h` | (12,13) | 1×1 | none |
| `pipe_v` | (13,13) | 1×1 | none |
| `pipe_elbow` | (14,13) | 1×1 | none |

### Props urban (source 2 · `props_urban.png` 512×608)

| Nama | Atlas | Ukuran (tile) | Ukuran (px) | Collision |
|---|---|---|---|---|
| `streetlight` | (0,0) | 1×4 | 32×128 | none |
| `streetlight_bent` | (1,0) | 2×4 | 64×128 | none |
| `traffic_light` | (3,0) | 1×4 | 32×128 | none |
| `sign_warning` | (4,0) | 1×2 | 32×64 | none |
| `sign_direction` | (5,0) | 1×2 | 32×64 | none |
| `sign_round` | (6,0) | 1×2 | 32×64 | none |
| `bus_stop` | (7,0) | 3×3 | 96×96 | none |
| `electric_pole` | (10,0) | 2×5 | 64×160 | none |
| `cable_hanging` | (12,0) | 2×2 | 64×64 | none |
| `street_ad_board` | (14,0) | 2×2 | 64×64 | none |
| `billboard_broken` | (0,5) | 4×4 | 128×128 | oneway_top |
| `subway_entrance` | (4,5) | 4×3 | 128×96 | none |
| `fence_chainlink` | (8,5) | 2×1 | 64×32 | none |
| `fence_chainlink_torn` | (10,5) | 2×1 | 64×32 | none |
| `car_blue` | (12,5) | 3×2 | 96×64 | oneway_top |
| `car_red_crushed` | (0,9) | 3×2 | 96×64 | oneway_top |
| `bus_wreck` | (3,9) | 6×3 | 192×96 | oneway_top |
| `motorcycle` | (9,9) | 2×1 | 64×32 | none |
| `vehicle_rusted_wreck` | (11,9) | 3×2 | 96×64 | oneway_top |
| `vehicle_debris` | (14,9) | 2×1 | 64×32 | none |
| `holo_ad_f0` | (0,12) | 2×3 | 64×96 | none |
| `holo_ad_f1` | (2,12) | 2×3 | 64×96 | none |
| `display_damaged` | (4,12) | 2×2 | 64×64 | none |
| `security_terminal` | (6,12) | 1×2 | 32×64 | none |
| `surveillance_camera` | (7,12) | 1×1 | 32×32 | none |
| `robot_head_parts` | (8,12) | 2×1 | 64×32 | none |
| `robot_arm_broken` | (10,12) | 2×2 | 64×64 | none |
| `neon_sign_f0` | (12,12) | 2×1 | 64×32 | none |
| `neon_sign_f1` | (14,12) | 2×1 | 64×32 | none |
| `power_generator` | (0,15) | 3×2 | 96×64 | oneway_top |
| `broken_glass` | (3,15) | 1×1 | 32×32 | none |
| `concrete_fragments_a` | (4,15) | 1×1 | 32×32 | none |
| `concrete_fragments_b` | (5,15) | 1×1 | 32×32 | none |
| `rusted_metal_sheet` | (6,15) | 1×1 | 32×32 | none |
| `pipes_broken` | (7,15) | 2×1 | 64×32 | none |
| `ac_unit` | (9,15) | 1×1 | 32×32 | none |
| `debris_pile_small` | (10,15) | 2×1 | 64×32 | none |
| `debris_pile_large` | (12,15) | 3×1 | 96×32 | none |
| `sofa_ruined` | (0,17) | 2×1 | 64×32 | none |
| `chair_broken` | (2,17) | 1×1 | 32×32 | none |
| `desk_office` | (3,17) | 2×1 | 64×32 | none |
| `shelf_fallen` | (5,17) | 1×2 | 32×64 | none |
| `poster_a` | (6,17) | 1×1 | 32×32 | none |
| `poster_b` | (7,17) | 1×1 | 32×32 | none |
| `poster_c` | (8,17) | 1×1 | 32×32 | none |

### Alam (source 3 · `nature.png` 384×320)

| Nama | Atlas | Ukuran (tile) | Ukuran (px) | Collision |
|---|---|---|---|---|
| `tree_through_building` | (0,0) | 4×6 | 128×192 | none |
| `tree_around_car` | (4,0) | 4×4 | 128×128 | none |
| `roots_wall_a` | (8,0) | 2×2 | 64×64 | none |
| `roots_wall_b` | (10,0) | 2×2 | 64×64 | none |
| `vines_a` | (0,6) | 1×3 | 32×96 | none |
| `vines_b` | (1,6) | 1×3 | 32×96 | none |
| `vines_c` | (2,6) | 1×3 | 32×96 | none |
| `moss_patch_floor` | (3,6) | 1×1 | 32×32 | none |
| `moss_patch_ceiling` | (4,6) | 1×1 | 32×32 | none |
| `moss_patch_wall` | (5,6) | 1×1 | 32×32 | none |
| `bush_small` | (6,6) | 1×1 | 32×32 | none |
| `bush_small_b` | (7,6) | 1×1 | 32×32 | none |
| `bush_wide` | (8,6) | 2×1 | 64×32 | none |
| `grass_tuft_a` | (10,6) | 1×1 | 32×32 | none |
| `grass_tuft_b` | (11,6) | 1×1 | 32×32 | none |
| `grass_tuft_flower` | (0,9) | 1×1 | 32×32 | none |
| `rooftop_plant_pot` | (1,9) | 1×1 | 32×32 | none |
| `rooftop_sapling` | (2,9) | 1×1 | 32×32 | none |
