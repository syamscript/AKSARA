# Panduan Menambahkan Mode Controller (Stik) — AKSARA

> ## Pembaruan terbaru (Desember 2026)
> - **Tidak ada lagi layar pilih kontrol.** Game langsung masuk menu utama (`res://Scene/opening.tscn`).
> - **Mode terdeteksi otomatis:** bila tidak ada stik → `KEYBOARD + MOUSE`; bila stik tersambung → `CONTROLLER (STIK)`. Stik dicabut/dicolok saat game berjalan juga langsung mengganti mode.
> - Mode aktif ditampilkan kecil di pojok kiri bawah menu utama (`Kontrol: ...`), bukan sebagai menu pilihan.
> - **Pemetaan controller utama:** **A = lompat**, **RT = lari/sprint**, **B = dash/menghindar**, D-Pad/stik = bergerak, X = interaksi, Start = jeda. Di keyboard tetap: Spasi = lompat, tahan Shift = lari, ketuk Shift = menghindar.
> - **Fight Mode memakai papan panah gaya Ayo Dance**, bukan papan huruf. **Setiap kata selalu 5 panah**, tidak peduli panjang kata (DEFENSE, KICK, TANGKIS, HANTAM semuanya 5). **Arah panah hanya kiri dan kanan.** Pemain menekan arah yang sama berurutan dengan **D-Pad kiri/kanan atau stik kiri**. Salah arah = gagal seperti salah ketik. Keyboard tetap mengetik huruf seperti biasa saat mode keyboard. Jumlah panah bisa diubah lewat `@export var maks_panah` di `combat_manager.gd`; daftar arahnya di `DAFTAR_ARAH`.
> - Logika panah ada di `Script/Combat/papan_arah.gd` (tampilan) dan `CombatManager` (`_acak_arah`, `type_arah`, `daftar_arah`). `fight_mode.gd` dan `combat_manager.gd` sama-sama memakainya.
>
> Bagian di bawah ini adalah cetak biru awal. Tempat yang masih menyebut "papan huruf A–Z" atau "layar PILIH KONTROL" sudah **tidak berlaku**; lihat ringkasan di atas.

Dokumen ini adalah cetak biru penerapan **pilihan kontrol sebelum menu utama**:
- `KEYBOARD + MOUSE`
- `CONTROLLER (STIK)`

Pilihan terakhir disimpan di `user://pengaturan_input.cfg`. Saat game dibuka, layar pemilihan tetap tampil, tetapi akan langsung menyorot pilihan terakhir, jadi cukup tekan `A` untuk melanjutkan.

> **Status:** Panduan ini sudah diterapkan ke proyek. Mapping controller default ada di `Script/pengaturan_input.gd` bagian `PETA_JOYPAD` dan bisa diubah di sana. Fight Mode memakai papan panah yang dinavigasi D-Pad / stik kiri.

> **Batas penting:** Fight Mode Bab 1 adalah pertarungan mengetik (`DEFENSE`, `PUKUL`, `HANTAM`). Di mode controller, tiap kata diganti menjadi **tepat 5 arah panah** (tidak mengikuti panjang kata), jadi controller bisa memainkannya penuh tanpa keyboard.

## Ringkasan langkah

1. Backup proyek.
2. Buat `Script/pengaturan_input.gd`.
3. Daftarkan `PengaturanInput` sebagai autoload di `project.godot`.
4. Buat `Scene/pilih_kontrol.tscn` dan `Script/pilih_kontrol.gd`.
5. Ubah `run/main_scene` ke scene pilihan kontrol.
6. Ubah dialog, pilihan dialog, jurnal, dan menu jeda.
7. Ganti pengecekan `Shift` langsung di `adegan3_dekontaminasi.gd` menjadi action `lari`.
8. Rapikan teks tutorial, sinematik, dan prompt.
9. (Opsional) Tambah keyboard virtual untuk Fight Mode.
10. Uji dengan keyboard, controller, lalu tutup/buka ulang game.

---

## 1. Ringkasan file

### File baru

| File | Fungsi |
|---|---|
| `Script/pengaturan_input.gd` | Autoload penyimpan mode + pemasangan tombol controller ke `InputMap` + teks prompt dinamis |
| `Script/pilih_kontrol.gd` | Logika layar pemilihan kontrol |
| `Scene/pilih_kontrol.tscn` | Scene layar pemilihan kontrol |
| `PANDUAN_CONTROLLER.md` | Dokumen ini |

Tidak perlu membuat folder baru. Semua file baru masuk ke folder yang sudah ada (`Scene/` dan `Script/`).

### File yang diubah

| File | Perubahan |
|---|---|
| `project.godot` | Tambah autoload `PengaturanInput`, ubah `run/main_scene` |
| `Umum/Dialog/gelembung.gd` | Lanjut dialog pakai `ui_accept`, teks prompt dinamis |
| `Umum/Dialog/pilihan.gd` | Navigasi pilihan pakai `ui_up` / `ui_down` / `ui_accept` |
| `Umum/Arsip/jurnal_hud.gd` | Navigasi jurnal pakai `ui_up` / `ui_down`, teks dinamis |
| `Script/pause.gd` | Daftar kontrol mengikuti mode aktif |
| `Script/opening.gd` | Info mode kontrol di modal PENGATURAN (opsional) |
| `Bab1_GerbangKhatulistiwa/Adegan3_RuangDekontaminasi/adegan3_dekontaminasi.gd` | Ganti cek `KEY_SHIFT` menjadi action `lari` |
| `Bab0_Prolog/Umum_Prolog/tutorial_prolog.gd` | Teks tutorial dinamis |
| `Bab1_GerbangKhatulistiwa/Umum_Bab1/tutorial_kontrol.gd` | Teks tutorial dinamis |
| `Umum/Dialog/sinematik.gd` | Teks “Tahan [E]” dinamis |
| `Bab0_Prolog/Umum_Prolog/layar_teks.gd` | Teks “[E] lanjut” dinamis |
| `Bab1_GerbangKhatulistiwa/Umum_Bab1/fight_mode.gd` | Opsional: keyboard virtual untuk Fight Mode |

