class_name Profile
## O que sobrevive à morte: coleção de cartas, baralhos, recordes, pecados liberados, sequência e o Ritual do Dia.

const TABLE_SIZE := 8

static var path := "user://recordes.cfg"
static var table: Array[Dictionary] = []      # maiores pontuações, da maior para a menor
static var unlocked := 1                      # até que pecado dá para jogar
static var streak := 0
static var best_streak := 0
static var wins := 0
static var runs := 0
static var daily_date := ""
static var daily_score := -1                  # -1: tentativa usada e ainda sem resultado
static var known: Array[String] = []          # cartas especiais liberadas para montar baralhos
static var decks := {}                        # personagem -> baralho montado


static func load_file() -> void:
	var f := ConfigFile.new()
	table.clear()
	var found := f.load(path) == OK
	for row: Variant in (f.get_value("recordes", "tabela", []) if found else []):
		if row is Dictionary and row.has_all(["score", "hero", "sin", "night", "won", "code", "date"]) \
				and CharacterDB.HEROES.has(row["hero"]):
			table.append(row)
	unlocked = clampi(int(f.get_value("perfil", "pecados", 1)), 1, CharacterDB.SINS.size())
	streak = int(f.get_value("perfil", "sequencia", 0))
	best_streak = int(f.get_value("perfil", "melhor_sequencia", 0))
	wins = int(f.get_value("perfil", "vitorias", 0))
	runs = int(f.get_value("perfil", "jornadas", 0))
	daily_date = str(f.get_value("dia", "data", ""))
	daily_score = int(f.get_value("dia", "pontos", -1))
	known.clear()
	for id: Variant in f.get_value("colecao", "cartas", []):
		if CardDB.reward_pool().has(id) and not known.has(id):
			known.append(id)
	for id in CardDB.GIFTS:
		if not known.has(id):
			known.append(id)
	decks.clear()
	var saved: Variant = f.get_value("colecao", "baralhos", {})
	for hero: String in CharacterDB.HEROES:
		if saved is Dictionary and saved.get(hero) is Array:
			var deck: Array[String] = []
			for id: Variant in saved[hero]:
				if id is String and owns(id):
					deck.append(id)
			if CardDB.deck_problem(deck) == "":
				decks[hero] = deck


## Grava ao lado e troca no fim: se a luz cair no meio, o arquivo antigo continua inteiro.
static func save_file() -> void:
	var f := ConfigFile.new()
	f.set_value("recordes", "tabela", table)
	f.set_value("perfil", "pecados", unlocked)
	f.set_value("perfil", "sequencia", streak)
	f.set_value("perfil", "melhor_sequencia", best_streak)
	f.set_value("perfil", "vitorias", wins)
	f.set_value("perfil", "jornadas", runs)
	f.set_value("dia", "data", daily_date)
	f.set_value("dia", "pontos", daily_score)
	f.set_value("colecao", "cartas", known)
	f.set_value("colecao", "baralhos", decks)
	if f.save(path + ".novo") == OK:
		DirAccess.rename_absolute(path + ".novo", path)


static func owns(id: String) -> bool:
	return CardDB.STARTER.has(id) or known.has(id)


## Carta ganha ou comprada numa jornada entra na coleção para sempre. Devolve se era nova.
static func learn(id: String) -> bool:
	id = CardDB.base(id)
	if owns(id):
		return false
	known.append(id)
	save_file()
	return true


static func deck_of(hero: String) -> Array[String]:
	var deck: Array[String] = []
	deck.assign(decks.get(hero, CharacterDB.hero_deck(hero)))
	return deck


static func keep_deck(hero: String, deck: Array[String]) -> void:
	decks[hero] = deck.duplicate()
	save_file()


static func today() -> String:
	return Time.get_date_string_from_system(true)


static func best() -> int:
	return 0 if table.is_empty() else int(table[0]["score"])


## A tentativa do dia é gasta ao começar, não ao terminar.
static func spend_daily(date: String) -> void:
	daily_date = date
	daily_score = -1
	save_file()


## Fecha a jornada. Devolve {place: lugar na tabela (0 = fora), record, unlocked: pecado novo ou 0}.
static func close_run(run: RunState, won: bool) -> Dictionary:
	runs += 1
	var out := {"place": 0, "record": run.score > best(), "unlocked": 0}
	if won:
		wins += 1
		streak += 1
		best_streak = maxi(best_streak, streak)
		if run.sins == unlocked and unlocked < CharacterDB.SINS.size():
			unlocked += 1
			out["unlocked"] = unlocked
	else:
		streak = 0
	if run.daily:
		daily_score = run.score
	if run.score > 0:
		var at := 0
		while at < table.size() and int(table[at]["score"]) >= run.score:
			at += 1
		table.insert(at, {"score": run.score, "hero": run.hero, "sin": run.sins, "won": won,
			"night": mini(run.stage + 1, RunState.NIGHTS.size()), "code": run.code(), "date": today(), "daily": run.daily})
		if table.size() > TABLE_SIZE:
			table.resize(TABLE_SIZE)
		if at < TABLE_SIZE:
			out["place"] = at + 1
	save_file()
	return out
