class_name Settings
## Preferências do jogador, guardadas entre sessões.

const PATH := "user://settings.cfg"
const CLOCKS: Array[int] = [45, 90, 0]

static var volume := 0.8
static var shake := true
static var grain := true
static var clock := 45           # segundos por rodada; 0 = sem limite


static func load_file() -> void:
	var f := ConfigFile.new()
	if f.load(PATH) == OK:
		volume = clampf(float(f.get_value("audio", "volume", volume)), 0.0, 1.0)
		shake = bool(f.get_value("video", "shake", shake))
		grain = bool(f.get_value("video", "grain", grain))
		clock = int(f.get_value("jogo", "tempo", clock))
		if not CLOCKS.has(clock):
			clock = 45
	apply()


static func save_file() -> void:
	var f := ConfigFile.new()
	f.set_value("audio", "volume", volume)
	f.set_value("video", "shake", shake)
	f.set_value("video", "grain", grain)
	f.set_value("jogo", "tempo", clock)
	f.save(PATH)
	apply()


static func apply() -> void:
	AudioServer.set_bus_mute(0, volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