### File yang **tidak perlu** diubah

- `Script/player.gd` — sudah memakai action `kiri`, `kanan`, `lompat`, `lari`. Setelah joypad ditambahkan, gerak/lompat/lari/hindar otomatis bekerja.
- `Umum/Dialog/aksi_input.gd` — autoload sudah mendaftarkan `interaksi`, `baca`, `pindai`, `jurnal`. File ini akan melihat action sudah ada lalu berhenti.
- `Bab2_RimbaNiskala/Umum_Bab2/gelombang_resonansi.gd` — autoload sudah menambahkan `resonansi`; file ini tidak perlu diubah.
- `Kredit/layar_kredit.gd` — sudah memakai `ui_cancel`, `ui_up`, `ui_down`.
- `Scene/menu.tscn` — bukan main scene dan tidak dipakai alur utama.

---

## 2. Alur yang akan terjadi

```text
Buka game
  -> Scene/pilih_kontrol.tscn
       -> pilih KEYBOARD + MOUSE
       -> pilih CONTROLLER (STIK)
  -> Scene/opening.tscn (splash + menu utama)
  -> Mulai -> Prolog / gameplay
```

Untuk tahap ini, pilihan dilakukan saat game dibuka. Layar yang sama bisa dipakai lagi nanti sebagai scene pengaturan, tetapi tombol untuk membukanya dari menu PENGATURAN belum termasuk dalam panduan ini.

---

## 3. Langkah 0 — Backup

Sebelum mengubah apa pun:

1. Tutup Godot.
2. Salin folder proyek menjadi cadangan, misalnya:
   `C:\AKSARA\AKSARA\prototype-(copy)-backup`
3. Buka kembali proyek di Godot setelah perubahan.

---

## 4. Langkah 1 — Buat autoload `PengaturanInput`

Buat file baru:

`Script/pengaturan_input.gd`

Isi lengkap:

