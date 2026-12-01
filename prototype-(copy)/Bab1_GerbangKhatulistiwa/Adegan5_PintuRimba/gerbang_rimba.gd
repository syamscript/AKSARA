# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Gerbang Rimba (Bab 1 Adegan 5): bingkai berlumut dililit akar bercahaya hijau.
#   buka(): akar melonggar & bergerak mundur "seolah memiliki nyawa" (Line2D memendek sambil menggeliat),
#           bingkai menyala, dua daun gerbang bergeser masuk ke tiang, penghalang dimatikan. Bisa di-await.
# Akar: setiap Line2D di anak "Akar" (beserta Line2D anaknya: Kulit, Pendar). Titik PERTAMA tiap akar = pangkal
# (tertanam di dinding/lantai), titik TERAKHIR = ujung yang melilit pintu; akar mundur dari ujung ke pangkal.
extends Node2D

signal terbuka

@export var lama_akar := 3.2
@export var lama_buka := 2.4
@export var geser_daun := 72.0

var sudah_terbuka := false
var _terbuka_selesai := false
var _t := 0.0
var _asli := {}           # Line2D -> PackedVector2Array
var _pendar: Array[Line2D] = []

@onready var akar: Node2D = $Akar
@onready var bingkai_nyala: CanvasItem = $BingkaiNyala
@onready var daun_kiri: Node2D = $DaunKiri
@onready var daun_kanan: Node2D = $DaunKanan
@onready var cahaya: PointLight2D = $Cahaya

func _ready() -> void:
	for l in akar.get_children():
		if l is Line2D:
			_simpan(l)
	bingkai_nyala.modulate.a = 0.0

func _simpan(l: Line2D) -> void:
	_asli[l] = l.points
	if l.name == "Pendar":
		_pendar.append(l)
	for c in l.get_children():
		if c is Line2D:
			_simpan(c)

func _process(delta: float) -> void:
	_t += delta
	if sudah_terbuka:
		return
	# akar bercahaya hijau berdenyut pelan
	for i in _pendar.size():
		_pendar[i].modulate.a = 0.55 + 0.25 * sin(_t * 1.6 + i * 1.3)
	cahaya.energy = 0.45 + 0.12 * sin(_t * 1.6)

func buka() -> void:
	if sudah_terbuka:
		return
	sudah_terbuka = true
	# 1. akar menggeliat lalu mundur
	var t := 0.0
	while t < lama_akar:
		var dt := get_process_delta_time()
		t += dt
		var k := clampf(t / lama_akar, 0.0, 1.0)
		var sisa := 1.0 - ease(k, 2.2)
		var geliat := 4.0 * sin(k * PI)
		for l in _asli:
			if is_instance_valid(l):
				l.points = _potong(_asli[l], sisa, geliat, k)
		for p in _pendar:
			p.modulate.a = 0.9 * sisa
		await (Engine.get_main_loop() as SceneTree).process_frame
	akar.visible = false
	# 2. bingkai menyala, daun bergeser masuk ke tiang
	var tw := create_tween().set_parallel()
	tw.tween_property(bingkai_nyala, "modulate:a", 1.0, 0.8)
	tw.tween_property(cahaya, "energy", 1.1, 0.8)
	tw.tween_property(daun_kiri, "position:x", daun_kiri.position.x - geser_daun, lama_buka).set_delay(0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(daun_kanan, "position:x", daun_kanan.position.x + geser_daun, lama_buka).set_delay(0.4).set_trans(Tween.TRANS_SINE)
	var bentuk := get_node_or_null("Penghalang/Bentuk") as CollisionShape2D
	if bentuk:
		bentuk.set_deferred("disabled", true)
	await tw.finished
	_terbuka_selesai = true
	terbuka.emit()

## Keadaan akhir tanpa animasi (dipakai saat adegan dilewati / alat uji).
func langsung_terbuka() -> void:
	if not sudah_terbuka:
		sudah_terbuka = true
		daun_kiri.position.x -= geser_daun
		daun_kanan.position.x += geser_daun
	akar.visible = false
	bingkai_nyala.modulate.a = 1.0
	var bentuk := get_node_or_null("Penghalang/Bentuk") as CollisionShape2D
	if bentuk:
		bentuk.set_deferred("disabled", true)

## Ambil bagian awal akar sepanjang `sisa` (0..1) dari panjang total, lalu goyangkan tegak lurus arah akar.
func _potong(titik: PackedVector2Array, sisa: float, geliat: float, k: float) -> PackedVector2Array:
	var hasil := PackedVector2Array()
	if titik.size() < 2:
		return titik
	var total := 0.0
	for i in range(1, titik.size()):
		total += titik[i].distance_to(titik[i - 1])
	var batas := maxf(total * sisa, 0.5)
	var jalan := 0.0
	hasil.append(titik[0])
	for i in range(1, titik.size()):
		var a := titik[i - 1]
		var b := titik[i]
		var seg := a.distance_to(b)
		var p := b
		var habis := false
		if jalan + seg >= batas:
			p = a.lerp(b, (batas - jalan) / maxf(seg, 0.001))
			habis = true
		var normal := (b - a).normalized().orthogonal()
		var u := float(i) / titik.size()
		hasil.append(p + normal * geliat * u * sin(k * 18.0 + i * 0.9))
		jalan += seg
		if habis:
			break
	if hasil.size() < 2:
		hasil.append(titik[0])
	return hasil
