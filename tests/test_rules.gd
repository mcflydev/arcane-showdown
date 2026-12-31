extends SceneTree
## Rodar: godot --headless --path . --script res://tests/test_rules.gd

var failures := 0


func _init() -> void:
	_test_cycle()
	_test_damage()
	_test_powers()
	_test_boss_and_deck()
	_test_determinism()
	_test_items()
	_test_new_relics()
	_test_maps()
	_test_shop()
	_test_codes()
	_test_sins()
	_test_new_cards()
	_test_decks()
	_test_save()
	_test_profile()
	print("REGRAS: ", "OK" if failures == 0 else "%d FALHA(S)" % failures)
	quit(1 if failures > 0 else 0)


func check(cond: bool, what: String) -> void:
	if not cond:
		failures += 1
		printerr("FALHOU: ", what)


func duel(card_a: String, card_b: String, power_a := "", power_b := "") -> Duel:
	var d := Duel.new()
	var a := Duel.Fighter.new()
	var b := Duel.Fighter.new()
	a.power = power_a
	b.power = power_b
	for i in 8:
		a.draw_pile.append(card_a)
		b.draw_pile.append(card_b)
	d.start(a, b, 1)
	a.ash = 6
	b.ash = 6
	return d


func pick(stake := false, power := false) -> Dictionary:
	return {"index": 0, "stake": stake, "power": power}


func _test_cycle() -> void:
	var c: Array[String] = ["revolver", "olhado", "poncho"]
	for i in 3:
		check(duel(c[i], c[(i + 1) % 3]).resolve(pick(), pick())["winner"] == 0, "ciclo %d" % i)
		check(duel(c[(i + 1) % 3], c[i]).resolve(pick(), pick())["winner"] == 1, "ciclo inverso %d" % i)
		check(duel(c[i], c[i]).resolve(pick(), pick())["winner"] == -1, "empate %d" % i)
	var r := duel("prata", "espingarda").resolve(pick(), pick())
	check(r["winner"] == 0 and r["by"] == "calibre" and r["damage"] == 1, "calibre desempata")
	var d := duel("revolver", "revolver")
	d.fighters[1].relics.append("ferradura")
	check(d.resolve(pick(), pick())["winner"] == 1, "ferradura vence empate")


func _test_damage() -> void:
	check(duel("espingarda", "olhado").resolve(pick(), pick())["damage"] == 2, "dano da carta")
	check(duel("revolver", "olhado").resolve(pick(true), pick())["damage"] == 2, "aposta do vencedor")
	check(duel("revolver", "olhado").resolve(pick(), pick(true))["damage"] == 2, "aposta do perdedor")
	check(duel("ultima", "contrato").resolve(pick(true), pick(true))["damage"] == 3, "limite de 3")
	check(duel("olhado", "rosario").resolve(pick(), pick())["damage"] == 0, "escudo do rosário")
	var d := duel("revolver", "olhado")
	d.round_n = Duel.MIDNIGHT
	check(d.resolve(pick(), pick())["damage"] == 2, "meia-noite")
	d = duel("revolver", "olhado")
	d.fighters[0].ash = 1
	check(d.resolve(pick(true), pick())["damage"] == 1, "aposta sem cinzas é ignorada")
	d = duel("costas", "olhado")
	d.fighters[0].ash = 0
	d.resolve(pick(), pick())
	check(d.fighters[0].ash == 3, "roubo de cinzas")
	d = duel("sanguessuga", "poncho")
	d.fighters[0].souls = 3
	d.resolve(pick(), pick())
	check(d.fighters[0].souls == 4 and d.fighters[1].souls == 5, "sanguessuga cura")


func _test_powers() -> void:
	check(duel("revolver", "olhado", "tiro").resolve(pick(false, true), pick())["damage"] == 2, "gatilho")
	check(duel("revolver", "olhado", "", "ossos").resolve(pick(), pick(false, true))["damage"] == 0, "ossos")
	# Praga perderia para Chumbo; com o pacto vira Chumbo e empata em naipe.
	var r := duel("febre", "revolver", "pacto").resolve(pick(false, true), pick())
	check(r["suits"][0] == CardDB.CHUMBO and r["winner"] == 0 and r["by"] == "calibre", "pacto")
	for i in 20:
		var d := duel("revolver", "olhado", "olho")
		d.rng.seed = i
		var not_suit := d.use_sight(0, pick())
		check(not_suit != CardDB.PRAGA and not_suit >= 0 and d.fighters[0].ash == 3, "olho não mente")