```gdscript
# Autoload: menyimpan mode kontrol, memasang tombol controller ke InputMap,
# dan menyediakan teks prompt yang mengikuti mode aktif.
extends Node

const FILE_PENGATURAN := "user://pengaturan_input.cfg"

signal mode_berubah(mode: String)
signal koneksi_berubah(ada_controller: bool)

# Mode disimpan sebagai String agar mudah dibaca di file .cfg.
# Nilai yang valid: "keyboard" atau "controller".
var mode: String = "keyboard"

# Tombol keyboard bawaan untuk action yang belum ada di project.godot.
const AKSI_KEYBOARD := {
	"interaksi": KEY_E,
	"baca": KEY_R,
	"pindai": KEY_Q,
	"jurnal": KEY_J,
	"resonansi": KEY_K,
	"pause": KEY_ESCAPE,
	"kiri": KEY_A,
	"kanan": KEY_D,
	"lompat": KEY_SPACE,
	"lari": KEY_SHIFT,
}

# Peta tombol controller.
# "axis" memakai JOY_AXIS_..., "tombol" memakai JOY_BUTTON_...
const PETA_JOYPAD := {
	"kiri": [
		{"tipe": "axis", "sumbu": JOY_AXIS_LEFT_X, "nilai": -1.0},
		{"tipe": "tombol", "tombol": JOY_BUTTON_DPAD_LEFT},
	],
	"kanan": [
		{"tipe": "axis", "sumbu": JOY_AXIS_LEFT_X, "nilai": 1.0},
		{"tipe": "tombol", "tombol": JOY_BUTTON_DPAD_RIGHT},
	],
	"lompat": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_A},
	],
	"lari": [
		{"tipe": "axis", "sumbu": JOY_AXIS_TRIGGER_RIGHT, "nilai": 1.0},
	],
	"interaksi": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_X},
	],
	"baca": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_LEFT_SHOULDER},
	],
	"pindai": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_Y},
	],
	"jurnal": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_RIGHT_SHOULDER},
	],
	"resonansi": [
		{"tipe": "axis", "sumbu": JOY_AXIS_TRIGGER_LEFT, "nilai": 1.0},
	],
	"pause": [
		{"tipe": "tombol", "tombol": JOY_BUTTON_START},
	],
}

const LABEL_KEYBOARD := {
	"gerak": "A / D",
	"lompat": "Spasi",
	"lanjut": "Spasi / Enter",
	"lari": "Shift",
	"interaksi": "E",
	"baca": "R",
	"pindai": "Q",
	"jurnal": "J",
	"resonansi": "K / Klik Kiri",
	"pause": "Esc",
	"pilih": "W / S",
	"batal": "Esc",
}

const LABEL_CONTROLLER := {
	"gerak": "Stik / D-Pad",
	"lompat": "A",
	"lanjut": "A",
	"lari": "RT",
	"interaksi": "X",
	"baca": "LB",
	"pindai": "Y",
	"jurnal": "RB",
	"resonansi": "LT",
	"pause": "Start",
	"pilih": "D-Pad",
	"batal": "B",
}

func _ready() -> void:
	_muat()
	_pastikan_aksi()
	_terapkan()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

# ---------------------------------------------------------------- mode

func apakah_controller() -> bool:
	return mode == "controller"

func nama_mode() -> String:
	return "CONTROLLER (STIK)" if mode == "controller" else "KEYBOARD + MOUSE"

func set_mode(m: String) -> void:
	var baru := "controller" if m == "controller" else "keyboard"
	if baru == mode:
		_terapkan()
		return
	mode = baru
	_simpan()
	_terapkan()
	mode_berubah.emit(mode)

func ada_controller() -> bool:
	return not Input.get_connected_joypads().is_empty()

func _on_joy_connection_changed(_device: int, _connected: bool) -> void:
	koneksi_berubah.emit(ada_controller())

# ---------------------------------------------------------------- simpan / muat

func _muat() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FILE_PENGATURAN) != OK:
		return
	var tersimpan := String(cfg.get_value("input", "mode", "keyboard"))
	mode = "controller" if tersimpan == "controller" else "keyboard"

func _simpan() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("input", "mode", mode)
	cfg.save(FILE_PENGATURAN)

# ---------------------------------------------------------------- InputMap

# Membuat action yang belum ada, lengkap dengan tombol keyboard.
func _pastikan_aksi() -> void:
	for nama in AKSI_KEYBOARD:
		if InputMap.has_action(nama):
			continue
		InputMap.add_action(nama)
		var ev := InputEventKey.new()
		ev.physical_keycode = AKSI_KEYBOARD[nama]
		InputMap.action_add_event(nama, ev)

	# Gelombang Resonansi juga bisa klik kiri.
	if InputMap.has_action("resonansi"):
		var ada_mouse := false
		for ev in InputMap.action_get_events("resonansi"):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
				ada_mouse = true
				break
		if not ada_mouse:
			var m := InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			InputMap.action_add_event("resonansi", m)

# Memasang / melepas event joypad sesuai mode.
func _terapkan() -> void:
	for nama in PETA_JOYPAD:
		if not InputMap.has_action(nama):
			InputMap.add_action(nama)

		# Hapus hanya event joypad; tombol keyboard tetap dipertahankan.
		var acara := InputMap.action_get_events(nama).duplicate()
		for ev in acara:
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				InputMap.action_erase_event(nama, ev)

		if mode == "controller":
			for cfg in PETA_JOYPAD[nama]:
				InputMap.action_add_event(nama, _buat_event(cfg))

		InputMap.action_set_deadzone(nama, 0.25)

func _buat_event(cfg: Dictionary) -> InputEvent:
	if String(cfg.get("tipe", "")) == "axis":
		var ev := InputEventJoypadMotion.new()
		ev.axis = int(cfg.get("sumbu", JOY_AXIS_LEFT_X))
		ev.axis_value = float(cfg.get("nilai", 1.0))
		ev.device = -1
		return ev

	var tombol := InputEventJoypadButton.new()
	tombol.button_index = int(cfg.get("tombol", JOY_BUTTON_A))
	tombol.device = -1
	return tombol

# ---------------------------------------------------------------- teks prompt

func teks(aksi: String) -> String:
	var tabel := LABEL_CONTROLLER if mode == "controller" else LABEL_KEYBOARD
	return "[%s]" % String(tabel.get(aksi, aksi))

func prompt(aksi: String, label: String) -> String:
	return "%s %s" % [teks(aksi), label]

func daftar_kontrol() -> Array:
	if mode == "controller":
		return [
			["Stik / D-Pad", "Bergerak"],
			["A", "Lompat (lagi di udara: ganda)"],
			["RT", "Lari / Hindar"],
			["X", "Interaksi"],
			["LB", "Baca"],
			["Y", "Pindai Nara"],
			["RB", "Jurnal arsip"],
			["LT", "Gelombang Resonansi (Bab 2)"],
			["Start", "Jeda"],
			["D-Pad + A", "Pilih dialog / menu"],
		]
	return [
		["A / D", "Bergerak"],
		["Spasi / W", "Lompat (lagi di udara: ganda)"],
		["A/D dua kali, tahan Shift", "Lari"],
		["Ketuk Shift", "Menghindar"],
		["E", "Interaksi"],
		["R", "Petunjuk"],
		["Q", "Pemindai Nara"],
		["J", "Jurnal arsip"],
		["K / Klik kiri", "Gelombang Resonansi (Bab 2)"],
		["Esc", "Jeda"],
	]
```

### Daftarkan sebagai autoload

Buka `project.godot`, pada bagian `[autoload]` ubah menjadi:

```ini
[autoload]

Controller="*res://Script/controller.gd"
PengaturanInput="*res://Script/pengaturan_input.gd"
MenuJeda="*res://Scene/pause.tscn"
```

Urutan penting: `PengaturanInput` harus sebelum `MenuJeda`, supaya menu jeda bisa membaca mode saat dibuat.

---

## 5. Langkah 2 — Buat layar pemilihan kontrol

### 5.1 Scene

Buat file baru:

`Scene/pilih_kontrol.tscn`

Isi:

```ini
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://Script/pilih_kontrol.gd" id="1_pilih"]

[node name="PilihKontrol" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1_pilih")
```

Scene ini sengaja kosong; seluruh UI dibangun oleh script agar mudah diubah.

### 5.2 Script

Buat file baru:

