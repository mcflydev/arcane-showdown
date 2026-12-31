extends SceneTree
## Corta, mistura e iguala o volume das gravações de tools/original/sons.
## Rodar só ao trocar algum som:
## godot --headless --path . --script res://tools/cut_sounds.gd

const FROM := "res://tools/original/sons/"
const OUT := "res://assets/audio/"

## efeito: [volume (RMS do trecho mais forte, em dB), sumiço no fim (s), pedaços]
## pedaço: [arquivo, início, fim, entra em, volume em dB, velocidade, alinhar pela batida]
const CUTS := {
	"shot": [-11.0, 0.9, [["tiro.mp3", 0.0, 2.2, 0.0, 0.0, 0.92, true]]],
	"curse": [-12.0, 0.8, [["praga.mp3", 1.1, 3.2, 0.0, 0.0, 1.0, false], ["caixao.mp3", 0.1, 0.8, 0.0, 2.0, 0.4, true]]],
	"shroud": [-10.0, 0.5, [["caixao.mp3", 0.1, 0.8, 0.0, 0.0, 0.8, true],
		["caixao.mp3", 0.1, 0.8, 0.02, -4.0, 0.5, true], ["sarcofago.mp3", 5.15, 6.4, 0.12, 4.0, 0.9, false]]],
	"clash": [-17.0, 0.12, [["ricochete.mp3", 0.75, 1.32, 0.0, 0.0, 1.0, true]]],
	"cylinder": [-26.0, 0.05, [["tambor.mp3", 6.25, 6.95, 0.0, 0.0, 1.0, true]]],
	"reload": [-16.0, 0.15, [["recarga.mp3", 3.15, 3.5, 0.0, 5.0, 1.0, true], ["recarga.mp3", 4.65, 5.0, 0.26, 5.0, 1.0, true],
		["recarga.mp3", 8.65, 9.0, 0.52, 5.0, 1.0, true], ["recarga.mp3", 15.6, 16.2, 0.82, 3.0, 1.0, true]]],
	"soul": [-17.0, 0.5, [["alma.mp3", 0.3, 2.4, 0.0, 0.0, 1.0, false]]],
	"power": [-14.0, 0.9, [["portal.mp3", 0.33, 2.3, 0.0, 0.0, 1.0, false]]],
	"bell": [-13.0, 0.8, [["sino.mp3", 0.0, 4.3, 0.0, 0.0, 0.8, false]]],
	"heart": [-12.0, 0.1, [["coracao.mp3", 0.0, 0.74, 0.0, 0.0, 1.0, false]]],
	"victory": [-13.0, 2.5, [["corvos.mp3", 0.0, 9.0, 0.0, 0.0, 1.0, false]]],
	"defeat": [-12.0, 2.0, [["funeral.mp3", 7.35, 13.9, 0.0, 0.0, 0.9, true]]],
	"click": [-33.0, 0.03, [["tambor.mp3", 3.6, 3.85, 0.0, 0.0, 1.0, true]]],
	"coin": [-20.0, 0.12, [["recarga.mp3", 3.15, 3.5, 0.0, 0.0, 1.7, true], ["recarga.mp3", 4.65, 5.0, 0.09, -3.0, 2.0, true]]],
	"step": [-24.0, 0.08, [["caixao.mp3", 0.1, 0.4, 0.0, 0.0, 0.55, true]]],
	"card1": [-23.0, 0.05, [["carta1.ogg", 0.0, 0.4, 0.0, 0.0, 1.0, true]]],
	"card2": [-23.0, 0.05, [["carta2.ogg", 0.0, 0.4, 0.0, 0.0, 1.0, true]]],
	"card3": [-23.0, 0.05, [["carta3.ogg", 0.0, 0.4, 0.0, 0.0, 1.0, true]]],
	"card4": [-23.0, 0.05, [["carta4.ogg", 0.0, 0.4, 0.0, 0.0, 1.0, true]]],
}

var sr := int(AudioServer.get_mix_rate())
var cache := {}


func _init() -> void:
	for id: String in CUTS:
		_save(id, _mix(CUTS[id][2]), CUTS[id][0], CUTS[id][1])
	quit()


func _source(file: String) -> PackedVector2Array:
	if not cache.has(file):
		var s: AudioStream = AudioStreamOggVorbis.load_from_file(FROM + file) if file.ends_with("ogg") \
			else AudioStreamMP3.load_from_file(FROM + file)
		var playback := s.instantiate_playback()
		playback.start(0.0)
		cache[file] = playback.mix_audio(1.0, int(s.get_length() * sr))
	return cache[file]


func _mix(pieces: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in pieces:
		var src := _source(p[0])
		var a := int(p[1] * sr)
		var b := mini(int(p[2] * sr), src.size() - 1)
		if p[6]:
			a = _onset(src, a, b)
		var at := int(p[3] * sr)
		var n := int((b - a) / float(p[5]))
		if out.size() < at + n:
			out.resize(at + n)
		var gain := db_to_linear(p[4])
		for i in n:
			var x := a + i * float(p[5])
			var k := int(x)
			var edge := minf(1.0, minf(i / (0.002 * sr), (n - i) / (0.02 * sr)))
			out[at + i] += src[k].lerp(src[mini(k + 1, src.size() - 1)], x - k) * gain * edge
	return out


## Começo da batida mais forte do trecho, para o som não atrasar.
func _onset(src: PackedVector2Array, a: int, b: int) -> int:
	var top := 0.0
	for i in range(a, b):
		top = maxf(top, absf(src[i].x) + absf(src[i].y))
	for i in range(a, b):
		if absf(src[i].x) + absf(src[i].y) > top * 0.2:
			return maxi(a, i - int(0.006 * sr))
	return a


func _save(id: String, b: PackedVector2Array, target: float, fade: float) -> void:
	var win := sr / 10
	var best := 0.000001
	for s in range(0, maxi(1, b.size() - win / 2), win / 2):
		var e := 0.0
		for i in range(s, mini(s + win, b.size())):
			e += b[i].length_squared() / 2.0
		best = maxf(best, e / win)
	var gain := db_to_linear(target) / sqrt(best)
	var data := PackedByteArray()
	data.resize(b.size() * 4)
	var peak := 0.0
	for i in b.size():
		var v := b[i] * gain * minf(1.0, (b.size() - i) / (fade * sr))
		for c in 2:
			var x := _limit(v[c])
			peak = maxf(peak, absf(x))
			data.encode_s16(i * 4 + c * 2, int(x * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.mix_rate = sr
	wav.data = data
	var err := wav.save_to_wav(ProjectSettings.globalize_path(OUT + id + ".wav"))
	print("%-9s %.2fs  ganho %.1f dB  pico %.2f  erro %d" % [id, float(b.size()) / sr, linear_to_db(gain), peak, err])


## Amacia só o que passa de 0,7, sem estourar.
func _limit(x: float) -> float:
	var a := absf(x)
	return x if a <= 0.7 else signf(x) * (0.7 + 0.27 * tanh((a - 0.7) / 0.27))
