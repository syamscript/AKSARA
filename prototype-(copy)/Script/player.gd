extends CharacterBody2D


const SPEED = 120.0
const RUN_SPEED = 200.0
const DOUBLE_TAP_TIME = 0.3
const JUMP_VELOCITY = -550.0
const MAX_JUMPS = 2

# Suara gerakan
const SFX_DIR := "res://SFX/Player/"
const WALK_STEP_INTERVAL := 0.38
const RUN_STEP_INTERVAL := 0.27
const FIRST_STEP_DELAY := 0.1
const LAND_MIN_SPEED := 150.0
const LAND_HEAVY_SPEED := 800.0

@onready var player_ui: AnimatedSprite2D = $Aksa

var jump_count := 0
var facing := "kanan"
var is_running := false
var last_tap_time := 0.0
var last_tap_direction := 0.0
var step_timer := FIRST_STEP_DELAY
# --- kunci gerak saat percakapan + pose lompat ---
var terkunci := false          # true = input gerak/lompat diabaikan (dipakai Umum/Dialog/percakapan.gd)
var mode_fight := false        # true selama Fight Mode: pose diam memakai animasi "fight", bukan "idle"
var _skala_sprite := Vector2.ONE
var _posisi_ui := Vector2.ZERO
# --- aksi visual tempur ketik (block/punch/kick) ---
var _aksi_sisa := 0.0
var _x_terakhir := 0.0         # x frame sebelumnya: mendeteksi Aksa digeser skrip (jalan sinematik)
var _diam_t := 1.0             # lama (detik) tanpa pergeseran; dulu idle langsung menimpa walk di fps rendah
# --- Shift ketuk = menghindar, tahan = lari (naskah Bab 1: [Shift] menghindar) ---
# Proyek TANPA pertarungan: menghindar hanya gerak cepat singkat; tidak ada HP. Rintangan memanggil dorong_mundur().
signal menghindar_dimulai
const BATAS_KETUK := 0.18        # Shift dilepas sebelum ini = ketukan -> menghindar
const LAJU_HINDAR := 360.0
const LAMA_HINDAR := 0.22
const JEDA_HINDAR := 0.45
var menghindar := false          # true selama gerak menghindar (dipakai rintangan/mutan untuk "lolos")
var boleh_menghindar := true     # level bisa mematikan menghindar (mis. sinematik)
var _shift_t := -1.0
var _hindar_sisa := 0.0
var _hindar_jeda := 0.0
var _hindar_arah := 1.0
var _dorong_sisa := 0.0
var sfx_hindar: AudioStreamPlayer

var sfx_step: AudioStreamPlayer
var sfx_jump: AudioStreamPlayer
var sfx_double_jump: AudioStreamPlayer
var sfx_land: AudioStreamPlayer
var sfx_land_heavy: AudioStreamPlayer

func _ready() -> void:
	add_to_group("player")
	_x_terakhir = global_position.x
	_skala_sprite = player_ui.scale
	_posisi_ui = player_ui.position
	sfx_step = _make_sfx(["footstep_concrete_01", "footstep_concrete_02", "footstep_concrete_03", "footstep_concrete_04", "footstep_concrete_05"], -10.0)
	sfx_jump = _make_sfx(["jump_01", "jump_02"], -10.0)
	sfx_double_jump = _make_sfx(["double_jump"], -10.0)
	sfx_land = _make_sfx(["land_01", "land_02", "land_03"], -8.0)
	sfx_land_heavy = _make_sfx(["land_heavy_01", "land_heavy_02"], -6.0)
	sfx_hindar = _make_sfx(["dash_01", "dash_02"], -9.0)

# Buat pemutar suara; kalau lebih dari satu file, dipilih acak tiap diputar.
func _make_sfx(names: Array, volume_db: float) -> AudioStreamPlayer:
	var randomizer := AudioStreamRandomizer.new()
	for sound_name in names:
		randomizer.add_stream(-1, load(SFX_DIR + sound_name + ".wav"))
	var audio := AudioStreamPlayer.new()
	audio.stream = randomizer
	audio.volume_db = volume_db
	add_child(audio)
	return audio

