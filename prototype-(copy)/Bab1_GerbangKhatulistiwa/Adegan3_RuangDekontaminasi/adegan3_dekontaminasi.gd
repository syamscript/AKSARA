# BAB 1 - ADEGAN 3: RUANG DEKONTAMINASI  (sinematik -> gameplay)  - Fight Mode mengetik (latihan)
# Naskah: storyline Bab 1 Adegan 3. Urutan:
#   0. Pintu dekontaminasi terbuka setelah peringatan Nara (Adegan 2); masuk -> pintu menutup di belakang.
#   1. Ruangan bundar besar; mayat penjaga memegang gagang logam. Mutan kristal (golem) jatuh dari ventilasi di belakang Aksa.
#      ALYA (mundur) "Aksa, di belakangmu!" -> waktu melambat + prompt [Shift]: AKSA (menghindar) "Gerakannya lebih lambat..."
#   2. Mutan menerjang; Aksa berguling ke mayat penjaga & mengambil gagang. Prompt "[Klik Kiri] untuk Serang": bilah energi
#      biru menyala (kilat menyilaukan mutan) -> "SWORD SABER DIPEROLEH". NARA / AKSA.
#   3. Tutorial serangan 3 hit = FIGHT MODE latihan (Umum_Bab1/fight_mode.gd): ketik TANGKIS saat diserang, PUKUL / HANTAM
#      untuk menyerang; HP mutan 3 (= 3 hit); salah ketik tidak mengurangi HP Aksa. Mutan tumbang lalu memudar.
#   4. ALYA / AKSA / NARA ("Simpan senjatamu"). Bilah dipadamkan. Pintu ke aula terbuka.
extends Node2D

const GerakAman = preload("res://Umum/Gerak/gerak_aman.gd")
const Percakapan = preload("res://Umum/Dialog/percakapan.gd")
const Sinematik = preload("res://Umum/Dialog/sinematik.gd")
const PintuGeser = preload("res://Umum/Pintu/pintu_geser.gd")
const PetunjukLayar = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/petunjuk_layar.gd")
const FightMode = preload("res://Bab1_GerbangKhatulistiwa/Umum_Bab1/fight_mode.gd")
const Golem = preload("res://Script/Combat/golem.gd")
const BUNYI_JATUH := preload("res://SFX/Player/land_heavy_02.wav")
const BUNYI_PINTU := preload("res://SFX/Environment/blast_door.wav")
const BUNYI_KILAT := preload("res://SFX/Resonansi/resonance_activate.wav")

@export var tujuan_lawan := "Kalahkan mutan"            # BUKAN dari naskah (teks HUD)
@export var tujuan_akhir := "Masuki aula utama"                            # BUKAN dari naskah (teks HUD)
@export var x_berhenti := 3730.0        # kaki Aksa saat mutan jatuh
@export var posisi_ulang := Vector2(0.0, 0.0)   # <- isi dengan Position Player di awal Adegan 2 dari Inspector
@onready var pintu_masuk: Node2D = get_node("../Koridor/PintuDekontaminasi")
@onready var ventilasi: Node2D = get_node("../Dekontaminasi/Ventilasi")
@onready var pintu_aula: Node2D = get_node("../Dekontaminasi/PintuAula")

var _akar: Node2D
var _pemain: CharacterBody2D
var _alya
var _nara
var _sin
var pintu_terbuka := false
var mulai := false
var selesai := false
var mutan: Node2D
var fight
var lapis_time_stop = null

func _ready() -> void:
	_akar = get_parent()
	get_node("../Dekontaminasi/PemicuMasuk").body_entered.connect(_masuk)
	_siapkan.call_deferred()

func _siapkan() -> void:
	_pemain = _akar.find_child("Player", true, false) as CharacterBody2D
	_alya = get_tree().get_first_node_in_group("alya")
	_nara = get_tree().get_first_node_in_group("nara")