`Script/pilih_kontrol.gd`

Isi lengkap:

```gdscript
extends Control

const NEXT_SCENE := "res://Scene/opening.tscn"
const FONT_JUDUL := preload("res://Umum/Font/pixelify_judul.tres")
const FONT_MENU := preload("res://Umum/Font/Silkscreen-Regular.ttf")

const WARNA_JUDUL := Color(0.87, 0.96, 1.0)
const WARNA_REDUP := Color(0.31, 0.6, 0.66)
const WARNA_FOKUS := Color(0.31, 0.94, 0.96)
const WARNA_MATI := Color(0.25, 0.32, 0.36)

var _status: Label
var _btn_keyboard: Button
var _btn_controller: Button

func _ready() -> void:
	_bangun()
	PengaturanInput.koneksi_berubah.connect(func(_ada: bool) -> void: _perbarui_status())
	_perbarui_status()
	_fokus_awal()

func _bangun() -> void:
	var latar := ColorRect.new()
	latar.color = Color(0.078, 0.078, 0.2, 1.0)
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(latar)

	var pusat := CenterContainer.new()
	pusat.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(pusat)

	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 10)
	pusat.add_child(kolom)

	kolom.add_child(_label("PILIH KONTROL", 30, WARNA_JUDUL, FONT_JUDUL))
	kolom.add_child(_label("Pilih cara bermain. Bisa diubah lagi nanti.", 8, WARNA_REDUP, FONT_MENU))

	var jarak := Control.new()
	jarak.custom_minimum_size = Vector2(0, 8)
	kolom.add_child(jarak)

	_btn_keyboard = _tombol("KEYBOARD + MOUSE")
	_btn_keyboard.pressed.connect(func() -> void: _pilih("keyboard"))
	kolom.add_child(_btn_keyboard)

	_btn_controller = _tombol("CONTROLLER (STIK)")
	_btn_controller.pressed.connect(func() -> void: _pilih("controller"))
	kolom.add_child(_btn_controller)

	_status = _label("", 8, WARNA_REDUP, FONT_MENU)
	kolom.add_child(_status)

	kolom.add_child(_label("D-Pad / Stik: pilih · A: konfirmasi", 7, Color(0.7, 0.78, 0.82), FONT_MENU))

func _perbarui_status() -> void:
	var ada := PengaturanInput.ada_controller()
	_btn_controller.disabled = not ada
	_btn_controller.focus_mode = Control.FOCUS_ALL if ada else Control.FOCUS_NONE
	_btn_controller.add_theme_color_override("font_disabled_color", WARNA_MATI)

	if ada:
		_status.text = "Stik terdeteksi: %d" % Input.get_connected_joypads().size()
	else:
		_status.text = "Stik belum terdeteksi. Hubungkan stik lalu pilih Controller."
		if PengaturanInput.apakah_controller():
			PengaturanInput.set_mode("keyboard")

func _fokus_awal() -> void:
	if PengaturanInput.apakah_controller() and not _btn_controller.disabled:
		_btn_controller.grab_focus()
	else:
		_btn_keyboard.grab_focus()

func _pilih(mode: String) -> void:
	if mode == "controller" and not PengaturanInput.ada_controller():
		return
	PengaturanInput.set_mode(mode)
	get_tree().change_scene_to_file(NEXT_SCENE)

func _tombol(teks: String) -> Button:
	var b := Button.new()
	b.text = "  " + teks
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(320, 34)
	b.add_theme_font_override("font", FONT_MENU)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", WARNA_REDUP)
	b.add_theme_color_override("font_hover_color", WARNA_FOKUS)
	b.add_theme_color_override("font_focus_color", WARNA_FOKUS)
	b.add_theme_color_override("font_pressed_color", WARNA_FOKUS)
	b.add_theme_color_override("font_hover_pressed_color", WARNA_FOKUS)

	var kosong := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, kosong)

	b.focus_entered.connect(func() -> void: b.text = "> " + teks)
	b.focus_exited.connect(func() -> void: b.text = "  " + teks)
	return b

func _label(t: String, ukuran: int, warna: Color, f: Font) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
```

---

## 6. Langkah 3 — Ubah `project.godot`

### 6.1 Main scene

Cari baris:

```ini
run/main_scene="uid://bakxatpqrysgb"
```

Ganti menjadi:

```ini
run/main_scene="res://Scene/pilih_kontrol.tscn"
```

### 6.2 Autoload

Sudah dijelaskan di Langkah 1. Pastikan bagian ini menjadi:

```ini
[autoload]

Controller="*res://Script/controller.gd"
PengaturanInput="*res://Script/pengaturan_input.gd"
MenuJeda="*res://Scene/pause.tscn"
```

### 6.3 Tentang `[input]`

Tidak perlu mengedit blok `[input]` secara manual. Autoload `PengaturanInput` menambahkan event joypad saat game berjalan. Ini sengaja dipilih supaya:
- tidak ada risiko merusak format `Object(InputEvent...)` di `project.godot`;
- mode keyboard/controller bisa diganti tanpa restart;
- satu sumber mapping, yaitu `PETA_JOYPAD` di `pengaturan_input.gd`.

Kalau nanti ingin mapping terlihat di **Project Settings > Input Map**, event yang sama bisa ditambahkan manual. Tapi untuk menjalankan fitur ini, cara autoload sudah cukup.

