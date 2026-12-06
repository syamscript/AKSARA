# ALYA sebagai pendamping: mengikuti Aksa (berjalan, melompat naik, turun dari tepian), bisa berkomentar lewat gelembung.
# Sprite memakai Umum/Alya/Gambar/alya_final_lari_diam.png buatan tim (lari 8 frame, diam 4 frame, sel 128x128;
# arah kiri = flip; skala 0.61 agar setinggi lama). alya_final.png (satu pose) tetap disimpan.
# Alya tidak bertabrakan dengan Aksa. Posisinya selalu di belakang Aksa (berlawanan arah hadap).
# Adegan yang mengatur Alya (jaga_di / pergi_ke) tetap menang atas perilaku mengikuti ini.
# KAMERA ROMBONGAN: kalau Alya terpisah lantai/jauh dari Aksa, kamera Aksa sedikit menjauh (zoom out) dan bergeser
# ke tengah keduanya supaya Alya tetap terlihat. Kembali normal saat mereka berdekatan.
# SLOT TIM: kalau SpriteFrames Alya punya animasi "lompat", animasi itu dipakai saat di udara.
#           Selama belum ada, dipakai frame jalan pertama yang ditahan.
extends CharacterBody2D

const Gelembung = preload("res://Umum/Dialog/gelembung.gd")

@export var jarak_ikut := 46.0          # jarak di belakang Aksa
@export var kecepatan_jalan := 115.0
@export var kecepatan_lari := 210.0
@export var lompatan := -560.0           # sama kuat dengan lompatan Aksa
@export var jarak_teleport := 420.0      # tertinggal sejauh ini -> menyusul (memudar lalu muncul)
@export var batas_tersangkut := 1.4      # detik tidak bisa mendekat -> menyusul
@export var kamera_rombongan := true
@export var zoom_terjauh := 0.6         # batas zoom out (relatif terhadap zoom asli kamera Aksa)

var _pemain: CharacterBody2D
var _arah_pemain := 1.0
var _bicara := false
var _lompat_ke := 0                       # jumlah lompatan sejak menyentuh tanah (maks 2)
var _tersangkut := 0.0
var _jeda_susul := 0.0
var _jarak_sebelum := 0.0
var _zoom_dasar := Vector2.ZERO
var _kamera: Camera2D
var titik_jaga = null
# arahan adegan (mis. Bab 1 "melihat-lihat brankar kosong")
var _macet := 0.0
var _lompat_celah := 0.0                  # arah lompatan menyeberangi celah/jurang (0 = tidak sedang menyeberang)
var tujuan_paksa = null                   # float x dunia; selama tidak null Alya berjalan ke sana & tidak menyusul
var hadap_paksa := 0.0                    # -1 kiri, 1 kanan, 0 = otomatis (menghadap Aksa)
var gravitasi: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	add_to_group("alya")

func _kaki_pemain() -> Vector2:
	var shape := _pemain.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape and shape.shape is CapsuleShape2D:
		return shape.global_position + Vector2(0, (shape.shape as CapsuleShape2D).height / 2.0 * shape.global_scale.y)
	return _pemain.global_position

