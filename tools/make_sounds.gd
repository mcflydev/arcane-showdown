extends SceneTree
## Gera todos os sons do jogo por síntese. Rodar só ao mudar algum som:
## godot --headless --path . --script res://tools/make_sounds.gd

const OUT := "res://assets/audio/"
var sr := 44100
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 1871
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_effects()
	sr = 22050
	_town()
	_duel()
	quit()


func _effects() -> void:
	var b := _buf(1.5)
	_noise(b, 0.0, 0.5, 1.0, 16.0, 9000, 700)
	_noise(b, 0.0, 1.2, 0.35, 4.5, 1400, 200)
	_tone(b, 0.0, 0.5, 0.9, 150, 38, 9.0)
	_save("shot", _reverb(b, 0.35), 0.95)

	b = _buf(1.5)
	for f: float in [92.0, 97.5, 138.0, 196.0]:
		_tone(b, 0.0, 1.2, 0.3, f * 1.7, f * 0.6, 2.6, 0.6)
	_noise(b, 0.0, 1.0, 0.5, 3.5, 500, 3200)
	_tone(b, 0.0, 0.3, 0.7, 120, 40, 12.0)
	_save("curse", _reverb(b, 0.45), 0.85)

	b = _buf(1.5)
	_tone(b, 0.0, 0.6, 1.0, 105, 34, 7.0)
	_noise(b, 0.0, 0.25, 0.7, 24.0, 2200, 250)
	_noise(b, 0.13, 0.3, 0.35, 20.0, 1200, 200)
	_bell(b, 0.02, 196.0, 0.22, 1.3)
	_save("shroud", _reverb(b, 0.4), 0.92)

	b = _buf(1.1)
	_tone(b, 0.0, 0.7, 0.5, 3400, 1100, 6.0)
	_tone(b, 0.0, 0.5, 0.35, 5150, 2300, 9.0)
	_noise(b, 0.0, 0.12, 0.9, 40.0, 10000, 2500)
	_save("clash", _reverb(b, 0.3), 0.7)

	b = _buf(0.6)
	for i in 6:
		_noise(b, 0.02 + i * 0.075 + i * i * 0.003, 0.03, 0.7, 170.0, 7000, 3000)
		_tone(b, 0.02 + i * 0.075 + i * i * 0.003, 0.04, 0.4, 2100, 1500, 110.0)
	_save("cylinder", b, 0.5)

	b = _buf(0.9)
	for i in 6:
		_noise(b, i * 0.09, 0.05, 0.6, 120.0, 6000, 2000)
		_tone(b, i * 0.09, 0.07, 0.5, 700 + i * 90, 500 + i * 90, 60.0)
	_noise(b, 0.62, 0.15, 1.0, 45.0, 8000, 1200)
	_tone(b, 0.62, 0.2, 0.7, 240, 90, 25.0)
	_save("reload", _reverb(b, 0.2), 0.75)

	b = _buf(1.6)
	for f: float in [740.0, 752.0, 1108.0]:
		_tone(b, 0.0, 1.4, 0.3, f, f * 0.42, 2.4, 0.0, 5.5)
	_noise(b, 0.0, 1.3, 0.3, 2.6, 2600, 500)
	_save("soul", _reverb(b, 0.6), 0.5)

	b = _buf(0.22)
	_noise(b, 0.0, 0.2, 0.8, 22.0, 1800, 5200)
	_save("card", b, 0.4)

	b = _buf(0.1)
	_noise(b, 0.0, 0.03, 0.5, 150.0, 5000, 2000)
	_tone(b, 0.0, 0.06, 0.6, 520, 260, 70.0)
	_save("click", b, 0.35)

	b = _buf(1.2)
	for f: float in [110.0, 116.5, 165.0]:
		_tone(b, 0.0, 1.0, 0.35, f, f * 2.4, 1.6, 0.5, 7.0)
	_noise(b, 0.0, 0.8, 0.25, 3.0, 600, 4500)
	_save("power", _reverb(b, 0.4), 0.55)

	b = _buf(3.2)
	_bell(b, 0.0, 110.0, 1.0, 3.0)
	_save("bell", _reverb(b, 0.45), 0.75)

	b = _buf(0.7)
	_tone(b, 0.0, 0.25, 1.0, 70, 40, 16.0)
	_tone(b, 0.24, 0.25, 0.7, 62, 36, 16.0)
	_save("heart", b, 0.7)

	b = _buf(4.0)
	var win: Array[float] = [146.8, 220.0, 293.7, 349.2, 440.0]
	for i in win.size():
		_pluck(b, i * 0.22, win[i], 3.0, 0.5)
	_bell(b, 1.1, 146.8, 0.6, 2.8)
	_save("victory", _reverb(b, 0.4), 0.8)

	b = _buf(4.0)
	var lose: Array[float] = [220.0, 207.7, 155.6, 146.8]
	for i in lose.size():
		_pluck(b, i * 0.42, lose[i], 2.6, 0.5)
	_bell(b, 1.7, 73.4, 0.9, 2.2)
	_save("defeat", _reverb(b, 0.5), 0.8)


