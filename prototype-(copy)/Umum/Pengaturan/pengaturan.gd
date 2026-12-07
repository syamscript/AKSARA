# PENGATURAN (autoload "Pengaturan"): volume utama/musik/efek, kecerahan, layar penuh, getaran layar, kecepatan teks.
# Disimpan di user://pengaturan.cfg. Keputusan tim 7 Des 2026 (preview gaya menu utama).
# - Musik & efek: bus audio "Musik" dan "Efek" dibuat saat game mulai. Setiap AudioStreamPlayer yang masuk ke pohon scene
#   diarahkan otomatis: lagu dari folder AKSARA_Musik -> "Musik", selain itu -> "Efek". Script lain tidak perlu diubah.
# - Kecerahan: lapisan paling atas (layer 127) mengangkat/menurunkan warna layar (50%-150%) dengan kurva gamma,
#   jadi putih tetap putih dan sprite terang tidak menjadi putih polos saat kecerahan maksimal.
# - Getaran layar & kecepatan teks dibaca script lain lewat Engine meta "getaran" (0/1) dan "kecepatan_teks" (faktor),
#   supaya script tetap jalan walau autoload tidak ada (mis. uji otomatis).
extends Node

const BERKAS := "user://pengaturan.cfg"
const KECEPATAN_TEKS := {"LAMBAT": 0.6, "NORMAL": 1.0, "CEPAT": 1.8}
const URUTAN_TEKS := ["LAMBAT", "NORMAL", "CEPAT"]

var vol_utama := 0.8
var vol_musik := 0.8
var vol_efek := 0.9
var kecerahan := 1.0          # 0.5 .. 1.5
var layar_penuh := false
var getaran := true
var teks := "NORMAL"

var _lapis_terang: CanvasLayer
var _rect_terang: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pastikan_bus("Musik")
	_pastikan_bus("Efek")
	_bangun_kecerahan()
	muat()
	terapkan()
	get_tree().node_added.connect(_node_masuk)

# ------------------------------------------------------------------ simpan / muat
func muat() -> void:
	var c := ConfigFile.new()
	if c.load(BERKAS) != OK:
		return
	vol_utama = float(c.get_value("audio", "utama", vol_utama))
	vol_musik = float(c.get_value("audio", "musik", vol_musik))
	vol_efek = float(c.get_value("audio", "efek", vol_efek))
	kecerahan = float(c.get_value("layar", "kecerahan", kecerahan))
	layar_penuh = bool(c.get_value("layar", "penuh", layar_penuh))
	getaran = bool(c.get_value("layar", "getaran", getaran))
	teks = str(c.get_value("permainan", "teks", teks))
	if not KECEPATAN_TEKS.has(teks):
		teks = "NORMAL"

func simpan() -> void:
	var c := ConfigFile.new()
	c.set_value("audio", "utama", vol_utama)
	c.set_value("audio", "musik", vol_musik)
	c.set_value("audio", "efek", vol_efek)
	c.set_value("layar", "kecerahan", kecerahan)
	c.set_value("layar", "penuh", layar_penuh)
	c.set_value("layar", "getaran", getaran)
	c.set_value("permainan", "teks", teks)
	c.save(BERKAS)

func setel_ulang() -> void:
	vol_utama = 0.8
	vol_musik = 0.8
	vol_efek = 0.9
	kecerahan = 1.0
	layar_penuh = false
	getaran = true
	teks = "NORMAL"
	terapkan()

# ------------------------------------------------------------------ terapkan
func terapkan() -> void:
	_atur_volume("Master", vol_utama)
	_atur_volume("Musik", vol_musik)
	_atur_volume("Efek", vol_efek)
	_rect_terang.visible = absf(kecerahan - 1.0) > 0.01
	(_rect_terang.material as ShaderMaterial).set_shader_parameter("terang", kecerahan)
	var mode := DisplayServer.window_get_mode()
	var penuh_sekarang := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if layar_penuh != penuh_sekarang and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if layar_penuh else DisplayServer.WINDOW_MODE_WINDOWED)
	Engine.set_meta("getaran", 1.0 if getaran else 0.0)
	Engine.set_meta("kecepatan_teks", KECEPATAN_TEKS[teks])

func _atur_volume(bus: String, nilai: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, nilai <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(nilai, 0.001)))

func _pastikan_bus(nama: String) -> void:
	if AudioServer.get_bus_index(nama) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, nama)
	AudioServer.set_bus_send(i, "Master")

## Pemutar suara baru: lagu (AKSARA_Musik) -> bus Musik, lainnya -> bus Efek. Ditunda satu langkah supaya `stream` sudah diisi.
func _node_masuk(n: Node) -> void:
	if n is AudioStreamPlayer or n is AudioStreamPlayer2D or n is AudioStreamPlayer3D:
		_atur_bus.call_deferred(n)

func _atur_bus(n: Node) -> void:
	if not is_instance_valid(n):
		return
	var s: AudioStream = n.get("stream")
	var bus := "Efek"
	if s and s.resource_path.contains("AKSARA_Musik"):
		bus = "Musik"
	if n.get("bus") == "Master":
		n.set("bus", bus)

# ------------------------------------------------------------------ kecerahan
func _bangun_kecerahan() -> void:
	_lapis_terang = CanvasLayer.new()
	_lapis_terang.layer = 127
	add_child(_lapis_terang)
	_rect_terang = ColorRect.new()
	_rect_terang.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect_terang.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D layar : hint_screen_texture, filter_nearest;
uniform float terang = 1.0;
void fragment() {
	vec3 w = textureLod(layar, SCREEN_UV, 0.0).rgb;
	// gamma: terang > 1 mengangkat warna gelap & tengah, putih tetap putih -> sprite terang tidak menjadi putih polos.
	w = pow(w, vec3(1.0 / terang));
	COLOR = vec4(w, 1.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	_rect_terang.material = m
	_lapis_terang.add_child(_rect_terang)
	_rect_terang.visible = false
