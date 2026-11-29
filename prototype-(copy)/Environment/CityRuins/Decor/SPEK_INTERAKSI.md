# Spesifikasi Objek Interaktif – Bab 3 Kota Ananta (Gedung Hunian, Area 3)

Untuk: **Programmer (Faathir / Asyam)**
Visual & scene: sudah ada di `Environment/CityRuins/Decor/Interaktif/`. **Belum ada script sama sekali.**
Tugas programmer: menempelkan script ke root node tiap scene dan menyambungkan logikanya sesuai dokumen ini.

Semua scene tidak punya collision fisik (hanya `Area2D` untuk deteksi), jadi jalur level tidak berubah.
`Area2D` diset `collision_layer = 0`, `collision_mask = 1`. Sesuaikan `mask` dengan layer Player kalau berbeda.

---

## Alur gameplay di gedung ini

1. Aksa masuk dari lantai bawah (kiri). Lampu plafon mati, kapsul gelap, terminal berlambang **merah**.
2. **Papan Arsip** (tekan **R**) → catatan evakuasi hari terakhir Ananta → masuk jurnal. Isinya memberi petunjuk: *"listrik distrik dimatikan dari terminal di ujung koridor"*.
3. **Terminal Resonansi** (tekan **E** = Resonansi) → lambang jadi **hijau**, lalu berurutan:
   - 5 **LampuPlafon** menyala satu per satu (jeda ±0,15 detik), sebagai feedback.
   - 2 **KapsulEnergi** menyala.
   - **PintuUnit07** di lantai atas terbuka (kusen hijau, daun pintu hilang).
   - Nara: *"Jaringan distrik merespons Resonansimu."*
4. Aksa naik ke lantai atas. Saat lewat **EchoWarga**, hologram warga muncul dan memutar dialog Echo (storyline Bab 3, Adegan 2 dan 3), lalu padam.
5. **PintuUnit07** (tekan **E**) → masuk ruang unit. Isinya fragmen arsip opsional, ditentukan tim.

---

## Kontrak tiap scene (nama node = yang dipakai di script)

### 1. `terminal_resonansi.tscn` → root `TerminalResonansi` (Node2D)
| Node | Fungsi |
|---|---|
| `Mati` (Sprite2D) | tampil saat awal |
| `Aktif` (Sprite2D, hidden) | tampil setelah Resonansi |
| `AreaInteraksi` (Area2D) | pemain masuk → `PromptE.visible = true`, keluar → false |
| `PromptE` (Sprite2D, hidden) | ikon tombol E |

- **Saran script:** `@export var target: Array[NodePath]` berisi daftar node yang dinyalakan (lampu, kapsul, pintu), plus `signal diaktifkan`.
- Input: action `interaksi` (E) saat pemain di area dan terminal belum aktif.
- Sekali aktif tidak bisa dimatikan. Simpan statusnya ke checkpoint.

### 2. `pintu_terkunci.tscn` → root `PintuTerkunci`
| Node | Fungsi |
|---|---|
| `KusenMati` / `KusenAktif` | kusen abu (terkunci) / hijau (terbuka) |
| `DaunPintu` | daun pintu; saat dibuka bisa di-tween naik 64 px lalu `visible = false` |
| `AreaInteraksi` + `PromptE` | prompt E hanya muncul kalau pintu sudah terbuka |

- Fungsi `buka()` dipanggil oleh terminal.
- E saat terbuka → pindah ke ruang unit (scene lain atau teleport). Ditentukan tim.

### 3. `kapsul_energi.tscn` → root `KapsulEnergi`
- `Mati` / `Aktif`. Fungsi `nyalakan()` → tukar visibility. Opsional: `PointLight2D` cyan kecil.

### 4. `lampu_plafon.tscn` → root `LampuPlafon`
- `Mati` / `Nyala`. Origin ada di titik gantung plafon.
- Fungsi `nyalakan(jeda)`. Opsional: `PointLight2D` kuning lembut. Pakai tekstur light buatan tim, **jangan** `light_cyan.png` (buatan AI).

### 5. `echo_hologram.tscn` → root `EchoKota`
| Node | Fungsi |
|---|---|
| `Hologram` (AnimatedSprite2D, hidden, anim `idle` 6 fps) | sosok warga hologram |
| `AreaPemicu` (Area2D 160×96) | pemain masuk pertama kali → tampilkan Hologram + jalankan dialog |

- Saran: modulate alpha berkedip (0.5–0.8) supaya terasa rusak.
- Setelah dialog selesai, padamkan (fade out). Sekali saja per playthrough.
- Teks dialog ambil dari storyline Bab 3 (SISTEM KOTA / ECHO PETUGAS).

### 6. `papan_arsip.tscn` → root `PapanArsip`
- `Papan`, `AreaInteraksi` (di bawah papan, setinggi pemain), `PromptR` (hidden).
- Tekan **R** (action baca petunjuk) → tampilkan teks catatan evakuasi, lalu tambahkan ke jurnal (GDD: menu jurnal).

---

## Posisi di level (`dekor_ananta.tscn` → node `Interaktif`)

| Node | Lantai | Keterangan |
|---|---|---|
| `PapanEvakuasi` | bawah | dinding, di tengah koridor |
| `TerminalDistrik` | bawah | dekat ujung kanan koridor |
| `KapsulA`, `KapsulB` | bawah | mengapit terminal |
| `Lampu152` … `Lampu184` | plafon lantai bawah | 5 buah |
| `PintuUnit07` | atas | pintu unit hunian terkunci |
| `EchoWarga` | atas | di tengah Distrik Hunian |

Posisi boleh digeser di editor Godot karena semua Node2D biasa.

## Catatan
- Prompt E/R memakai sprite dari *Simple Keyboard Input Prompts* (CC0). Kalau HUD tim sudah punya prompt sendiri, ganti saja.
- Kredit semua sprite ada di `CREDITS_DEKOR.md`.