func _test_boss_and_deck() -> void:
	var d := duel("revolver", "olhado")
	d.fighters[1].souls = 1
	d.fighters[1].second_wind = 2
	d.resolve(pick(), pick())
	check(d.fighters[1].souls == 2 and not d.is_over(), "chefe recarrega")
	for i in 2:
		d.resolve(pick(), pick())
	check(d.is_over(), "chefe morre na segunda vez")
	d = duel("revolver", "revolver")
	for i in 30:
		d.resolve(pick(), pick())
	for f in d.fighters:
		check(f.hand.size() == 4 and f.hand.size() + f.draw_pile.size() + f.discard.size() == 8, "baralho conservado")


func _test_determinism() -> void:
	var results: Array[String] = []
	for n in 2:
		var run := RunState.new()
		run.start("bruxo", 77)
		run.enter(0)
		var d := run.make_duel()
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		while not d.is_over():
			d.resolve(DuelAI.choose(d, 0, 0.5, rng), DuelAI.choose(d, 1, 0.5, rng))
		results.append("%d/%d/%d" % [d.round_n, d.fighters[0].souls, d.fighters[1].souls])
	check(results[0] == results[1], "mesma semente, mesmo duelo")


func _test_items() -> void:
	var d := duel("revolver", "olhado")
	var me := d.fighters[0]
	me.items = ["uisque", "agua", "polvora", "sal", "espelho", "manga"]
	check(not d.can_use(0, "uisque") and not d.can_use(0, "agua"), "item inútil não é gasto")
	me.ash = 1
	me.souls = 3
	d.use_item(0, "uisque", {})
	d.use_item(0, "agua", {})
	check(me.ash == 4 and me.souls == 5, "uísque e água")
	check(d.use_item(0, "espelho", pick()) == CardDB.PRAGA, "espelho mostra o naipe certo")
	d.use_item(0, "manga", {})
	check(me.hand.size() == 4 and me.hand.size() + me.draw_pile.size() + me.discard.size() == 8, "manga conserva o baralho")
	d.use_item(0, "polvora", {})
	check(d.resolve(pick(), pick())["damage"] == 2 and not me.powder, "pólvora vale uma rodada")
	check(me.items == ["sal"], "itens usados saem do bolso")
	d = duel("olhado", "ultima")
	d.fighters[0].items = ["sal"]
	d.use_item(0, "sal", {})
	check(d.resolve(pick(), pick())["damage"] == 1 and d.fighters[0].lost == 1, "sal segura 2 almas")


func _test_new_relics() -> void:
	var d := duel("revolver", "olhado")
	d.fighters[0].relics = ["anel", "luva"]
	d.fighters[0].ash = 1
	check(d.resolve(pick(true), pick())["damage"] == 3, "anel e luva")
	d.fighters[0].ash = 0
	check(d.resolve(pick(), pick())["damage"] == 1, "anel só na primeira vitória")
	d = duel("revolver", "olhado")
	d.fighters[1].relics = ["relogio"]
	d.round_n = d.midnight
	check(d.resolve(pick(), pick())["damage"] == 1, "relógio ignora a meia-noite")
	d = duel("prata", "revolver")
	d.fighters[0].relics = ["pena"]
	d.fighters[0].ash = 0
	d.resolve(pick(), pick())
	check(d.fighters[0].ash == 3, "pena no calibre")
	check(CardDB.val("prata+", "cal") == 5 and CardDB.val("prata+", "dmg") == 1, "carta forjada")