func _physics_process(delta: float) -> void:
	# Kalau skrip/sinematik menggeser Aksa tanpa input, animasi "walk" tetap tampil (dulu langsung ditimpa "idle").
	# Tween hanya menggeser posisi sekali per frame render, jadi di bawah 60 fps ada tick fisika tanpa geser;
	# beri jeda supaya animasi walk tidak berkedip idle-walk tiap tick.
	var geser := global_position.x - _x_terakhir
	_x_terakhir = global_position.x
	if absf(geser) > 0.05:
		_diam_t = 0.0
	else:
		_diam_t += delta

	_aksi_sisa = maxf(_aksi_sisa - delta, 0.0)

	# Reset jumlah lompatan saat menyentuh lantai.
	if is_on_floor():
		jump_count = 0
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		#player_ui.animation = "jump"

	# Handle jump (termasuk double jump).
	if not terkunci and Input.is_action_just_pressed("lompat") and jump_count < MAX_JUMPS:
		velocity.y = JUMP_VELOCITY
		if jump_count == 0:
			sfx_jump.play()
		else:
			sfx_double_jump.play()
			_efek_lompat_ganda()
		jump_count += 1

	# menghindar / terdorong mengambil alih gerak horizontal sesaat
	if _proses_hindar_dorong(delta):
		return

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := 0.0 if terkunci else Input.get_axis("kiri", "kanan")
	
	# Handle double tap untuk lari.
	if Input.is_action_just_pressed("kiri") or Input.is_action_just_pressed("kanan"):
		var current_time := Time.get_ticks_msec() / 500.0

		is_running = direction == last_tap_direction and current_time - last_tap_time <= DOUBLE_TAP_TIME
		last_tap_time = current_time
		last_tap_direction = direction
		
	if direction == 0:
		is_running = false
	
	# Shift baru dihitung "lari" setelah ditahan melewati batas ketuk,
	# supaya ketukan singkat (menghindar) tidak sempat membuat Aksa berlari.
	# Di controller, RT langsung dianggap lari (dash ada di tombol B).
	var shift_running := Input.is_action_pressed("lari") and direction != 0 and (_pakai_controller() or _shift_t >= BATAS_KETUK)
	
	var current_speed := RUN_SPEED if is_running or shift_running else SPEED
	
	if direction < 0:
		facing = "kiri"
		player_ui.flip_h = true
		if is_running or shift_running:
			player_ui.play("lari")
		else:
			player_ui.play("walk")
			player_ui.speed_scale = 1.0
		velocity.x = direction * current_speed   # juga saat lari (dulu hanya saat jalan: lari kanan lalu belok kiri jadi diam/terus ke kanan)
	elif direction > 0:
		facing = "kanan"
		player_ui.flip_h = false
		if is_running or shift_running:
			player_ui.play("lari")
		else:
			player_ui.play("walk")
		player_ui.speed_scale = 1.0
		velocity.x = direction * current_speed
	else:
		# Selama aksi tempur berjalan, jangan timpa animasinya.
		if _aksi_sisa <= 0.0:
			if absf(geser) > 0.05:          # digerakkan skrip/sinematik: tetap animasi jalan
				facing = "kanan" if geser > 0.0 else "kiri"
				player_ui.flip_h = geser < 0.0
				player_ui.play("walk")
			elif _diam_t >= 0.15:           # benar-benar berhenti (bukan sekadar tick tanpa geser)
				player_ui.flip_h = facing == "kiri"
				player_ui.play("fight" if mode_fight else "idle")
			player_ui.speed_scale = 1.0
		velocity.x = move_toward(velocity.x, 0, SPEED)

	_pose_udara()

	var was_on_floor := is_on_floor()
	var fall_speed := velocity.y

	move_and_slide()

	# Suara mendarat: baru menyentuh lantai setelah jatuh cukup cepat.
	if not was_on_floor and is_on_floor() and fall_speed > LAND_MIN_SPEED:
		if fall_speed > LAND_HEAVY_SPEED:
			sfx_land_heavy.play()
		else:
			sfx_land.play()

	# Suara langkah: hanya saat di lantai dan benar-benar bergerak.
	if is_on_floor() and direction != 0 and absf(get_real_velocity().x) > 10.0:
		step_timer -= delta
		if step_timer <= 0.0:
			sfx_step.play()
			step_timer = RUN_STEP_INTERVAL if is_running or shift_running else WALK_STEP_INTERVAL
	else:
		step_timer = FIRST_STEP_DELAY