func _physics_process(delta: float) -> void:
	if _pemain == null or not is_instance_valid(_pemain):
		var scene := get_tree().current_scene
		_pemain = scene.find_child("Player", true, false) if scene else null
		if _pemain == null:
			return
		add_collision_exception_with(_pemain)
		_susul()
	_jeda_susul = maxf(_jeda_susul - delta, 0.0)
	if absf(_pemain.velocity.x) > 5.0:
		_arah_pemain = signf(_pemain.velocity.x)
	var kaki := _kaki_pemain()
	if titik_jaga != null:
		var pos_jaga: Vector2 = titik_jaga
		if global_position.distance_to(pos_jaga) > 320.0:
			global_position = pos_jaga
			velocity = Vector2.ZERO
		if is_on_floor():
			_lompat_ke = 0
		else:
			velocity.y += gravitasi * delta
		var selisih_jaga: float = pos_jaga.x - global_position.x
		var cepat_jaga: float = kecepatan_lari if absf(selisih_jaga) > 140.0 else kecepatan_jalan
		if absf(selisih_jaga) > 10.0 and not _bicara:
			velocity.x = move_toward(velocity.x, signf(selisih_jaga) * cepat_jaga, 900.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if not _bicara and is_on_wall() and absf(selisih_jaga) > 10.0 and is_on_floor():
			velocity.y = lompatan
			_lompat_ke = 1
		move_and_slide()
		_animasi()
		_atur_kamera(delta, global_position.distance_to(kaki))
		return
	# selalu di belakang Aksa; adegan yang mengarahkan Alya (tujuan_paksa) tetap menang
	var sisi := -_arah_pemain
	var target_x := kaki.x + sisi * jarak_ikut
	if tujuan_paksa != null:
		target_x = float(tujuan_paksa)
	var selisih := target_x - global_position.x
	var beda_tinggi := global_position.y - kaki.y      # > 0 : Aksa lebih tinggi
	var jarak := global_position.distance_to(kaki)

	# terlalu jauh (mis. setelah sinematik/pindah ruangan) -> menyusul
	if jarak > jarak_teleport and _jeda_susul <= 0.0 and tujuan_paksa == null:
		_susul()
		return

	if is_on_floor():
		_lompat_ke = 0
	else:
		velocity.y += gravitasi * delta

	# berjalan: zona diam 14 px supaya tidak bolak-balik
	var cepat := kecepatan_lari if absf(selisih) > 140.0 else kecepatan_jalan
	if absf(selisih) > 14.0 and not _bicara:
		velocity.x = move_toward(velocity.x, signf(selisih) * cepat, 900.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	# melompat: Aksa lebih tinggi & dekat, atau Alya terbentur dinding/anak tangga
	var perlu_naik := beda_tinggi > 40.0 and absf(kaki.x - global_position.x) < 150.0 and _pemain.is_on_floor()
	var terbentur := is_on_wall() and absf(selisih) > 14.0
	if not _bicara and (perlu_naik or terbentur):
		if is_on_floor():
			velocity.y = lompatan
			_lompat_ke = 1
		elif _lompat_ke == 1 and velocity.y > -60.0 and beda_tinggi > 0.0:
			velocity.y = lompatan * 0.9     # lompatan kedua di puncak
			_lompat_ke = 2
	# lompatan kedua juga dipakai di puncak lompatan pertama bila kaki Aksa masih
	# lebih tinggi dari kaki Alya (sebelumnya membandingkan pusat badan Alya, jadi gagal di dinding 3 tile)
	if not _bicara and not is_on_floor() and _lompat_ke == 1 and velocity.y > -60.0 and absf(selisih) > 14.0 \
			and kaki.y < global_position.y + _tinggi_kaki() - 8.0:
		velocity.y = lompatan * 0.9
		_lompat_ke = 2

	# celah/jurang di depan: lompati bila ada lantai di seberang, berhenti di tepi bila tidak ada
	if is_on_floor():
		_lompat_celah = 0.0
	if not _bicara and is_on_floor() and absf(selisih) > 14.0:
		var arah_x := signf(selisih)
		var kaki_a := global_position + Vector2(0, _tinggi_kaki())
		if not _ada_lantai(kaki_a.x + arah_x * 12.0, kaki_a.y, 170.0):     # tanpa lantai sampai 170 px di bawah = jurang (bukan anak tangga turun)
			var seberang := false
			for d in [48.0, 80.0, 112.0, 144.0, 176.0, 208.0]:
				if _ada_lantai(kaki_a.x + arah_x * d, kaki_a.y):
					# titik tujuan sendiri di atas jurang (Aksa berdiri di tepi) -> jangan melompat bolak-balik
					seberang = absf(selisih) >= d or _ada_lantai(target_x, kaki_a.y)
					break
			if seberang:
				velocity.y = lompatan
				velocity.x = arah_x * kecepatan_lari
				_lompat_ke = 1
				_lompat_celah = arah_x
			else:
				velocity.x = 0.0                 # tepi jurang tanpa seberang: tunggu di tepi
	elif _lompat_celah != 0.0 and not is_on_floor():
		velocity.x = _lompat_celah * kecepatan_lari
		# lompatan kedua di puncak bila di bawahnya masih jurang
		if _lompat_ke == 1 and velocity.y > -60.0 and not _ada_lantai(global_position.x, global_position.y + _tinggi_kaki() + 60.0):
			velocity.y = lompatan * 0.9
			_lompat_ke = 2

	var _x_lama := global_position.x
	move_and_slide()
	# macet melompat-lompat di depan dinding (x tidak maju) -> ikut dihitung tersangkut
	if absf(selisih) > 30.0 and absf(global_position.x - _x_lama) < 0.05 and absf(beda_tinggi) > 20.0 and _pemain.is_on_floor():
		_macet += delta
	else:
		_macet = maxf(_macet - delta * 0.5, 0.0)
	if _macet > 2.5 and _jeda_susul <= 0.0 and tujuan_paksa == null:
		_macet = 0.0
		_susul()
		return

	# tersangkut: jarak tidak berkurang sementara Aksa berbeda lantai -> menyusul
	var berbeda_lantai := absf(beda_tinggi) > 40.0
	if berbeda_lantai and jarak >= _jarak_sebelum - 0.5 and _pemain.is_on_floor():
		_tersangkut += delta
	else:
		_tersangkut = 0.0
	_jarak_sebelum = jarak
	if _tersangkut > batas_tersangkut and _jeda_susul <= 0.0 and tujuan_paksa == null:
		_susul()
		return
	_animasi()
	_atur_kamera(delta, jarak)

## Kamera rombongan: zoom out + geser ke tengah saat Alya terpisah, kembali normal saat dekat.
func _atur_kamera(delta: float, jarak: float) -> void:
	if not kamera_rombongan:
		return
	if _kamera == null or not is_instance_valid(_kamera):
		_kamera = _pemain.get_node_or_null("Camera2D") as Camera2D
		if _kamera == null:
			return
		_zoom_dasar = _kamera.zoom
	if not _kamera.is_current():
		return          # sinematik memakai kamera lain
	if _kamera.get_meta("kamera_adegan", false):
		return          # adegan sedang mengatur kamera pemain sendiri (mis. arena bos Bab 2)
	var dasar: Vector2 = _kamera.get_meta("zoom_dasar", _zoom_dasar)    # zoom area puzzle (bantu_adegan Bab 2)
	var faktor := 1.0
	var geser := Vector2.ZERO
	if titik_jaga == null and jarak < jarak_teleport and modulate.a > 0.9:
		var layar := get_viewport_rect().size / dasar           # luas dunia yang terlihat pada zoom dasar
		var kaki_aksa := _kaki_pemain()
		var kaki_alya := global_position + Vector2(0, _tinggi_kaki())
		var beda := (kaki_alya - kaki_aksa).abs()              # bandingkan kaki, bukan origin (origin Alya & Aksa beda tinggi)
		var perlu := Vector2(beda.x + 200.0, beda.y + 150.0)
		faktor = clampf(minf(layar.x / perlu.x, layar.y / perlu.y), zoom_terjauh, 1.0)
		if faktor < 0.999:
			var k := clampf((1.0 - faktor) / 0.08, 0.0, 1.0)
			geser = (kaki_alya - kaki_aksa) * 0.5 * k
	var t := clampf(delta * 2.2, 0.0, 1.0)
	_kamera.zoom = _kamera.zoom.lerp(dasar * faktor, t)
	_kamera.offset = _kamera.offset.lerp(geser, t)

func _animasi() -> void:
	if not is_on_floor():
		if sprite.sprite_frames.has_animation("lompat"):
			if sprite.animation != "lompat":
				sprite.play("lompat")
		else:
			sprite.stop()
			sprite.frame = mini(1, sprite.sprite_frames.get_frame_count(sprite.animation) - 1)
		if absf(velocity.x) > 8.0:
			sprite.flip_h = velocity.x < 0.0
		return
	if absf(velocity.x) > 8.0:
		sprite.flip_h = velocity.x < 0.0
		sprite.speed_scale = 1.6 if absf(velocity.x) > kecepatan_jalan + 10.0 else 1.0
		if sprite.animation != "jalan" or not sprite.is_playing():
			sprite.play("jalan")
		# sprite satu pose: langkah ditandai ayunan naik-turun kecil
		if sprite.sprite_frames.get_frame_count("jalan") <= 1:
			sprite.position.y = -absf(sin(Time.get_ticks_msec() / 1000.0 * 10.0 * sprite.speed_scale)) * 2.0
	else:
		sprite.position.y = 0.0
		sprite.flip_h = (_pemain.global_position.x < global_position.x) if _pemain else sprite.flip_h
		if hadap_paksa != 0.0:
			sprite.flip_h = hadap_paksa < 0.0
		sprite.speed_scale = 1.0
		if sprite.sprite_frames.has_animation("diam"):
			if sprite.animation != "diam" or not sprite.is_playing():
				sprite.play("diam")          # Alya final: napas diam 4 frame
		else:
			sprite.stop()
			sprite.frame = 0

## Menyusul Aksa: muncul tepat di belakangnya di lantai yang sama (memudar masuk), dengan jeda supaya tidak berulang.
func _susul() -> void:
	var kaki := _kaki_pemain()
	var x := kaki.x - jarak_ikut * _arah_pemain
	# kalau tempat di belakang Aksa bukan lantai (tepi platform sempit), muncul di posisi Aksa
	var ruang := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, kaki.y - 20.0), Vector2(x, kaki.y + 24.0))
	q.exclude = [get_rid(), _pemain.get_rid()]
	if ruang.intersect_ray(q).is_empty():
		x = kaki.x
	global_position = Vector2(x, kaki.y - 22.0)
	velocity = Vector2.ZERO
	_tersangkut = 0.0
	_jeda_susul = 1.0
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)