func _test_maps() -> void:
	var picture := ""
	for s in 600:
		var run := RunState.new()
		run.start("pistoleiro", s * 7919)
		var again := RunState.new()
		again.start("pistoleiro", s * 7919)
		check(str(run.map) == str(again.map), "mapa repetível %d" % s)
		picture += str(run.map).md5_text()[0]
		var reached: Array = run.map[0].keys()
		for night in RunState.NIGHTS.size():
			var column: Dictionary = run.map[night]
			for lane: int in column:
				check(reached.has(lane), "parada alcançável %d/%d/%d" % [s, night, lane])
				if night < 6:
					check(not column[lane]["next"].is_empty(), "parada com saída")
				for to: int in column[lane]["next"]:
					check(run.map[night + 1].has(to) and (night == 5 or absi(to - lane) <= 1), "trilha válida")
				if column.has(lane + 1) and night < 5:
					check(column[lane]["next"].max() <= column[lane + 1]["next"].min(), "trilhas não se cruzam")
				for other: int in column:
					check(other == lane or not column[lane].has("enemy") or column[other].get("enemy", "") != column[lane]["enemy"], "rival repetido na noite")
			var ahead: Array = []
			for lane: int in column:
				ahead.append_array(column[lane]["next"])
			reached = ahead
	check(picture.length() == 600 and picture.count(picture[0]) < 200, "mapas variam")
	# O que se faz num lugar não muda o que vem depois.
	var plays: Array[String] = []
	for n in 2:
		var run := RunState.new()
		run.start("elfo", 99)
		run.enter(0)
		for i in n * 5:
			run.reward_cards()
		run.advance()
		run.enter(run.options()[0])
		run.open_shop()
		plays.append(str(run.stock) + str(run.reward_cards()))
	check(plays[0] == plays[1], "sementes separadas por lugar")


func _test_shop() -> void:
	var run := RunState.new()
	run.start("bruxo", 5)
	run.enter(1)
	run.coins = 100
	run.open_shop()
	check(run.stock.size() == 8, "oito ofertas")
	var spent := 0
	for offer in run.stock:
		spent += run.price(offer["base"])
		check(run.buy(offer) and not run.buy(offer), "compra uma vez só")
	check(run.coins == 100 - spent and run.relics.size() == 2 and run.items.size() == 3 and run.deck.size() == 13, "a compra chega ao jogador")
	run.restock()
	for offer in run.stock:
		check(offer["type"] != "item" or not run.can_buy(offer), "bolso cheio")
		check(offer["type"] != "reliquia" or not run.relics.has(offer["id"]), "não vende relíquia repetida")
	run.coins = 0
	check(not run.can_serve("forja") and not run.can_restock(), "sem óbolos, sem negócio")
	run.souls = 1
	check(not run.can_sell_soul(), "a última alma não se vende")


func _test_codes() -> void:
	for hero: String in CharacterDB.HEROES:
		for s: int in [0, 1, 31, 32, 123456789, RunState.SEEDS - 1]:
			var run := RunState.new()
			run.start(hero, s, 7)
			var back := RunState.read_code(" %s " % run.code().to_lower())
			check(back == {"hero": hero, "sin": 7, "seed": s}, "código %s" % run.code())
	for bad: String in ["", "abc", "90-AAAAAA", "18-AAAAAA", "10-AAAAA0", "10-AAAAAAA", "+1AAAAAA"]:
		check(RunState.read_code(bad).is_empty(), "código inválido " + bad)
	check(RunState.daily_plan("2027-01-01") == RunState.daily_plan("2027-01-01"), "dia igual para todos")
	check(RunState.daily_plan("2027-01-01") != RunState.daily_plan("2027-01-02"), "dia diferente, jornada diferente")


func _test_sins() -> void:
	var run := RunState.new()
	run.start("pistoleiro", 3, 7)
	check(run.souls == 5 and run.campfire_heal() == 3 and run.price(5) == 7, "gula, avareza e luxúria")
	run.enter(0)
	var d := run.make_duel()
	check(d.midnight == Duel.MIDNIGHT - 2 and d.fighters[1].ash == 3, "preguiça e inveja")
	check(run.enemy_souls("madre", 1) == 5 and run.enemy_skill("barao") <= 1.0, "ira")
	d.fighters[1].souls = 0
	d.round_n = 4
	var paid := run.settle(d)
	check(paid["points"] == 451 and run.score == 451 and paid["coins"] == 10, "pontos: 220 mais 105%%, deu %s" % paid["points"])
	check(run.is_rematch(run.here()["enemy"]), "quem morreu volta mais forte")


