class_name Sfx
extends Node
## Toca efeitos e música. Sem instância (testes de regra), as chamadas não fazem nada.

const EFFECTS: Array[String] = ["shot", "curse", "shroud", "clash", "cylinder", "reload", "soul",
	"click", "coin", "step", "power", "bell", "heart", "victory", "defeat"]
const SUIT_HITS: Array[String] = ["shot", "curse", "shroud"]
## Volume de cada música, em decibéis: iguala as gravações e deixa os efeitos na frente.
const MUSIC := {"menu": -6.0, "mapa": -6.0, "duelo": -9.0, "chefe": -9.0, "derrota": -3.0}

static var instance: Sfx

var streams := {}
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var tracks := {}
var current := ""
## Onde a música do mapa parou, para seguir dali depois do duelo.
var map_spot := 0.0


func _ready() -> void:
	instance = self
	for id in EFFECTS:
		streams[id] = load("res://assets/audio/%s.wav" % id)
	# Quatro gravações de carta, sorteadas sem repetir a última.
	var cards := AudioStreamRandomizer.new()
	cards.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	for i in 4:
		cards.add_stream(-1, load("res://assets/audio/card%d.wav" % (i + 1)))
	streams["card"] = cards
	for i in 10:
		var v := AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)
	for id: String in MUSIC:
		var song: AudioStreamMP3 = load("res://assets/audio/musica/%s.mp3" % id)
		song.loop = true
		var p := AudioStreamPlayer.new()
		p.stream = song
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
	if instance.current == "mapa":
		instance.map_spot = instance.tracks["mapa"].get_playback_position()
	if id == "menu":
		instance.map_spot = 0.0
	instance.current = id
	for key: String in instance.tracks:
		var p: AudioStreamPlayer = instance.tracks[key]
		var tw := instance.create_tween()
		if key == id:
			if not p.playing:
				p.play(instance.map_spot if id == "mapa" else 0.0)
			tw.tween_property(p, "volume_db", MUSIC[id], 1.2)
		else:
			tw.tween_property(p, "volume_db", -60.0, 1.2)
			tw.tween_callback(func() -> void:
				if instance.current != key:
					p.stop())