## Pose di udara (lompat/jatuh), juga saat melompat dari diam.
## Kalau tim menambah animasi "jump_R"/"jump_L" di sprite Aksa, animasi itu yang dipakai.
## Selama belum ada, dipakai satu frame langkah (kaki terbuka) yang ditahan.
## Pose di udara (lompat/jatuh), juga saat melompat dari diam.
## Memakai animasi "lompat"; arah kiri dibalik dengan flip_h.
func _pose_udara() -> void:
	if is_on_floor():
		return
	player_ui.flip_h = facing == "kiri"
	if player_ui.animation != "lompat":
		player_ui.play("lompat")
	player_ui.speed_scale = 1.0

## Lompat ganda: sprite sedikit memipih lalu kembali (penanda visual).
func _efek_lompat_ganda() -> void:
	player_ui.scale = Vector2(_skala_sprite.x * 1.15, _skala_sprite.y * 0.85)
	var tw := create_tween()
	tw.tween_property(player_ui, "scale", _skala_sprite, 0.18).set_trans(Tween.TRANS_BACK)

# --- aksi visual tempur ketik ---
## Mainkan aksi tempur (block/punch/kick). Bila tim sudah membuat animasi dengan
## nama itu, animasi tersebut dipakai; kalau belum, frame placeholder dipakai.
func mainkan_aksi(nama: String, lama := 0.3, maju := true) -> void:
	_aksi_sisa = lama
	player_ui.flip_h = facing == "kiri"
	if player_ui.sprite_frames.has_animation(nama):
		player_ui.play(nama)
		player_ui.speed_scale = 1.0
		return

		
	if player_ui.sprite_frames.has_animation(nama):
		player_ui.play(nama)
		player_ui.speed_scale = 1.0
		return
	if maju:                      # serangan: tahan frame langkah + maju sedikit
		player_ui.play("walk")
		player_ui.pause()
		player_ui.frame = 2
		var arah := 1.0 if facing == "kanan" else -1.0
		var tw := create_tween()
		tw.tween_property(player_ui, "position:x", _posisi_ui.x + 12.0 * arah, 0.08)
		tw.tween_property(player_ui, "position:x", _posisi_ui.x, 0.16)
	else:                         # bertahan: idle + kilau biru
		player_ui.play("idle")
		player_ui.speed_scale = 1.0
		var tw := create_tween()
		tw.tween_property(player_ui, "modulate", Color(0.7, 0.95, 1.7, 1.0), 0.08)
		tw.tween_property(player_ui, "modulate", Color.WHITE, lama)

## Kedip merah + getar kamera singkat saat terkena serangan.
func kedip_merah(lama := 0.35) -> void:
	var tw := create_tween()
	tw.tween_property(player_ui, "modulate", Color(1.9, 0.45, 0.5, 1.0), 0.06)
	tw.tween_property(player_ui, "modulate", Color.WHITE, lama)
	var kam := get_node_or_null("Camera2D") as Camera2D
	if kam:
		var ktw := kam.create_tween()
		ktw.tween_property(kam, "offset", Vector2(4, -2), 0.04)
		ktw.tween_property(kam, "offset", Vector2(-4, 2), 0.04)
		ktw.tween_property(kam, "offset", Vector2(2, 1), 0.04)
		ktw.tween_property(kam, "offset", Vector2.ZERO, 0.06)