## Menu e caminho: vento e violão esparso em ré menor.
func _town() -> void:
	var b := _buf(24.0)
	var notes := [[0.0, 73.4], [0.5, 146.8], [1.0, 220.0], [1.5, 174.6], [3.2, 155.6], [3.7, 146.8],
		[6.0, 58.3], [6.5, 116.5], [7.0, 174.6], [7.5, 233.1], [9.4, 220.0],
		[12.0, 73.4], [12.5, 146.8], [13.0, 220.0], [13.5, 293.7], [15.2, 277.2], [15.8, 220.0],
		[18.0, 55.0], [18.5, 110.0], [19.0, 164.8], [19.5, 155.6], [21.5, 146.8]]
	for n: Array in notes:
		_pluck(b, n[0], n[1], 4.0, 0.5, true)
	b = _loop_reverb(b, 0.4)
	_wind(b, 0.32)
	_save("town", b, 0.6)


## Duelo: pulso grave, baixo insistente e notas tortas.
func _duel() -> void:
	var beat := 16.0 / 24.0
	var b := _buf(16.0)
	for i in 24:
		if i % 2 == 0:
			_tone(b, i * beat, 0.3, 0.75, 72, 38, 13.0)
			_tone(b, i * beat + 0.2, 0.3, 0.45, 66, 36, 13.0)
		else:
			_noise(b, i * beat, 0.12, 0.10, 32.0, 6000, 2500)
	var bass: Array[float] = [73.4, 73.4, 87.3, 73.4, 77.8, 73.4, 73.4, 73.4, 87.3, 98.0, 77.8, 69.3]
	for i in 24:
		_pluck(b, i * beat, bass[i % 12], 1.2, 0.45, true)
	for n: Array in [[2.5, 293.7], [3.0, 311.1], [5.5, 220.0], [8.2, 293.7], [8.7, 349.2], [9.2, 311.1], [13.0, 233.1], [13.6, 220.0]]:
		_pluck(b, n[0], n[1], 2.4, 0.32, true)
	b = _loop_reverb(b, 0.3)
	_wind(b, 0.14)
	_save("duel", b, 0.6)


# --- Síntese ---

func _buf(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * sr))
	return b


func _noise(b: PackedFloat32Array, at: float, dur: float, amp: float, decay: float, lp0: float, lp1: float) -> void:
	var start := int(at * sr)
	var n := int(dur * sr)
	var y := 0.0
	for i in n:
		if start + i >= b.size():
			return
		var t := float(i) / sr
		var k := 1.0 - exp(-TAU * lerpf(lp0, lp1, float(i) / n) / sr)
		y += (rng.randf_range(-1.0, 1.0) - y) * k
		b[start + i] += y * amp * exp(-decay * t) * minf(1.0, (n - i) / 200.0)