func _test_profile() -> void:
	Profile.path = "user://teste_recordes.cfg"
	DirAccess.remove_absolute(Profile.path)
	Profile.load_file()
	check(Profile.unlocked == 1 and Profile.best() == 0, "perfil novo")
	for n in 10:
		var run := RunState.new()
		run.start("elfo", n, 1)
		run.score = 100 * (n % 5 + 1)
		run.stage = 7
		var got := Profile.close_run(run, n < 2)
		check(got["unlocked"] == (n + 2 if n == 0 else 0), "pecado liberado uma vez")
	Profile.table.clear()
	Profile.load_file()
	check(Profile.table.size() == Profile.TABLE_SIZE and Profile.best() == 500, "tabela guardada")
	check(Profile.unlocked == 2 and Profile.wins == 2 and Profile.best_streak == 2 and Profile.streak == 0, "sequência")
	DirAccess.remove_absolute(Profile.path)


func _test_new_cards() -> void:
	check(duel("gatling", "revolver").resolve(pick(), pick())["damage"] == 2, "metralhadora no calibre")
	var d := duel("dinamite", "olhado")
	d.resolve(pick(), pick())
	check(d.fighters[1].ash == 5, "dinamite queima cinzas: %d" % d.fighters[1].ash)
	d = duel("prego", "olhado", "", "ossos")
	d.fighters[1].salt = true
	check(d.resolve(pick(), pick(false, true))["damage"] == 2, "nada segura o prego")
	d = duel("espora", "olhado")
	d.fighters[0].fell = true
	check(d.resolve(pick(), pick())["damage"] == 2 and d.resolve(pick(), pick())["damage"] == 1, "espora só depois de perder")
	check(d.fighters[1].fell and not d.fighters[0].fell, "quem perdeu fica marcado")
	d = duel("cascavel", "poncho")
	check(d.resolve(pick(), pick())["lost"] == [0, 1], "veneno espera")
	d.fighters[1].hand[0] = "olhado"
	var r := d.resolve(pick(), pick())
	check(r["winner"] == -1 and r["lost"] == [0, 1] and d.fighters[1].venom == 0, "veneno age uma vez")
	d = duel("cascavel", "poncho")
	d.fighters[1].souls = 2
	d.resolve(pick(), pick())
	d.fighters[1].hand[0] = "olhado"
	d.resolve(pick(), pick())
	check(d.fighters[1].souls == 1, "veneno não mata")
	d = duel("revolver", "boneca")
	check(d.resolve(pick(), pick())["lost"] == [1, 1] and d.fighters[0].souls == 5, "espinho fere quem venceu")
	d.fighters[0].souls = 1
	d.resolve(pick(), pick())
	check(d.fighters[0].souls == 1, "espinho não mata")
	d = duel("caldeirao", "poncho")
	d.fighters[0].souls = 2
	check(d.resolve(pick(), pick())["damage"] == 3, "caldeirão no desespero")
	d = duel("ampulheta", "revolver")
	d.round_n = 4
	check(d.resolve(pick(), pick())["damage"] == 1 and d.resolve(pick(), pick())["damage"] == 2, "ampulheta depois da rodada 5")
	for id: String in CardDB.CARDS:
		check(CardDB.text(id) != "" or CardDB.STARTER.has(id), "carta sem texto " + id)
		for i in 3:
			check(ResourceLoader.exists("res://assets/art/cards/%s_%d.webp" % [id, i]), "carta sem arte " + id)
	for s in 3:
		check(CardDB.CARDS.keys().filter(func(id: String) -> bool: return CardDB.suit(id) == s).size() == 10, "dez cartas por naipe")


