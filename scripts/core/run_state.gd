class_name RunState
extends RefCounted
## Uma jornada roguelike: caminho, baralho, relíquias e almas entre duelos.

const STAGES := [
	["duelo", "duelo"],
	["duelo", "elite"],
	["fogueira", "mercador"],
	["duelo", "elite"],
	["fogueira", "mercador"],
	["elite"],
	["chefe"],
]
const HEAL_AFTER_DUEL := 3
const HEAL_CAMPFIRE := 4
const MIN_DECK := 7

var hero := ""
var souls := Duel.MAX_SOULS
var deck: Array[String] = []
var relics: Array[String] = []
var stage := 0
var seen: Array[String] = []
var options: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()


func start(hero_id: String, seed_value: int) -> void:
	hero = hero_id
	rng.seed = seed_value
	deck = CharacterDB.hero_deck(hero_id)
	_roll_options()


func is_won() -> bool:
	return stage >= STAGES.size()


func advance() -> void:
	stage += 1
	if not is_won():
		_roll_options()


func heal(n: int) -> void:
	souls = mini(souls + n, Duel.MAX_SOULS)


func make_duel(enemy_id: String) -> Duel:
	seen.append(enemy_id)
	var d := Duel.new()
	d.start(CharacterDB.hero_fighter(hero, souls, deck, relics),
		CharacterDB.enemy_fighter(enemy_id), rng.randi())
	return d


func after_victory(souls_left: int) -> void:
	souls = souls_left
	heal(HEAL_AFTER_DUEL + (1 if relics.has("frasco") else 0))


func reward_cards(n := 3) -> Array[String]:
	return _sample(CardDB.reward_pool(), n)


## Entrega uma relíquia que o jogador ainda não tem ("" se já tem todas).
func gain_relic() -> String:
	var pool: Array[String] = []
	for id: String in CharacterDB.RELICS:
		if not relics.has(id):
			pool.append(id)
	if pool.is_empty():
		return ""
	var got := pool[rng.randi_range(0, pool.size() - 1)]
	relics.append(got)
	return got


func can_remove_card() -> bool:
	return deck.size() > MIN_DECK


func _roll_options() -> void:
	options.clear()
	var used: Array[String] = []
	for kind: String in STAGES[stage]:
		var opt := {"kind": kind}
		if kind in ["duelo", "elite", "chefe"]:
			var pool: Array[String] = []
			for id: String in CharacterDB.ENEMIES:
				if CharacterDB.ENEMIES[id]["tier"] == kind and not used.has(id) and not seen.has(id):
					pool.append(id)
			var enemy := pool[rng.randi_range(0, pool.size() - 1)]
			used.append(enemy)
			opt["enemy"] = enemy
		options.append(opt)


func _sample(pool: Array[String], n: int) -> Array[String]:
	var out: Array[String] = []
	while out.size() < n and not pool.is_empty():
		var i := rng.randi_range(0, pool.size() - 1)
		out.append(pool[i])
		pool.remove_at(i)
	return out
