extends SceneTree
## Mede o equilíbrio com a máquina jogando dos dois lados.
## Rodar: godot --headless --path . --script res://tests/simulate.gd -- duelos   (ou: jornadas, pecados, pecados 0 3 7, montados elfo)

const DUELS := 2000
const RUNS := 1000
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 2026
	var ids: Array = CharacterDB.HEROES.keys()
	var args := OS.get_cmdline_user_args()
	if args.has("montados"):
		_built(args[1])
	elif args.has("pecados") and args.size() > 1:
		for level in args.slice(1):
			_runs(ids, int(level))
	elif args.has("jornadas"):
		_runs(ids, 0)
	elif args.has("pecados"):
		for level in CharacterDB.SINS.size() + 1:
			_runs(ids, level)
	else:
		_duels(ids)
	quit()


## Baralhos sorteados no limite do peso, com a coleção completa: algum quebra o jogo?
func _built(hero: String) -> void:
	var all: Array[String] = []
	all.assign(CardDB.CARDS.keys())
	var found: Array[Array] = []
	while found.size() < 24:
		var deck: Array[String] = []
		for i in 80:
			var id := all[rng.randi_range(0, all.size() - 1)]
			if CardDB.refuse(deck, id) == "":
				deck.append(id)
		if CardDB.deck_problem(deck) != "" or CardDB.deck_weight(deck) < CardDB.MAX_WEIGHT:
			continue
		var wins := 0
		for i in 300:
			wins += int(play_run(hero, 0, deck).is_won())
		found.append([wins / 3.0, deck])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var sum := 0.0
	for f in found:
		sum += f[0]
	print("%s, 24 baralhos no peso máximo: pior %.1f%%, média %.1f%%, melhores:" % [hero, found[-1][0], sum / 24])
	for f: Array in found.slice(0, 2):
		print("  %.1f%% %s" % [f[0], ", ".join(f[1])])


func _duels(ids: Array) -> void:
	print("== Personagem contra personagem (% de vitória da linha) ==")
	var rounds := 0
	var total := 0
	for a: String in ids:
		var line := "%-11s" % a
		var sum := 0.0
		for b: String in ids:
			var wins := 0
			for i in DUELS:
				var d := Duel.new()
				d.start(CharacterDB.hero_fighter(a, 6, CharacterDB.hero_deck(a), []),
					CharacterDB.hero_fighter(b, 6, CharacterDB.hero_deck(b), []), rng.randi())
				play(d, 0.7, 0.7)
				wins += int(d.fighters[1].souls <= 0)
				rounds += d.round_n - 1
				total += 1
			line += "%6.1f" % (100.0 * wins / DUELS)
			if a != b:
				sum += 100.0 * wins / DUELS
		print(line, "  média %.1f" % (sum / 3.0))
	print("Rodadas por duelo: %.1f" % (float(rounds) / total))


func _runs(ids: Array, level: int) -> void:
	print("== Jornadas com %d pecado(s) ==" % level)
	for a: String in ids:
		var wins := 0
		var stages := 0
		var points := 0
		var coins := 0
		var relics := 0
		for i in RUNS:
			var run := play_run(a, level)
			wins += int(run.is_won())
			stages += run.stage
			points += run.score
			coins += run.coins
			relics += run.relics.size()
		print("%-11s %5.1f%%  noites %.1f de 7  pontos %d  óbolos no fim %.1f  relíquias %.1f" % [a, 100.0 * wins / RUNS,
			float(stages) / RUNS, points / RUNS, float(coins) / RUNS, float(relics) / RUNS])


func play(d: Duel, skill_a: float, skill_b: float) -> void:
	while not d.is_over():
		var skills: Array[float] = [skill_a, skill_b]
		var picks: Array[Dictionary] = [{}, {}]
		# Quem tem a visão escolhe depois que o rival já travou a carta.
		var first := 1 if d.fighters[0].power == "olho" else 0
		for side: int in [first, 1 - first]:
			var not_suit := -1
			if not picks[1 - side].is_empty() and d.fighters[side].power == "olho":
				not_suit = d.use_sight(side, picks[1 - side])
			if side == 0:
				_use_items(d)
			picks[side] = DuelAI.choose(d, side, skills[side], rng, not_suit)
		d.resolve(picks[0], picks[1])


## Um jogador mediano: usa os itens cedo ou tarde, sem grande estratégia.
func _use_items(d: Duel) -> void:
	var me := d.fighters[0]
	for id in me.items.duplicate():
		if not d.can_use(0, id):
			continue
		var good := rng.randf() < 0.25
		match id:
			"agua": good = me.souls <= 3
			"uisque": good = me.ash <= 2
			"espelho": good = false     # a máquina não sabe usar o que vê
		if good:
			d.use_item(0, id, {"index": 0})


func play_run(hero: String, level := 0, deck: Array[String] = []) -> RunState:
	var run := RunState.new()
	run.start(hero, rng.randi(), level, deck)
	while not run.is_won():
		var lanes := run.options()
		var lane := lanes[rng.randi_range(0, lanes.size() - 1)]
		for other in lanes:
			if run.souls <= 3 and run.map[run.stage][other]["kind"] == "fogueira":
				lane = other
		var node := run.enter(lane)
		match node["kind"]:
			"fogueira":
				if run.souls >= 6:
					run.deck.remove_at(rng.randi_range(0, run.deck.size() - 1))
				run.heal(run.campfire_heal())
			"mercador":
				_shop(run)
			_:
				var d := run.make_duel()
				play(d, 0.8, run.enemy_skill(node["enemy"]))
				if d.fighters[0].souls <= 0:
					return run
				run.settle(d)
				if node["kind"] != "chefe":
					run.deck.append(run.reward_cards(1)[0])
		run.advance()
	return run


func _shop(run: RunState) -> void:
	run.open_shop()
	while run.souls < 4 and run.can_serve("curar"):
		run.pay_service("curar")
		run.heal(2)
	for type: String in ["reliquia", "item", "carta"]:
		for offer in run.stock:
			if offer["type"] == type and offer["id"] != "espelho":
				run.buy(offer)
	while run.can_serve("forja"):
		run.pay_service("forja")
		var able := run.forgeable()
		run.forge(able[rng.randi_range(0, able.size() - 1)])
