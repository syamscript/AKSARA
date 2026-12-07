extends RefCounted
## Isi layar Kredit (menu utama). Disimpan sebagai script supaya pasti ikut ekspor game.
## Sumber: Kredit/CREDITS.md (bagian 1–4). Teks lisensi: Kredit/Lisensi/.
## Ubah di sini bila Kredit/CREDITS.md berubah.

## Nama anggota tim, diisi tim (contoh: "Nama — Peran"). Kosong = baris tidak ditampilkan.
const ANGGOTA_TIM: Array[String] = []

const BAGIAN := [
	["ASET TIM (Chill Chamber Studio)", [
		"Sprite Aksa (jalan, lari, pukul, hit, tendang) dan Alya",
		"Robot-Wayang (monster Prolog), NPC Prolog (Dr. Sagara, Aron, penjaga bot)",
		"Ikon Fragmen Arsip, bingkai Jurnal Arsip, gelembung teks",
	]],
	["GAMBAR (CC0 — OpenGameArt.org)", [
		"Stone Platformer Tileset — ArlanTR",
		"Dark Ground, Ground, Wall, Buildings — Kutejnikov",
		"Underground Sidescroller Background — Emcee Flesher",
		"Skyline Background — FabinhoSC",
		"City Scrollable Background Pixel Art — Quantiset",
		"Sci-fi Trooper — Septh",
		"Tech Base Modules, Smooth Physics Obstacle Props, Rough Industrial Combat Props,",
		"Lamps Lights n Torches, Nature Props Surface Forest, Plasma Electric Effect — Reactorcore",
		"Warped City 2, Warped Sci-Fi Lab, Warped Vehicles, MegaBot Areas Pack 1, Dancing Girl Sprites — ansimuz",
		"Indoor Office Appliances — semtex99",
		"Lamp Post — matepore",
		"Boy NPC — Blind Harpy Gamedev",
		"Framed Artwork — GotMop",
		"Oldschool FPS Decoration Sprites, The Guard — knekko",
		"Hexagonal Gemstones — binarystep",
		"Shrine or Gravestone — simranzenov",
		"Blue Ball — Pixel Archer",
		"Simple Keyboard Input Prompts — Pixel 3D X",
		"Sci-Fi Labs Tileset — Foozle / aimen23b (itch.io)",
		"16x16 Pipe Tileset — ARoachIFoundOnMyPillow",
	]],
	["GAMBAR (lisensi pembuat)", [
		"Legacy-Fantasy High Forest — Anokolisa (anokolisa.itch.io)",
		"Clouds — CraftPix.net (CraftPix File License)",
		"Golems Pack — MonoPixelArt (monopixelart.itch.io)",
		"Floating Demon — locotegames (locotegames.itch.io)",
		"Monsters Creatures Fantasy — Luiz Melo (luizmelo.itch.io), CC0",
		"Free Glowing Crystal — Frakassets (frakassets.itch.io), CC BY 4.0",
		"Evil Tree Pixel Art — Jose Moyano (jose-moyano.itch.io)",
		"Mossy Cavern — Maaot (maaot.itch.io)",
	]],
	["MUSIK (CC0 — OpenGameArt.org)", [
		"\"Biolumina\", \"Osmotic Memory\", \"Moonlit Lullaby for the Lost\" — Tsorthan Grove",
		"\"Melancholic Void\" — Gena Sealov",
		"\"Claimed by the Void\", \"Lone Scavenger\" — vitalezzz",
		"\"Mysterious Cave Theme Loop\" — beardalaxy",
		"\"Ancient Mysteries\", \"Battle for Mars\" — sperrylion (Sperry Lion LLC)",
		"\"Hidden Temple\", \"Epic Trial\" — Eldritch Grim",
		"\"The Final Mega Boss\", \"The Boss Approaches\" — Umplix",
		"\"Space Echo\" — Centurion_of_war",
	]],
	["EFEK SUARA", [
		"CDM Gamelan Sample Library — © 2014 Digitopia – Casa da Música (Artistic License 2.0)",
		"Metal Footsteps on Concrete, Park Ambiences — Thimras (CC0)",
		"Fridge Loop 1 — Kresiek The Furry (CC0)",
		"Impact Sounds, Sci-Fi Sounds, RPG Audio, Digital Audio,",
		"Interface Sounds, UI Audio — Kenney (kenney.nl, CC0)",
	]],
	["FONT (SIL Open Font License 1.1)", [
		"Pixelify Sans — The Pixelify Sans Project Authors",
		"Silkscreen — The Silkscreen Project Authors",
	]],
	["MESIN", [
		"Dibuat dengan Godot Engine (godotengine.org) — lisensi MIT",
	]],
]

const PENUTUP := "Teks lisensi lengkap ada di folder Kredit/Lisensi/ dan Kredit/CREDITS.md.\nTerima kasih kepada semua pembuat aset bebas di atas."


static func bbcode() -> String:
	var t := "[center][font_size=22]AKSARA[/font_size]\n[color=#4E9AA8]Chill Chamber Studio[/color]\n"
	for nama in ANGGOTA_TIM:
		t += nama + "\n"
	for b in BAGIAN:
		t += "\n\n[color=#4FF0F5]" + b[0] + "[/color]\n"
		for baris in b[1]:
			t += baris + "\n"
	t += "\n\n[color=#4E9AA8]" + PENUTUP + "[/color]\n\n[font_size=7][color=#4E9AA8]GODOT ENGINE[/color]\n"
	t += Engine.get_license_text().replace("[", "[lb]") + "[/font_size]\n[/center]"
	return t