Catatan: `ui_left` dan `ui_right` di `project.godot` sudah punya event `InputEventJoypadButton` dan `InputEventJoypadMotion`. Action bawaan `ui_accept`, `ui_cancel`, `ui_up`, dan `ui_down` juga sudah membawa mapping stik bawaan Godot. Jadi navigasi menu, dialog pilihan, dan tombol `A`/`B` di UI tidak perlu mapping tambahan.

Satu file debug, `Bab3_KotaAnanta/CityRuins/Scripts/preview_camera.gd`, masih mengecek tombol keyboard langsung (`A/D/W/S/Q/E/Shift`). Ini kamera pratinjau untuk pengembangan, bukan gameplay utama, jadi tidak wajib diubah. Hal yang sama berlaku untuk `Script/Combat/combat_demo.gd` yang memakai `Esc` untuk keluar dari scene demo.

---

## 7. Langkah 4 — Ubah script gameplay

### 7.1 `Script/player.gd`

Tidak perlu diubah. File ini sudah memakai:

```gdscript
Input.get_axis("kiri", "kanan")
Input.is_action_just_pressed("lompat")
Input.is_action_pressed("lari")
```

Setelah autoload menambahkan joypad ke action tersebut:
- stik / D-Pad kiri-kanan = bergerak
- A = lompat
- RT ditahan = lari
- RT diketuk = menghindar

Logika ketuk/tahan `lari` di `_proses_hindar_dorong()` sudah bekerja untuk tombol controller.

### 7.2 `Bab1_GerbangKhatulistiwa/Adegan3_RuangDekontaminasi/adegan3_dekontaminasi.gd`

Cari dua baris ini (sekitar baris 123 dan 214):

```gdscript
if Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT):
```

Ganti **keduanya** menjadi:

```gdscript
if Input.is_action_pressed("lari"):
```

Dengan begitu, Shift dan RT sama-sama dihitung sebagai “menghindar”.

### 7.3 `Umum/Dialog/aksi_input.gd`

Tidak perlu diubah. Autoload sudah membuat action `interaksi`, `baca`, `pindai`, dan `jurnal` sebelum file ini dipanggil. Karena action sudah ada, `pastikan()` akan berhenti di pengecekan `InputMap.has_action(nama)` dan tidak menimpa mapping.

### 7.4 `Bab2_RimbaNiskala/Umum_Bab2/gelombang_resonansi.gd`

Tidak perlu diubah. Autoload sudah membuat action `resonansi` lengkap dengan:
- tombol `K`
- klik kiri
- `LT` controller

---

## 8. Langkah 5 — Ubah dialog, pilihan, jurnal, dan menu

### 8.1 `Umum/Dialog/gelembung.gd`

Ganti fungsi `_unhandled_input` (sekitar baris 210) menjadi:

```gdscript
func _unhandled_input(e: InputEvent) -> void:
	if _umur < 0.22 or _selesai_tutup:
		return
	var klik: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var tombol_lanjut: bool = Aksi.terkunci(self) and e.is_action_pressed("ui_accept") and not e.is_echo()
	if klik or tombol_lanjut:
		percepat()
		get_viewport().set_input_as_handled()
```

Ganti teks prompt di dua tempat:

Baris sekitar 103:

```gdscript
_petunjuk.text = "[Spasi] lanjut · tahan [E] = lewati"
```

menjadi:

```gdscript
_petunjuk.text = "%s lanjut · tahan %s = lewati" % [
	PengaturanInput.teks("lanjut"),
	PengaturanInput.teks("interaksi"),
]
```

Baris sekitar 243:

```gdscript
_petunjuk.text = "[Spasi] lanjut · tahan [E] = lewati"
```

menjadi:

```gdscript
_petunjuk.text = "%s lanjut · tahan %s = lewati" % [
	PengaturanInput.teks("lanjut"),
	PengaturanInput.teks("interaksi"),
]
```

### 8.2 `Umum/Dialog/pilihan.gd`

Ganti seluruh fungsi `_unhandled_input` (sekitar baris 53–68) menjadi:

```gdscript
func _unhandled_input(e: InputEvent) -> void:
	if _selesai:
		return

	var ditangani := false
	var naik := e.is_action_pressed("ui_up")
	var turun := e.is_action_pressed("ui_down")

	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode
		if k >= KEY_1 and k < KEY_1 + _opsi.size():
			_pilih(k - KEY_1)
			ditangani = true
		elif k == KEY_W or k == KEY_UP:
			naik = true
		elif k == KEY_S or k == KEY_DOWN:
			turun = true

	if not ditangani and naik:
		_sorot = posmod(_sorot - 1, _opsi.size())
		_perbarui()
		ditangani = true
	elif not ditangani and turun:
		_sorot = posmod(_sorot + 1, _opsi.size())
		_perbarui()
		ditangani = true
	elif not ditangani and (e.is_action_pressed("ui_accept") or e.is_action_pressed("interaksi")):
		_pilih(_sorot)
		ditangani = true

	if ditangani:
		get_viewport().set_input_as_handled()
```

Hasilnya:
- keyboard: `W/S`, panah, `1/2/3`, `E`, `Enter/Space`
- controller: D-Pad / stik atas-bawah, `A` atau `X`

### 8.3 `Umum/Arsip/jurnal_hud.gd`

Ganti teks petunjuk (sekitar baris 121):

```gdscript
petunjuk.text = "[W/S] Pilih · [J/Esc] Tutup"
```

menjadi:

```gdscript
petunjuk.text = "%s Pilih · %s/%s Tutup" % [
	PengaturanInput.teks("pilih"),
	PengaturanInput.teks("jurnal"),
	PengaturanInput.teks("batal"),
]
```

