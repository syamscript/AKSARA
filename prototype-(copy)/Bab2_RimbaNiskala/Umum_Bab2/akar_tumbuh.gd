# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Akar yang TUMBUH, MUNDUR, atau BERGERAK (Bab 2 Rimba Niskala: "jalur berubah", tangga akar, lintasan, jembatan).
#   tumbuh (0..1)      : bagian akar yang terlihat, dihitung dari PANGKAL (titik pertama tiap Line2D).
#   await tumbuh_ke(v, lama)
#   bergerak = true    : memanjang-memendek terus di antara batas_gerak.x..y (lintasan yang belum stabil).
# Anak opsional "Pijakan" (StaticBody2D) + "Pijakan/Bentuk" (CollisionShape2D, RectangleShape2D):
#   pijakan_penuh = true  -> bisa dipijak hanya setelah akar tumbuh penuh (tangga, jembatan)
#   pijakan_penuh = false -> panjang pijakan mengikuti panjang akar (lintasan yang bergerak)
# Line2D boleh bersarang (Kulit, Pendar); semuanya dipotong bersama.
extends Node2D

signal selesai_tumbuh

@export_range(0.0, 1.0) var tumbuh_awal := 1.0
@export var panjang := 100.0                 # panjang pijakan penuh (px), dari pangkal ke arah `arah`
@export var arah := 1.0                      # 1 = tumbuh ke kanan, -1 = ke kiri
@export var pijakan_penuh := true
@export var geliat := 2.5                    # goyangan saat tumbuh/bergerak (px)
@export var batas_gerak := Vector2(0.3, 0.6)
@export var laju_gerak := 0.9                # putaran per detik saat bergerak

var tumbuh := 1.0
var bergerak := false
var _asli := {}                              # Line2D -> PackedVector2Array
var _t := 0.0
var _goyang := 0.0
var _bentuk: CollisionShape2D

func _ready() -> void:
	_kumpulkan(self)
	_bentuk = get_node_or_null("Pijakan/Bentuk") as CollisionShape2D
	if _bentuk and _bentuk.shape:
		_bentuk.shape = _bentuk.shape.duplicate()     # bentuk unik per akar (ukurannya diubah script)
	atur_tumbuh(tumbuh_awal)

func _kumpulkan(n: Node) -> void:
	for c in n.get_children():
		if c is Line2D:
			_asli[c] = (c as Line2D).points
		if not (c is StaticBody2D):
			_kumpulkan(c)

func _process(delta: float) -> void:
	_t += delta
	if bergerak:
		var k := 0.5 + 0.5 * sin(_t * TAU * laju_gerak * 0.5)
		_goyang = 1.0
		atur_tumbuh(lerpf(batas_gerak.x, batas_gerak.y, k))
	elif _goyang > 0.0:
		_goyang = maxf(_goyang - delta * 1.5, 0.0)
		atur_tumbuh(tumbuh)

## Atur panjang akar langsung (0..1).
func atur_tumbuh(v: float) -> void:
	tumbuh = clampf(v, 0.0, 1.0)
	for l in _asli:
		if is_instance_valid(l):
			(l as Line2D).points = _potong(_asli[l], tumbuh)
			(l as Line2D).visible = tumbuh > 0.01
	_atur_pijakan()

## Tumbuh/mundur halus ke nilai v. Bisa di-await.
func tumbuh_ke(v: float, lama := 1.5) -> void:
	bergerak = false
	_goyang = 1.0
	var tw := create_tween()
	tw.tween_method(atur_tumbuh, tumbuh, clampf(v, 0.0, 1.0), lama).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_goyang = 0.6
	selesai_tumbuh.emit()

func _atur_pijakan() -> void:
	if _bentuk == null:
		return
	var r := _bentuk.shape as RectangleShape2D
	if r == null:
		return
	var k := 1.0 if pijakan_penuh else tumbuh
	r.size.x = maxf(panjang * k, 2.0)
	_bentuk.position = Vector2(arah * panjang * k / 2.0, 0.0)
	var mati := (tumbuh < 0.97) if pijakan_penuh else (tumbuh < 0.05)
	_bentuk.set_deferred("disabled", mati)

func _potong(titik: PackedVector2Array, sisa: float) -> PackedVector2Array:
	if titik.size() < 2:
		return titik
	var total := 0.0
	for i in range(1, titik.size()):
		total += titik[i].distance_to(titik[i - 1])
	var batas := maxf(total * sisa, 0.5)
	var jalan := 0.0
	var hasil := PackedVector2Array([titik[0]])
	var amp := geliat * _goyang
	for i in range(1, titik.size()):
		var a := titik[i - 1]
		var b := titik[i]
		var seg := a.distance_to(b)
		var p := b
		var habis := false
		if jalan + seg >= batas:
			p = a.lerp(b, (batas - jalan) / maxf(seg, 0.001))
			habis = true
		if amp > 0.01:
			var normal := (b - a).normalized().orthogonal()
			p += normal * amp * sin(_t * 9.0 + i * 0.8) * (float(i) / titik.size())
		hasil.append(p)
		jalan += seg
		if habis:
			break
	return hasil