func _test_decks() -> void:
	for hero: String in CharacterDB.HEROES:
		check(CardDB.deck_problem(CharacterDB.hero_deck(hero)) == "", "baralho padrão vale " + hero)
	var deck: Array[String] = []
	check(CardDB.deck_problem(deck) != "", "baralho vazio não vale")
	for id: String in ["revolver", "revolver", "prata", "prata", "olhado", "olhado", "febre", "febre", "poncho"]:
		check(CardDB.refuse(deck, id) == "", "cabe " + id)
		deck.append(id)
	check(CardDB.refuse(deck, "revolver") != "", "terceira cópia não entra")
	check(CardDB.deck_problem(deck + (["sangue"] as Array[String])) != "", "falta Sudário")
	deck.append("viuva")
	check(CardDB.deck_problem(deck) == "" and CardDB.refuse(deck, "sangue") != "", "dez cartas prontas")
	var heavy: Array[String] = ["ultima", "ultima", "contrato", "contrato", "cova", "cova", "revolver", "olhado", "poncho", "prata"]
	check(CardDB.deck_problem(heavy) != "", "peso demais")
	var run := RunState.new()
	run.start("elfo", 1, 0, deck)
	check(run.deck == deck, "jornada usa o baralho montado")
	run = RunState.new()
	run.start("elfo", 1, 0, heavy)
	check(run.deck == CharacterDB.hero_deck("elfo"), "baralho inválido vira o padrão")
	Profile.path = "user://teste_baralhos.cfg"
	DirAccess.remove_absolute(Profile.path)
	Profile.load_file()
	check(Profile.owns("gatling") and not Profile.owns("ultima"), "coleção inicial")
	check(Profile.learn("ultima+") and not Profile.learn("ultima"), "carta entra uma vez na coleção")
	Profile.keep_deck("elfo", deck)
	Profile.load_file()
	check(Profile.owns("ultima") and Profile.deck_of("elfo") == deck, "coleção e baralho guardados")
	check(Profile.deck_of("bruxo") == CharacterDB.hero_deck("bruxo"), "sem baralho montado, o padrão")
	DirAccess.remove_absolute(Profile.path)


## Guardar e retomar em qualquer rodada dá exatamente a mesma jornada.
func _test_save() -> void:
	SaveGame.path = "user://teste_regras.save"
	SaveGame.erase()
	check(SaveGame.read() == null, "sem save")
	for s in 12:
		var ends: Array[String] = []
		for saving: bool in [false, true]:
			var run := RunState.new()
			run.start(CharacterDB.HEROES.keys()[s % 4], s * 31, s % 8)
			var luck := RandomNumberGenerator.new()
			luck.seed = s
			while not run.is_won():
				var lanes := run.options()
				var node := run.enter(lanes[luck.randi_range(0, lanes.size() - 1)])
				if node["kind"] == "mercador":
					run.open_shop()
					run.buy(run.stock[luck.randi_range(0, 7)])
				elif node.has("enemy"):
					var d := run.make_duel()
					while not d.is_over():
						if saving:
							run.fight = {"duel": d.to_dict()}
							SaveGame.write(run)
							run = SaveGame.read()
							d = Duel.from_dict(run.fight["duel"])
						d.resolve(DuelAI.choose(d, 0, 0.8, luck), DuelAI.choose(d, 1, 0.5, luck))
					if d.fighters[0].souls <= 0:
						break
					run.settle(d)
					run.deck.append(run.reward_cards(1)[0])
				if saving:
					SaveGame.write(run)
					run = SaveGame.read()
				run.advance()
			ends.append("%s %s %s" % [run.stage, run.score, SaveGame.pack(run)["deck"]])
		check(ends[0] == ends[1], "save não muda a jornada %d: %s" % [s, ends])
	var run := RunState.new()
	run.start("elfo", 3)
	run.deck[0] = "carta_que_nao_existe"
	SaveGame.write(run)
	check(SaveGame.read() == null, "save de outra versão é ignorado")
	for junk: String in ["", "lixo", "lixo lixo lixo lixo"]:
		var f := FileAccess.open(SaveGame.path, FileAccess.WRITE)
		f.store_string(junk)
		f.close()
		check(SaveGame.read() == null, "save estragado é ignorado")
	SaveGame.erase()