## Alya berbicara. Bisa di-await: `await alya.bicara("...")`
func bicara(teks: String, durasi := 2.8) -> void:
	_bicara = true
	var g = Gelembung.tampil(get_parent(), global_position + Vector2(0, -34), "ALYA", teks, durasi, Color(0.98, 0.62, 0.55), "bubble")
	while is_instance_valid(g):
		g.titik = global_position + Vector2(0, -34)
		await (Engine.get_main_loop() as SceneTree).process_frame
	_bicara = false

func sedang_bicara() -> bool:
	return _bicara

## Arahkan Alya berjaga di titik tertentu (mis. menjaga panel), null = kembali mengikuti Aksa.
func jaga_di(titik) -> void:
	titik_jaga = titik

# berjalan ke titik x (arahan adegan). Bisa di-await; lepas dengan lepas_arahan().
func pergi_ke(x: float, batas_waktu := 4.0) -> void:
	tujuan_paksa = x
	var t := 0.0
	while absf(global_position.x - x) > 16.0 and t < batas_waktu:
		await (Engine.get_main_loop() as SceneTree).physics_frame
		t += get_physics_process_delta_time()

func lepas_arahan() -> void:
	tujuan_paksa = null
	hadap_paksa = 0.0

# jarak pusat badan ke kaki (dari bentuk tabrakan)
## Ada lantai di sekitar titik kaki (x, y)? (dari 10 px di atas sampai `dalam` px di bawah)
func _ada_lantai(x: float, y: float, dalam := 48.0) -> bool:
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, y - 10.0), Vector2(x, y + dalam), collision_mask)
	q.exclude = [get_rid()]
	if is_instance_valid(_pemain):
		q.exclude.append(_pemain.get_rid())
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()

func _tinggi_kaki() -> float:
	var s := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if s and s.shape is CapsuleShape2D:
		return s.position.y + (s.shape as CapsuleShape2D).height / 2.0
	return 27.0