Ganti seluruh fungsi `_input` (sekitar baris 133–151) menjadi:

```gdscript
func _input(e: InputEvent) -> void:
	if visible:
		if (e.is_action_pressed("jurnal") or e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel")) and not e.is_echo():
			_tutup()
			get_viewport().set_input_as_handled()
		elif _entri.size() > 0:
			var naik := e.is_action_pressed("ui_up")
			var turun := e.is_action_pressed("ui_down")

			if e is InputEventKey and e.pressed and not e.echo:
				var k: int = (e as InputEventKey).physical_keycode
				if k == KEY_W or k == KEY_UP:
					naik = true
				elif k == KEY_S or k == KEY_DOWN:
					turun = true

			if naik:
				_pilih(posmod(_indeks - 1, _entri.size()))
				get_viewport().set_input_as_handled()
			elif turun:
				_pilih(posmod(_indeks + 1, _entri.size()))
				get_viewport().set_input_as_handled()
		return

	if e.is_action_pressed("jurnal") and not e.is_echo():
		if get_tree().paused or Aksi.terkunci(self):
			return
		_buka()
		get_viewport().set_input_as_handled()
```

### 8.4 `Script/pause.gd`

Hapus konstanta `KONTROL` (sekitar baris 19–30), lalu pada `_bangun_ui` ganti:

```gdscript
for k in KONTROL:
```

menjadi:

```gdscript
for k in PengaturanInput.daftar_kontrol():
```

Dengan begitu, daftar kontrol di menu jeda otomatis berubah sesuai mode.

Agar tombol `B` (dan `Esc`) bisa dipakai untuk kembali/menutup, ganti fungsi `_unhandled_input` (sekitar baris 57–70) menjadi:

```gdscript
func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	var jeda := event.is_action_pressed("pause")
	var batal := event.is_action_pressed("ui_cancel")
	if not jeda and not batal:
		return
	if visible:
		get_viewport().set_input_as_handled()
		if _kontrol.visible:
			_tampilkan_daftar(2)
		elif _konfirmasi.visible:
			_tampilkan_daftar(3)
		else:
			tutup()
	elif jeda and _boleh_dibuka():
		get_viewport().set_input_as_handled()
		buka()
```

Action `pause` sudah ditambahkan tombol `Start` oleh autoload, jadi menu jeda bisa dibuka dengan controller. Tombol `B` hanya dipakai untuk kembali/menutup saat menu sudah terbuka.

### 8.5 `Script/opening.gd` (opsional)

Agar modal PENGATURAN menampilkan mode aktif, ganti `_on_btn_pengaturan_pressed` (sekitar baris 358) menjadi:

```gdscript
func _on_btn_pengaturan_pressed() -> void:
	_play_click(SFX_CONFIRM)
	last_focused_btn = btn_pengaturan
	_show_modal(
		"PENGATURAN",
		"Mode kontrol: %s\nResolusi Dasar: 576 x 324 (16:9 Pixel Art)\nFilter Tekstur: Nearest Sharp Pixel\nMode Layar Penuh: F11 (keyboard)" % PengaturanInput.nama_mode()
	)
```

Menu utama memakai `ui_up`, `ui_down`, dan `ui_accept`, jadi tombol menu sudah bisa dinavigasi controller tanpa perubahan tambahan.

---

## 9. Langkah 6 — Ubah teks tutorial dan sinematik

### 9.1 `Bab0_Prolog/Umum_Prolog/tutorial_prolog.gd`

Ganti fungsi `_teks` (sekitar baris 96–102) menjadi:

```gdscript
func _teks(id: String) -> String:
	match id:
		"gerak":
			return "%s Bergerak" % PengaturanInput.teks("gerak")
		"interaksi":
			return PengaturanInput.prompt("interaksi", "Interaksi")
		"lompat":
			return PengaturanInput.prompt("lompat", "Melompat")
		"ganda":
			return "%s lagi di udara: Lompat Ganda" % PengaturanInput.teks("lompat")
	return ""
```

### 9.2 `Bab1_GerbangKhatulistiwa/Umum_Bab1/tutorial_kontrol.gd`

Ganti fungsi `_teks` (sekitar baris 141–150) menjadi:

```gdscript
func _teks(id: String) -> String:
	match id:
		"gerak":
			return "%s Bergerak" % PengaturanInput.teks("gerak")
		"lompat":
			return PengaturanInput.prompt("lompat", "Melompat")
		"ganda":
			return "%s lagi di udara: Lompat Ganda" % PengaturanInput.teks("lompat")
		"interaksi":
			return PengaturanInput.prompt("interaksi", "Interaksi")
		"lari":
			return "Tahan %s Berlari" % PengaturanInput.teks("lari")
		"baca":
			return PengaturanInput.prompt("baca", "Baca fragmen arsip")
		"jurnal":
			return PengaturanInput.prompt("jurnal", "Buka Jurnal")
	return ""
```

### 9.3 `Umum/Dialog/sinematik.gd`

Ganti dua teks “Tahan [E] untuk melewati” (sekitar baris 41 dan 75) menjadi:

```gdscript
_lewati.text = "Tahan %s untuk melewati" % PengaturanInput.teks("interaksi")
```

### 9.4 `Bab0_Prolog/Umum_Prolog/layar_teks.gd`

Ganti (sekitar baris 76):

```gdscript
_petunjuk.text = "[E] lanjut"
```

