extends SceneTree
## Rodar: godot --headless --path . --script res://tests/test_rules.gd

var failures := 0


func _init() -> void:
	_test_cycle()
	_test_damage()
	_test_powers()
	_test_boss_and_deck()
	_test_determinism()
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
		var d := run.make_duel("viuva")
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		while not d.is_over():
			d.resolve(DuelAI.choose(d, 0, 0.5, rng), DuelAI.choose(d, 1, 0.5, rng))
		results.append("%d/%d/%d" % [d.round_n, d.fighters[0].souls, d.fighters[1].souls])
	check(results[0] == results[1], "mesma semente, mesmo duelo")
