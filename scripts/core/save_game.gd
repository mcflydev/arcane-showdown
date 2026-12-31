class_name SaveGame
## A jornada em andamento, gravada sozinha a cada passo e a cada rodada.
## Há uma só: voltar ao jogo continua do mesmo ponto, e não dá para desfazer uma jogada.

const VERSION := 1

static var path := "user://jornada.save"


## Grava ao lado e troca no fim: se a luz cair no meio, o arquivo antigo continua inteiro.
static func write(run: RunState) -> void:
	var f := FileAccess.open(path + ".novo", FileAccess.WRITE)
	if f == null:
		return
	f.store_var({"version": VERSION, "run": pack(run)})
	f.close()
	DirAccess.rename_absolute(path + ".novo", path)


## A jornada gravada, ou null se não houver nenhuma que dê para continuar.
static func read() -> RunState:
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() < 8 or f.get_32() != f.get_length() - 4:
		return null
	f.seek(0)
	var data: Variant = f.get_var()
	if not data is Dictionary or data.get("version") != VERSION or not data.get("run") is Dictionary:
		return null
	var run := RunState.new()
	unpack(run, data["run"])
	return run if _is_sound(run) else null


static func erase() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## Todas as variáveis de um objeto de regra, por nome. Objetos dentro dele ficam de fora.
static func pack(thing: Object) -> Dictionary:
	var out := {}
	for p in thing.get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var value: Variant = thing.get(p["name"])
			if value is Array or value is Dictionary:
				value = value.duplicate(true)
			if not value is Object:
				out[p["name"]] = value
	return out


static func unpack(thing: Object, data: Dictionary) -> void:
	for p in thing.get_property_list():
		var key: String = p["name"]
		if not p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE or not data.has(key) or typeof(data[key]) != typeof(thing.get(key)):
			continue
		if data[key] is Array:
			(thing.get(key) as Array).assign(data[key])
		else:
			thing.set(key, data[key])


## Um arquivo estragado ou de outra versão das cartas não pode derrubar o jogo.
static func _is_sound(run: RunState) -> bool:
	if not CharacterDB.HEROES.has(run.hero) or run.map.size() != RunState.NIGHTS.size() or run.is_won():
		return false
	if run.path.size() < run.stage or run.path.size() > run.stage + 1 or run.souls < 1 or run.deck.is_empty():
		return false
	for id in run.deck:
		if not CardDB.CARDS.has(CardDB.base(id)):
			return false
	for id in run.relics:
		if not CharacterDB.RELICS.has(id):
			return false
	for id in run.items:
		if not CharacterDB.ITEMS.has(id):
			return false
	for night in run.path.size():
		if not run.map[night].has(run.path[night]):
			return false
	return true