menjadi:

```gdscript
_petunjuk.text = "%s lanjut" % PengaturanInput.teks("lanjut")
```

---

## 10. Langkah 7 — Prompt lain di scene Bab 0–3 (opsional, disarankan)

Banyak scene masih menulis prompt langsung, misalnya:

```gdscript
_petunjuk("[E] Interaksi")
_petunjuk("[R] Petunjuk")
_petunjuk("[Shift] Menghindar")
_petunjuk("[Klik Kiri/K] Gelombang Resonansi")
```

Secara fungsi tetap jalan setelah mapping controller aktif, tetapi teksnya masih menyebut tombol keyboard. Untuk konsistensi, ganti pola berikut:

| Lama | Baru |
|---|---|
| `_petunjuk("[E] Interaksi")` | `_petunjuk(PengaturanInput.prompt("interaksi", "Interaksi"))` |
| `_petunjuk("[R] Petunjuk")` | `_petunjuk(PengaturanInput.prompt("baca", "Petunjuk"))` |
| `_petunjuk("[Q] Pindai")` | `_petunjuk(PengaturanInput.prompt("pindai", "Pindai"))` |
| `_petunjuk("[J] Jurnal")` | `_petunjuk(PengaturanInput.prompt("jurnal", "Jurnal"))` |
| `_petunjuk("[Shift] Menghindar")` | `_petunjuk("Tahan %s Menghindar" % PengaturanInput.teks("lari"))` |
| `_petunjuk("[Klik Kiri/K] Gelombang Resonansi")` | `_petunjuk(PengaturanInput.prompt("resonansi", "Gelombang Resonansi"))` |
| `_petunjuk("[Space] Melompat")` | `_petunjuk(PengaturanInput.prompt("lompat", "Melompat"))` |

File yang punya prompt seperti ini antara lain:
- `Bab0_Prolog/Adegan4_KoridorSektor07/adegan4_koridor.gd`
- `Bab0_Prolog/Adegan5_RuangArtefak/adegan5_artefak.gd`
- `Bab1_GerbangKhatulistiwa/Adegan2_ReruntuhanKarantina/adegan2_karantina.gd`
- `Bab1_GerbangKhatulistiwa/Adegan3_RuangDekontaminasi/adegan3_dekontaminasi.gd`
- `Bab1_GerbangKhatulistiwa/Adegan5_PintuRimba/adegan5_pintu_rimba.gd`
- `Bab2_RimbaNiskala/Adegan1_AmbangKanopi/adegan1_ambang_kanopi.gd`
- `Bab2_RimbaNiskala/Adegan2_JejakYangBerubah/adegan2_jejak.gd`
- `Bab2_RimbaNiskala/Adegan3_MakhlukYangBelajar/adegan3_makhluk.gd`
- `Bab2_RimbaNiskala/Adegan4_KolamMemori/adegan4_kolam.gd`

Langkah ini tidak wajib untuk membuat controller berfungsi; hanya untuk merapikan teks.

---

## 11. Langkah 8 — Keyboard virtual Fight Mode (opsional)

Lakukan ini hanya jika ingin Fight Mode **sepenuhnya** bisa dimainkan dengan controller.

### 11.1 Tambah variabel

Di `Bab1_GerbangKhatulistiwa/Umum_Bab1/fight_mode.gd`, dekat variabel lain:

```gdscript
var _papan_huruf: GridContainer
```

### 11.2 Panggil pembuatan papan di `_bangun_ui`

Di akhir fungsi `_bangun_ui()`, setelah `_waktu` ditambahkan, tambahkan:

```gdscript
	_bangun_papan_huruf(akar)
```

### 11.3 Tambah fungsi papan huruf

Tambahkan sebelum fungsi `_label`:

```gdscript
func _bangun_papan_huruf(akar: Control) -> void:
	if not PengaturanInput.apakah_controller():
		return

	var info := _label("D-Pad: pilih huruf · A: ketik", 6, Color(0.7, 0.8, 0.85))
	info.position = Vector2(198, 226)
	info.size = Vector2(180, 8)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	akar.add_child(info)

	_papan_huruf = GridContainer.new()
	_papan_huruf.columns = 7
	_papan_huruf.add_theme_constant_override("h_separation", 2)
	_papan_huruf.add_theme_constant_override("v_separation", 2)
	_papan_huruf.position = Vector2(198, 236)
	_papan_huruf.visible = false
	akar.add_child(_papan_huruf)

	var tombol_huruf: Array[Button] = []
	for i in 26:
		var huruf := String.chr(65 + i)
		var b := Button.new()
		b.text = huruf
		b.custom_minimum_size = Vector2(24, 16)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", 7)
		b.pressed.connect(_ketik_huruf.bind(huruf))
		_papan_huruf.add_child(b)
		tombol_huruf.append(b)

	# Navigasi fokus 7 kolom: kiri/kanan/atas/bawah mengikuti posisi huruf,
	# bukan urutan node.
	for i in tombol_huruf.size():
		var b := tombol_huruf[i]
		var kolom := i % 7
		if kolom > 0:
			b.focus_neighbor_left = b.get_path_to(tombol_huruf[i - 1])
		if kolom < 6 and i + 1 < tombol_huruf.size():
			b.focus_neighbor_right = b.get_path_to(tombol_huruf[i + 1])
		if i >= 7:
			b.focus_neighbor_top = b.get_path_to(tombol_huruf[i - 7])
		if i + 7 < tombol_huruf.size():
			b.focus_neighbor_bottom = b.get_path_to(tombol_huruf[i + 7])

func _ketik_huruf(huruf: String) -> void:
	if not aktif:
		return
	var sebelum := manager.typed_index
	manager.type_character(huruf)
	if manager.typed_index > sebelum:
		_bunyi(BUNYI_BENAR, -20.0)

func _tampilkan_papan_huruf(tampil: bool) -> void:
	if _papan_huruf == null:
		return
	_papan_huruf.visible = tampil
	if tampil and _papan_huruf.get_child_count() > 0:
		(_papan_huruf.get_child(0) as Button).grab_focus()
	elif not tampil:
		get_viewport().gui_release_focus()
```

