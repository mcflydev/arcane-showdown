class_name Sfx
extends Node
## Toca efeitos e música. Sem instância (testes de regra), as chamadas não fazem nada.

const EFFECTS: Array[String] = ["shot", "curse", "shroud", "clash", "cylinder", "reload", "soul",
	"card", "click", "power", "bell", "heart", "victory", "defeat"]
const SUIT_HITS: Array[String] = ["shot", "curse", "shroud"]
const MUSIC_DB := -9.0

static var instance: Sfx

var streams := {}
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var tracks := {}
var current := ""


func _ready() -> void:
	instance = self
	for id in EFFECTS:
		streams[id] = load("res://assets/audio/%s.wav" % id)
	for i in 10:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	for id: String in ["town", "duel"]:
		var wav: AudioStreamWAV = load("res://assets/audio/%s.wav" % id)
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = roundi(wav.get_length() * wav.mix_rate)
		var p := AudioStreamPlayer.new()
		p.stream = wav
		p.volume_db = -60.0
		add_child(p)
		tracks[id] = p


func _exit_tree() -> void:
	for v in voices:
		v.stop()
	for id: String in tracks:
		tracks[id].stop()
	instance = null


static func play(id: String, volume_db := 0.0, vary := 0.05) -> void:
	if not is_instance_valid(instance):
		return
	var v := instance.voices[instance.next_voice]
	instance.next_voice = (instance.next_voice + 1) % instance.voices.size()
	v.stream = instance.streams[id]
	v.volume_db = volume_db
	v.pitch_scale = randf_range(1.0 - vary, 1.0 + vary)
	v.play()


static func music(id: String) -> void:
	if not is_instance_valid(instance) or instance.current == id:
		return
	instance.current = id
	for key: String in instance.tracks:
		var p: AudioStreamPlayer = instance.tracks[key]
		var tw := instance.create_tween()
		if key == id:
			p.play()
			tw.tween_property(p, "volume_db", MUSIC_DB, 1.2)
		else:
			tw.tween_property(p, "volume_db", -60.0, 1.2)
			tw.tween_callback(func() -> void:
				if instance.current != key:
					p.stop())