## Kalah: jatuh miring + meredup. Bangkit() memulihkan pose saat Retry Fight.
func tumbang() -> void:
	_aksi_sisa = 0.0
	var arah := 1.0 if facing == "kanan" else -1.0
	var tw := create_tween()
	tw.tween_property(player_ui, "rotation", -1.25 * arah, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# Ditunda supaya tidak ditimpa tween kedip_merah dari pukulan terakhir.
	tw.parallel().tween_property(player_ui, "modulate", Color(0.55, 0.45, 0.5, 1.0), 0.3).set_delay(0.35)

func bangkit() -> void:
	player_ui.rotation = 0.0
	player_ui.modulate = Color.WHITE
	_shift_t = -1.0
	_hindar_sisa = 0.0
	_hindar_jeda = 0.0
	_dorong_sisa = 0.0
	menghindar = false
	is_running = false
	last_tap_time = 0.0
	last_tap_direction = 0.0
	velocity = Vector2.ZERO
	player_ui.play("fight" if mode_fight else "idle")

# --- menghindar & terdorong (tanpa HP) ---

## True bila mode aktif adalah controller (dipakai untuk membedakan dash B vs ketukan Shift).
func _pakai_controller() -> bool:
	var pengaturan := get_node_or_null("/root/PengaturanInput")
	return pengaturan != null and pengaturan.apakah_controller()

## Mengurus Shift (ketuk/tahan), gerak menghindar, dan dorongan rintangan.
## Mengembalikan true bila frame ini sudah ditangani (gerak normal dilewati).
func _proses_hindar_dorong(delta: float) -> bool:
	_hindar_jeda = maxf(_hindar_jeda - delta, 0.0)
	# Dash khusus controller (tombol B). Keyboard tetap memakai ketukan Shift.
	if Input.is_action_just_pressed("dash") and not terkunci:
		mulai_menghindar()
	if Input.is_action_just_pressed("lari"):
		_shift_t = 0.0
	elif Input.is_action_pressed("lari") and _shift_t < 0.0:
		_shift_t = 0.0
	elif Input.is_action_pressed("lari") and _shift_t >= 0.0:
		_shift_t += delta
	if Input.is_action_just_released("lari"):
		# Di mode controller, RT = lari saja; dash hanya lewat B.
		if not _pakai_controller() and _shift_t >= 0.0 and _shift_t < BATAS_KETUK and not terkunci:
			mulai_menghindar()
		_shift_t = -1.0
	if _dorong_sisa > 0.0:
		_dorong_sisa -= delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		move_and_slide()
		return true
	if _hindar_sisa > 0.0:
		_hindar_sisa -= delta
		velocity.x = _hindar_arah * LAJU_HINDAR
		if is_on_floor():
			velocity.y = 0.0
		move_and_slide()
		if _hindar_sisa <= 0.0:
			menghindar = false
			player_ui.modulate.a = 1.0
		return true
	return false

## Gerak menghindar singkat ke arah hadap (atau arah tombol yang sedang ditekan).
func mulai_menghindar() -> void:
	if not boleh_menghindar or _hindar_jeda > 0.0 or _dorong_sisa > 0.0:
		return
	var arah := Input.get_axis("kiri", "kanan")
	_hindar_arah = signf(arah) if arah != 0.0 else (-1.0 if facing == "kiri" else 1.0)
	_hindar_sisa = LAMA_HINDAR
	_hindar_jeda = LAMA_HINDAR + JEDA_HINDAR
	menghindar = true
	sfx_hindar.play()
	player_ui.modulate.a = 0.55
	menghindar_dimulai.emit()

## Didorong mundur oleh rintangan (kabel memercik, terjangan mutan). Tidak ada HP yang berkurang.
func dorong_mundur(dari_x: float, kuat := 260.0) -> void:
	var arah := signf(global_position.x - dari_x)
	if arah == 0.0:
		arah = -1.0
	velocity = Vector2(arah * kuat, -220.0)
	_dorong_sisa = 0.35
	_hindar_sisa = 0.0
	menghindar = false
	player_ui.modulate = Color(1.6, 1.6, 1.8, 1.0)
	var tw := create_tween()
	tw.tween_property(player_ui, "modulate", Color.WHITE, 0.4)