func _process(_d: float) -> void:
	# pintu dekontaminasi terbuka setelah peringatan Nara (akhir Adegan 2) saat Aksa mendekat
	if pintu_terbuka or _pemain == null:
		return
	var a2 = get_node("../Adegan2")
	if a2.peringatan_selesai and _kaki().x > pintu_masuk.global_position.x - 120.0:
		pintu_terbuka = true
		_bunyi(BUNYI_PINTU, -6.0)
		PintuGeser.buka(pintu_masuk.get_node("Daun"), 1.0)
		(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
		var hud = get_tree().get_first_node_in_group("tujuan_hud")
		if hud:
			hud.selesai()

# ------------------------------------------------------------------ ALUR
func _masuk(b: Node) -> void:
	if b != _pemain or mulai:
		return
	mulai = true
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	_tutup_pintu_masuk()
	if _alya and _alya.global_position.x < pintu_masuk.global_position.x + 40.0:
		_alya.global_position = Vector2(pintu_masuk.global_position.x + 90.0, 612.0)
	_sin = Sinematik.new()
	add_child(_sin)
	_sin.bilah(true)
	# Aksa melangkah ke tengah ruangan, menatap mayat penjaga
	await _jalan_ke(x_berhenti)
	await _tunggu(0.6)
	# 1 - mutan kristal jatuh perlahan dari ventilasi tepat di atas Aksa
	if _akar.has_method("musik_tegang"):
		_akar.musik_tegang(true, 0.6)
	mutan = Golem.new()
	mutan.lantai_y = ventilasi.global_position.y + 30.0
	mutan.set("_arah", 1.0)
	get_node("../Dekontaminasi").add_child(mutan)
	mutan.global_position = Vector2(_kaki().x, ventilasi.global_position.y + 30.0)
	mutan.hadap(1.0)
	mutan.bekukan() # <- cuma baris ini yang baru, sisipkan di sini
	if _alya:
		_alya.pergi_ke(_alya.global_position.x - 40.0, 0.8)        # (mundur)
	await Percakapan.putar(self, ["ALYA|Aksa, di belakangmu!"])
	if _alya:
		_alya.lepas_arahan()
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	_pemain.velocity = Vector2.ZERO
	# mutan sudah terlihat di kamera Aksa: melayang sebentar sebelum benar-benar terjatuh
	await _tunggu(0.6)
	var y_pemicu := maxf(mutan.global_position.y + 10.0, _kaki().y - 110.0)
	var tw_awal := create_tween()
	tw_awal.set_ignore_time_scale(true)
	tw_awal.tween_property(mutan, "global_position:y", y_pemicu, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw_awal.finished
	time_stop_mulai()
	# prompt [Shift] baru muncul saat jendela menghindar terbuka (dulu muncul di awal, padahal Shift saat itu menghanguskan kesempatan)
	# fase lambat pertama: belum boleh menghindar, Shift ditekan sekarang tidak dihitung
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	# titik kena = rambut Aksa, BUKAN tanah (640.0)
	var y_rambut := _kaki().y - 104.0
	var y_sempurna := y_rambut - 36.0
	var tw_tunggu := create_tween()
	tw_tunggu.set_ignore_time_scale(true)           # jangan dilambatkan time_scale lagi
	tw_tunggu.tween_property(mutan, "global_position:y", y_sempurna, 1.25).set_trans(Tween.TRANS_LINEAR)
	# anti-spam: Shift ditekan/ditahan sebelum jendelanya = kesempatan hangus
	var kesempatan_hangus := false
	while tw_tunggu.is_running():
		if Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT) or (PengaturanInput.apakah_controller() and Input.is_action_pressed("dash")):
			kesempatan_hangus = true
		await _frame()
	# jendela perfect dodge dibuka hanya kalau Shift belum pernah ditekan
	if not kesempatan_hangus:
		_pemain.terkunci = false
		_pemain.boleh_menghindar = true
		_petunjuk("%s Menghindar" % PengaturanInput.teks("dash"))
	var tw_lambat := create_tween()
	tw_lambat.set_ignore_time_scale(true)           # jangan dilambatkan time_scale lagi
	tw_lambat.tween_property(mutan, "global_position:y", y_rambut, 0.35).set_trans(Tween.TRANS_LINEAR)
	# easter egg: mutan hendak menyentuh batas tumbang -> kunci Aksa diam-diam dibuka
	var easter_egg_terbuka := false
	while tw_lambat.is_running() and not _pemain.menghindar:
		if not easter_egg_terbuka and mutan.global_position.y >= y_rambut - 18.0:
			easter_egg_terbuka = true
			_pemain.terkunci = false
		await _frame()
	_tutup_petunjuk()
	var lolos_easter_egg := easter_egg_terbuka and absf(_kaki().x - mutan.global_position.x) > 32.0
	if not _pemain.menghindar and not lolos_easter_egg:
		# gagal menghindar: mutan menimpa Aksa -> Aksa tumbang, efek selesai, ulang dari Adegan 2
		time_stop_selesai()
		var tw_pukul := create_tween()
		tw_pukul.tween_property(mutan, "global_position:y", 640.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_bunyi(BUNYI_JATUH, -2.0)
		_guncang()
		_pemain.terkunci = true
		_pemain.boleh_menghindar = false
		if _pemain.has_method("tumbang"):
			_pemain.tumbang()
		time_stop_selesai()
		await _tunggu(1.4)
		if is_instance_valid(mutan):
			mutan.queue_free()
		if _akar.has_method("musik_tegang"):
			_akar.musik_tegang(false)
		_sin.bilah(false)
		mulai = false
		if _pemain.has_method("bangkit"):
			_pemain.bangkit()
		_pemain.velocity = Vector2.ZERO
		_pemain.global_position = get_node("../Koridor/TitikKembali").global_position + Vector2(-70, -142)
		PintuGeser.buka(pintu_masuk.get_node("Daun"), 1.0)
		(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
		pintu_terbuka = true
		_pemain.terkunci = false
		_pemain.boleh_menghindar = true
		return
	# berhasil menghindar (Shift ditekan): efek selesai, sisa jatuhnya dijatuhkan cepat
	time_stop_selesai()
	tw_lambat.kill()
	if mutan.global_position.y < 639.0:
		var tw_jatuh := create_tween()
		tw_jatuh.set_ignore_time_scale(true)           # <- tambahkan baris ini
		tw_jatuh.tween_property(mutan, "global_position:y", 640.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw_jatuh.finished
		mutan.lanjutkan()
	_bunyi(BUNYI_JATUH, -2.0)
	_guncang()
	# Aksa spontan menghadap mutan yang baru jatuh
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var kanan := mutan.global_position.x > _pemain.global_position.x
	_pemain.facing = "kanan" if kanan else "kiri"
	aksa.flip_h = not kanan
	aksa.play("idle")
	if _alya:
		_alya.pergi_ke(_alya.global_position.x - 40.0, 0.8)        # (mundur)
	await Percakapan.putar(self, ["ALYA|Aksa, di belakangmu!"])
	if _alya:
		_alya.lepas_arahan()
	# kunci Aksa sejak awal urutan jatuh: tidak bisa berjalan selama mutan melayang & terjatuh
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	_pemain.velocity = Vector2.ZERO
	

	# AKSA (menghindar): mutan menerjang normal dulu ke arah Aksa, Aksa terkunci
	_pemain.terkunci = true
	_pemain.boleh_menghindar = false
	_pemain.velocity = Vector2.ZERO
	var x_sasaran := _kaki().x
	mutan.terjang_ke(x_sasaran)
	await _tunggu(0.08)        # ancang-ancang: pukulan belum diluncurkan
	# time stop dimulai tepat saat mutan hendak meluncurkan pukulan; sisa terjangan melambat
	time_stop_mulai()
	# prompt [Shift] baru muncul saat jendela menghindar terbuka (dulu muncul di awal, padahal Shift saat itu menghanguskan kesempatan)
	# fase lambat pertama: belum boleh menghindar, Shift ditekan sekarang menghanguskan kesempatan (anti-spam)

	var waktu := 0.0
	while waktu < 0.40:
		if Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT) or (PengaturanInput.apakah_controller() and Input.is_action_pressed("dash")):
			kesempatan_hangus = true
		await _tunggu(0.05)
		waktu += 0.05
	# jendela perfect dodge: Shift hanya sah 0,60 detik terakhir sebelum pukulan mengenai Aksa
	if not kesempatan_hangus:
		_pemain.terkunci = false
		_pemain.boleh_menghindar = true
		_petunjuk("%s Menghindar" % PengaturanInput.teks("dash"))

	while waktu < 0.60 and not _pemain.menghindar:
		await _tunggu(0.05)
		waktu += 0.05
	_tutup_petunjuk()
	# easter egg: kesempatan rahasia terakhir — Shift di saat paling akhir tetap dihitung menghindar
	if not _pemain.menghindar:
		_pemain.terkunci = false
		_pemain.boleh_menghindar = true
		var tunggu_easter := 0.0
		while tunggu_easter < 0.10 and not _pemain.menghindar:
			await _tunggu(0.02)
			tunggu_easter += 0.02
	if not _pemain.menghindar:
		# serangan mutan berhasil mengenai Aksa -> Aksa tumbang, efek selesai, ulang dari Adegan 2
		time_stop_selesai()
		_pemain.terkunci = true
		_pemain.boleh_menghindar = false
		if _pemain.has_method("kedip_merah"):
			_pemain.kedip_merah()
		_guncang()
		if _pemain.has_method("tumbang"):
			_pemain.tumbang()
		time_stop_selesai()
		await _tunggu(1.4)
		if is_instance_valid(mutan):
			mutan.queue_free()
		if _akar.has_method("musik_tegang"):
			_akar.musik_tegang(false)
		_sin.bilah(false)
		mulai = false
		if _pemain.has_method("bangkit"):
			_pemain.bangkit()
		_pemain.velocity = Vector2.ZERO
		_pemain.global_position = get_node("../Koridor/TitikKembali").global_position + Vector2(-70, -142)
		PintuGeser.buka(pintu_masuk.get_node("Daun"), 1.0)
		(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
		pintu_terbuka = true
		_pemain.terkunci = false
		_pemain.boleh_menghindar = true
		return
	# berhasil menghindar (Shift ditekan): efek selesai, waktu kembali normal
	time_stop_selesai()
	await _tunggu(0.35)
	_pemain.terkunci = true
	await Percakapan.putar(self, ["AKSA|Gerakannya lebih lambat dari yang di atas, tapi..."])
	
	# 3 - tutorial serangan 3 hit: FIGHT MODE 
	if _alya:
		_alya.jaga_di(Vector2(pintu_masuk.global_position.x + 120.0, 612.0))   # Alya tetap mundur di dekat pintu
	await mutan.jalan_ke(_kaki().x - 64.0, 80.0)
	_atur_tujuan(tujuan_lawan)
	var cara := "D-Pad kiri/kanan: tekan panah sesuai urutan" if PengaturanInput.apakah_controller() else "Ketik kata yang muncul"
	_petunjuk("%s: [TANGKIS] saat diserang, [PUKUL] / [HANTAM] untuk menyerang" % cara, false, 6.0)   # BUKAN dari naskah
	fight = FightMode.buat(self)
	await fight.mulai(_pemain, mutan, {
		"kata_bertahan": "TANGKIS", "kata_serang": ["PUKUL", "HANTAM"], "hp_monster": 3,
		"durasi": 2.0, "tanpa_kalah": true, "label_bertahan": "Tangkis"})
	_sin.bilah(false)
	await _menang()

func _menang() -> void:
	if selesai:
		return
	selesai = true
	if is_instance_valid(mutan) and mutan.has_method("padam"):
		mutan.padam()
	if _akar.has_method("musik_tegang"):
		_akar.musik_tegang(false)
	_tutup_petunjuk()
	if _alya:
		_alya.jaga_di(null)
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.selesai()
	await _tunggu(1.2)
	_pemain.terkunci = true
	await Percakapan.putar(self, [
		"ALYA|Wow. Aku tidak tahu uji coba di Sektor 07 termasuk latihan bela diri.",
		"AKSA|Gerakanku hanya insting. Seolah-olah... lenganku tahu cara bertarung.",
		"NARA|Tubuhmu menyimpan memori lebih dari yang kau sadari. Ada lebih banyak dari mereka di depan.",
	])

	_pemain.terkunci = false
	# pintu otomatis menuju aula terbuka
	_bunyi(BUNYI_PINTU, -6.0)
	PintuGeser.buka(pintu_aula.get_node("Daun"), 1.0)
	(pintu_aula.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", true)
	await _tunggu(2.4)
	_atur_tujuan(tujuan_akhir)

# ------------------------------------------------------------------ pembantu
## Petunjuk layar: yang baru menutup yang lama. lama > 0 = tutup otomatis.
var _p_aktif = null
func _petunjuk(teks: String, kedip := true, lama := 0.0) -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()
	var p = PetunjukLayar.tampil(self, teks, kedip)
	_p_aktif = p
	if lama > 0.0:
		await _tunggu(lama)
		if is_instance_valid(p):
			p.tutup()

func _tutup_petunjuk() -> void:
	if _p_aktif and is_instance_valid(_p_aktif):
		_p_aktif.tutup()

func _kaki() -> Vector2:
	var s := _pemain.get_node("CollisionShape2D") as CollisionShape2D
	return s.global_position + Vector2(0, (s.shape as CapsuleShape2D).height / 2.0 * s.global_scale.y)

func _jalan_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	var arah := signf(x - dari)
	aksa.play("walk")
	aksa.flip_h = arah < 0.0
	_pemain.facing = "kanan" if arah > 0.0 else "kiri"
	var tw := create_tween()
	var dx := GerakAman.dx_aman(_pemain, x - dari)          # jangan menembus dinding
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + dx, maxf(absf(dx) / 120.0, 0.2))
	_pemain.velocity = Vector2(arah * 60.0, 0)
	await tw.finished
	_pemain.velocity = Vector2.ZERO
	aksa.play("idle")

## Berguling: gerak cepat + sprite berputar sekali (pose berguling = slot tim)
func _berguling_ke(x: float) -> void:
	var aksa := _pemain.get_node("Aksa") as AnimatedSprite2D
	var dari := _kaki().x
	var dx := GerakAman.dx_aman(_pemain, x - dari)          # jangan menembus dinding
	var tw := create_tween().set_parallel()
	tw.tween_property(_pemain, "global_position:x", _pemain.global_position.x + dx, 0.4).set_trans(Tween.TRANS_SINE)
	var putar_awal := aksa.rotation
	tw.tween_property(aksa, "rotation", putar_awal + TAU * signf(x - dari), 0.4)
	await tw.finished
	aksa.rotation = 0.0
	_bunyi(preload("res://SFX/Player/cloth_move_01.wav"), -8.0)

func _tutup_pintu_masuk() -> void:
	var daun := pintu_masuk.get_node("Daun") as Sprite2D
	_bunyi(BUNYI_PINTU, -6.0)
	var tinggi := float(daun.texture.get_height())
	var lebar := float(daun.texture.get_width())
	daun.region_enabled = true
	daun.visible = true
	var tw := create_tween()
	tw.tween_method(func(h: float) -> void:
		daun.region_rect = Rect2(0, tinggi - h, lebar, h)
		daun.position.y = -33.0 - tinggi / 2.0 + h / 2.0, 0.0, tinggi, 0.6)
	(pintu_masuk.get_node("Penghalang/Bentuk") as CollisionShape2D).set_deferred("disabled", false)

func _guncang() -> void:
	var cam := _pemain.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var tw := create_tween()
	for i in 6:
		tw.tween_property(cam, "offset", Vector2(randf_range(-4, 4), randf_range(-4, 4)) * float(Engine.get_meta("getaran", 1.0)), 0.04)
	tw.tween_property(cam, "offset", Vector2.ZERO, 0.05)

func _kilat_layar() -> void:
	var lapis := CanvasLayer.new()
	lapis.layer = 30
	var r := ColorRect.new()
	r.color = Color(0.7, 0.95, 1, 0.7)
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.5)
	tw.tween_callback(lapis.queue_free)
	
## Efek time stop: lapisan biru pucat + slow-mo menyala terus sampai _time_stop_selesai() dipanggil.
func time_stop_mulai() -> void:
	Engine.time_scale = 0.25
	var lapis := CanvasLayer.new()
	lapis.layer = 40
	var r := ColorRect.new()
	r.color = Color(0.55, 0.85, 1.0, 0.30)
	r.size = Vector2(576, 324)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lapis.add_child(r)
	add_child(lapis)
	lapis_time_stop = lapis

## Akhiri efek time stop: waktu kembali normal, lapisan memudar lalu dibuang.
func time_stop_selesai() -> void:
	Engine.time_scale = 1.0
	if lapis_time_stop == null or not is_instance_valid(lapis_time_stop):
		lapis_time_stop = null
		return
	var lapis = lapis_time_stop
	lapis_time_stop = null
	var r := lapis.get_child(0) as ColorRect
	var tw := r.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_property(r, "color:a", 0.0, 0.25)
	tw.tween_callback(lapis.queue_free)

func _atur_tujuan(teks: String) -> void:
	var hud = get_tree().get_first_node_in_group("tujuan_hud")
	if hud:
		hud.atur(teks)

func _bunyi(s: AudioStream, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = db
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame

func _tunggu(detik: float) -> void:
	await (Engine.get_main_loop() as SceneTree).create_timer(detik, false, false, true).timeout
