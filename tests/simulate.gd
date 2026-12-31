extends SceneTree
## Mede o equilíbrio com a máquina jogando dos dois lados.
## Rodar: godot --headless --path . --script res://tests/simulate.gd -- duelos   (ou: jornadas)

const DUELS := 2000
const RUNS := 1000
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 2026
	var ids: Array = CharacterDB.HEROES.keys()
	if OS.get_cmdline_user_args().has("jornadas"):
		_runs(ids)
	else:
		_duels(ids)
	quit()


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


func _runs(ids: Array) -> void:
	print("== Jornadas vencidas ==")
	for a: String in ids:
		var wins := 0
		var stages := 0
		for i in RUNS:
			var run := play_run(a)
			wins += int(run.is_won())
			stages += run.stage
		print("%-11s %5.1f%%  etapa média %.1f de 7" % [a, 100.0 * wins / RUNS, float(stages) / RUNS])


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
			picks[side] = DuelAI.choose(d, side, skills[side], rng, not_suit)
		d.resolve(picks[0], picks[1])


func play_run(hero: String) -> RunState:
	var run := RunState.new()
	run.start(hero, rng.randi())
	while not run.is_won():
		var opt: Dictionary = run.options[rng.randi_range(0, run.options.size() - 1)]
		if opt.has("enemy"):
			var d := run.make_duel(opt["enemy"])
			play(d, 0.8, CharacterDB.ENEMIES[opt["enemy"]]["skill"])
			if d.fighters[0].souls <= 0:
				return run
			run.after_victory(d.fighters[0].souls)
			run.deck.append(run.reward_cards(1)[0])
			if opt["kind"] == "elite":
				run.gain_relic()
		elif opt["kind"] == "fogueira":
			run.heal(RunState.HEAL_CAMPFIRE)
		elif run.souls > 4:
			run.souls -= 2
			run.gain_relic()
		run.advance()
	return run
