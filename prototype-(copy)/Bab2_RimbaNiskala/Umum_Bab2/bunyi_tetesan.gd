# Dibuat dengan bantuan AI (Claude) untuk AKSARA - silakan direvisi tim.
# Bunyi tetesan air (Bab 2: "gema tetesan air"). Tidak ada rekaman tetesan di SFX proyek, jadi bunyi ini
# DIBUAT SCRIPT: gelombang sinus pendek yang nadanya naik lalu meluruh (bukan rekaman, bukan AI). Slot SFX tim.
#   var s: AudioStreamWAV = BunyiTetesan.buat()
extends RefCounted

const LAJU := 22050

static func buat(lama := 0.22, f_awal := 900.0, f_akhir := 2300.0) -> AudioStreamWAV:
	var n := int(LAJU * lama)
	var data := PackedByteArray()
	data.resize(n * 2)
	var fase := 0.0
	for i in n:
		var t := float(i) / LAJU
		var k := t / lama
		var f := lerpf(f_awal, f_akhir, 1.0 - pow(1.0 - minf(k * 3.0, 1.0), 2.0))
		fase += TAU * f / LAJU
		var amp := exp(-k * 7.0) * minf(t * 900.0, 1.0)
		var v := int(clampf(sin(fase) * amp * 0.6, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = LAJU
	s.stereo = false
	s.data = data
	return s