func _tone(b: PackedFloat32Array, at: float, dur: float, amp: float, f0: float, f1: float, decay: float,
		grit := 0.0, vibrato := 0.0) -> void:
	var start := int(at * sr)
	var n := int(dur * sr)
	var phase := 0.0
	for i in n:
		if start + i >= b.size():
			return
		var t := float(i) / sr
		var f := f0 * pow(f1 / f0, float(i) / n)
		if vibrato > 0.0:
			f *= 1.0 + 0.02 * sin(TAU * vibrato * t)
		phase += TAU * f / sr
		var s := sin(phase)
		if grit > 0.0:
			s = lerpf(s, tanh(s * 5.0), grit)
		b[start + i] += s * amp * exp(-decay * t) * minf(1.0, i / 60.0) * minf(1.0, (n - i) / 400.0)


func _bell(b: PackedFloat32Array, at: float, f: float, amp: float, dur: float) -> void:
	var partials := [[0.5, 0.5], [1.0, 1.0], [1.19, 0.6], [1.5, 0.35], [2.0, 0.55], [2.74, 0.3], [4.1, 0.15]]
	for p: Array in partials:
		_tone(b, at, dur, amp * 0.35 * float(p[1]), f * float(p[0]), f * float(p[0]) * 0.999, 0.9 + float(p[0]) * 0.8)


func _pluck(b: PackedFloat32Array, at: float, f: float, dur: float, amp: float, wrap := false) -> void:
	var period := maxi(2, int(sr / f))
	var ring := PackedFloat32Array()
	ring.resize(period)
	var y := 0.0
	for i in period:
		y = lerpf(y, rng.randf_range(-1.0, 1.0), 0.45)
		ring[i] = y
	var start := int(at * sr)
	var n := int(dur * sr)
	for i in n:
		var j := start + i
		if j >= b.size():
			if not wrap:
				return
			j %= b.size()
		var a := ring[i % period]
		b[j] += a * amp * minf(1.0, (n - i) / 2000.0)
		ring[i % period] = (a + ring[(i + 1) % period]) * 0.498


func _reverb(b: PackedFloat32Array, mix: float) -> PackedFloat32Array:
	var out := b.duplicate()
	for d: float in [0.0297, 0.0371, 0.0411, 0.0533]:
		var delay := int(d * sr)
		var line := PackedFloat32Array()
		line.resize(delay)
		var low := 0.0
		for i in b.size():
			var echo := line[i % delay]
			low += (echo - low) * 0.45
			line[i % delay] = b[i] + low * 0.78
			out[i] += echo * mix * 0.4
	return out


func _loop_reverb(b: PackedFloat32Array, mix: float) -> PackedFloat32Array:
	# Duas voltas: a segunda já contém a cauda da primeira, então o laço não corta.
	var twice := b.duplicate()
	twice.append_array(b)
	return _reverb(twice, mix).slice(b.size())


func _wind(b: PackedFloat32Array, amp: float) -> void:
	var n := b.size()
	var white := PackedFloat32Array()
	white.resize(n)
	for i in n:
		white[i] = rng.randf_range(-1.0, 1.0)
	var y := 0.0
	var z := 0.0
	for i in n * 2:
		var p := TAU * float(i % n) / n
		var gust := 0.55 + 0.25 * sin(p * 2.0) + 0.2 * sin(p * 5.0 + 1.0)
		var k := 1.0 - exp(-TAU * (180.0 + 520.0 * gust) / sr)
		y += (white[i % n] - y) * k
		z += (y - z) * k
		if i >= n:
			b[i - n] += z * amp * gust * 2.2


func _save(name: String, b: PackedFloat32Array, peak: float) -> void:
	var top := 0.0001
	for v in b:
		top = maxf(top, absf(v))
	var looped := name == "town" or name == "duel"
	var data := PackedByteArray()
	data.resize(b.size() * 2)
	var sum := 0.0
	for i in b.size():
		var v := b[i] / top * peak
		if not looped:
			v *= minf(1.0, (b.size() - i) / (0.03 * sr))
		sum += v * v
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sr
	wav.data = data
	var err := wav.save_to_wav(ProjectSettings.globalize_path(OUT + name + ".wav"))
	var seam := absf(b[0] - b[b.size() - 1]) / top * peak
	print("%-9s %5.2fs  rms %.3f  emenda %.3f  erro %d" % [name, float(b.size()) / sr, sqrt(sum / b.size()), seam, err])