### 11.4 Tampilkan saat pertarungan aktif

Di `mulai()`, setelah:

```gdscript
	await _pemberitahuan()
	aktif = true
```

tambahkan:

```gdscript
	_tampilkan_papan_huruf(true)
```

Saat kalah, di awal `_pilihan_kalah()`, tambahkan:

```gdscript
	_tampilkan_papan_huruf(false)
```

Setelah pemain memilih “Coba Lagi” dan `aktif = true`, tambahkan lagi:

```gdscript
	_tampilkan_papan_huruf(true)
```

Di akhir `mulai()`, sebelum `return true`, tambahkan:

```gdscript
	_tampilkan_papan_huruf(false)
```

Di `hentikan()`, tambahkan:

```gdscript
	_tampilkan_papan_huruf(false)
```

Dengan ini:
- keyboard tetap bisa mengetik seperti biasa;
- controller bisa memilih huruf dengan D-Pad/stik dan menekan `A`;
- papan huruf hanya muncul di mode controller.

---

## 12. Langkah 9 — Pengujian

### 12.1 Tanpa controller

1. Jalankan proyek.
2. Di layar PILIH KONTROL, tombol CONTROLLER harus nonaktif dan ada tulisan “Stik belum terdeteksi”.
3. Pilih KEYBOARD + MOUSE.
4. Mainkan Prolog:
   - A/D bergerak
   - Spasi lompat
   - Shift lari/hindar
   - E interaksi
   - R baca
   - Q pindai
   - J jurnal
   - Esc jeda
5. Dialog: Spasi/Enter/klik lanjut, tahan E lewati.
6. Pilihan dialog: W/S + E, atau angka 1/2/3.
7. Jurnal: W/S pilih, J/Esc tutup.

### 12.2 Dengan controller

1. Hubungkan controller sebelum membuka game.
2. Layar PILIH KONTROL harus menampilkan jumlah stik yang terdeteksi.
3. Pilih CONTROLLER.
4. Uji:
   - stik/D-Pad kiri-kanan: bergerak
   - A: lompat / lanjut dialog / konfirmasi menu
   - RT ditahan: lari
   - RT diketuk: hindar
   - X: interaksi
   - LB: baca
   - Y: pindai
   - RB: jurnal
   - LT: Gelombang Resonansi
   - Start: jeda
   - B: kembali/tutup
   - D-Pad + A: pilih dialog/menu
5. Uji cabut controller saat game berjalan, lalu buka layar pilihan: mode controller harus otomatis kembali ke keyboard jika stik tidak ada.
6. Tutup game, buka lagi: layar PILIH KONTROL harus menyorot pilihan terakhir.

### 12.3 Fight Mode

- Mode keyboard: tetap mengetik seperti biasa.
- Mode controller tanpa keyboard virtual: Fight Mode masih butuh keyboard. Ini sesuai batasan.
- Mode controller dengan keyboard virtual: D-Pad pilih huruf, A ketik. Pastikan kata `DEFENSE`, `PUKUL`, `HANTAM` bisa diselesaikan.

---

## 13. Checklist perubahan

- [ ] `Script/pengaturan_input.gd` dibuat
- [ ] `Script/pilih_kontrol.gd` dibuat
- [ ] `Scene/pilih_kontrol.tscn` dibuat
- [ ] `project.godot`: autoload `PengaturanInput` ditambahkan
- [ ] `project.godot`: `run/main_scene` diarahkan ke `pilih_kontrol.tscn`
- [ ] `Umum/Dialog/gelembung.gd` memakai `ui_accept`
- [ ] `Umum/Dialog/pilihan.gd` memakai `ui_up` / `ui_down` / `ui_accept`
- [ ] `Umum/Arsip/jurnal_hud.gd` memakai `ui_up` / `ui_down` / `ui_cancel`
- [ ] `Script/pause.gd` memakai `PengaturanInput.daftar_kontrol()` dan `ui_cancel` untuk tombol B
- [ ] `adegan3_dekontaminasi.gd` memakai action `lari`
- [ ] Teks tutorial dan sinematik memakai `PengaturanInput.teks()`
- [ ] Keyboard virtual Fight Mode (opsional) ditambahkan
- [ ] Diuji dengan keyboard
- [ ] Diuji dengan controller
- [ ] Diuji simpan/buka ulang game

---

## 14. Rollback

Jika ada masalah:

1. Tutup Godot.
2. Kembalikan folder dari backup.
3. Atau minimal:
   - hapus `Script/pengaturan_input.gd`
   - hapus `Script/pilih_kontrol.gd`
   - hapus `Scene/pilih_kontrol.tscn`
   - kembalikan `run/main_scene` ke `uid://bakxatpqrysgb`
   - hapus baris `PengaturanInput` dari `[autoload]`
   - kembalikan script yang diubah dari backup
