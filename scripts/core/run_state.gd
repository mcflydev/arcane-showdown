class_name RunState
extends RefCounted
## Uma jornada: mapa, baralho, relíquias, itens, óbolos e pontos entre duelos.
## Tudo sai da semente, por lugar e por assunto. O mesmo código dá o mesmo mapa,
## os mesmos rivais e a mesma loja, não importa como o jogador lutou antes.

## O que há em cada noite. A ordem entre as três trilhas é sorteada.
const NIGHTS := [
	["duelo", "duelo", "duelo"],
	["duelo", "elite", "mercador"],
	["fogueira", "mercador", "duelo"],
	["duelo", "elite", "elite"],
	["fogueira", "mercador", "elite"],
	["elite", "elite", "duelo"],
	["chefe"],
]
const BOSS_LANE := 1
const HEAL_AFTER_DUEL := 3
const HEAL_CAMPFIRE := 4
const MIN_DECK := 7
const MAX_ITEMS := 3
const SOUL_WORTH := 7
const RESTOCK_PRICE := 2
const SERVICES := {"curar": 6, "forja": 7, "fogo": 5}

const COINS := {"duelo": 7, "elite": 12, "chefe": 0}
const POINTS := {"duelo": 100, "elite": 220, "chefe": 600}
const PERFECT_POINTS := 80
const FAST_POINTS := 40
const FAST_ROUNDS := 5
const REMATCH_POINTS := 60
const REMATCH_COINS := 4

const SEEDS := 1073741824            # 32 ^ 6: seis letras no código da jornada
const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

var hero := ""
var seed_value := 0
var sins := 0                         # pecados ativos, de 0 a 7
var daily := false
var souls := Duel.MAX_SOULS
var coins := 6
var score := 0
var deck: Array[String] = []
var relics: Array[String] = []
var items: Array[String] = []
var map: Array[Dictionary] = []      # noite -> {trilha: {kind, enemy, next}}
var path: Array[int] = []            # trilha tomada em cada noite
var stage := 0
var beaten: Array[String] = []
var stock: Array[Dictionary] = []
var restocks := 0
var paid := {}                         # prêmio do duelo que ainda não foi recolhido
var fight := {}                        # duelo em andamento, como estava na última jogada


func start(hero_id: String, chosen_seed: int, sin_level := 0, own_deck: Array[String] = []) -> void:
	hero = hero_id
	seed_value = posmod(chosen_seed, SEEDS)
	sins = clampi(sin_level, 0, CharacterDB.SINS.size())
	deck = own_deck.duplicate() if CardDB.deck_problem(own_deck) == "" else CharacterDB.hero_deck(hero_id)
	if sins >= 6:
		souls -= 1
	_draw_map()


# --- Código da jornada ---

## Personagem, pecados e semente em nove sinais, para outra pessoa jogar o mesmo mapa.
func code() -> String:
	var out := "%d%d-" % [CharacterDB.HEROES.keys().find(hero) + 1, sins]
	var left := seed_value
	for i in 6:
		out += LETTERS[left % 32]
		left /= 32
	return out


## Lê um código. Devolve {} se ele não existir.
static func read_code(text: String) -> Dictionary:
	var t := text.strip_edges().to_upper().replace("-", "").replace(" ", "")
	if t.length() != 8 or not t.left(2).is_valid_int():
		return {}
	var who := t.left(1).to_int() - 1
	var level := t.substr(1, 1).to_int()
	if who < 0 or who >= CharacterDB.HEROES.size() or level > CharacterDB.SINS.size():
		return {}
	var value := 0
	for i in range(5, -1, -1):
		var n := LETTERS.find(t[2 + i])
		if n < 0:
			return {}
		value = value * 32 + n
	return {"hero": CharacterDB.HEROES.keys()[who], "sin": level, "seed": value}


## A jornada do dia é a mesma para todo mundo que jogar nesta data.
static func daily_plan(date: String) -> Dictionary:
	var n := ("ritual " + date).hash()
	return {"hero": CharacterDB.HEROES.keys()[n % 4], "sin": (n / 4) % 4, "seed": n % SEEDS}


# --- Mapa ---

func _draw_map() -> void:
	var rng := _dice("mapa")
	for night in NIGHTS.size():
		var kinds: Array = NIGHTS[night].duplicate()
		_mix(kinds, rng)
		var column := {}
		for i in kinds.size():
			column[BOSS_LANE if kinds.size() == 1 else i] = {"kind": kinds[i], "next": [] as Array[int]}
		map.append(column)
	for night in NIGHTS.size() - 1:
		_link(map[night], map[night + 1], rng)
	for night in NIGHTS.size():
		var used: Array[String] = []
		for lane: int in map[night]:
			var node: Dictionary = map[night][lane]
			if node["kind"] in COINS:
				node["enemy"] = _cast(night, lane, used, rng)
				used.append(node["enemy"])


## Cada parada segue reto e às vezes desvia. Duas trilhas nunca se cruzam.
func _link(from: Dictionary, to: Dictionary, rng: RandomNumberGenerator) -> void:
	for lane: int in from:
		from[lane]["next"].append(lane if to.has(lane) else BOSS_LANE)
	if to.size() == 1:
		return
	for lane in 2:
		var roll := rng.randf()
		if roll < 0.42:
			from[lane]["next"].append(lane + 1)
		elif roll < 0.84:
			from[lane + 1]["next"].push_front(lane)


## Rival de uma parada: nunca repete na mesma noite, evita a parada seguinte
## e dá a vez a quem apareceu menos no mapa.
func _cast(night: int, lane: int, used: Array[String], rng: RandomNumberGenerator) -> String:
	var banned := used.duplicate()
	if night > 0:
		for before: int in map[night - 1]:
			var node: Dictionary = map[night - 1][before]
			if node["next"].has(lane) and node.has("enemy"):
				banned.append(node["enemy"])
	var fresh: Array[String] = []
	var any: Array[String] = []
	for id: String in CharacterDB.ENEMIES:
		if CharacterDB.ENEMIES[id]["tier"] == map[night][lane]["kind"] and not used.has(id):
			any.append(id)
			if not banned.has(id):
				fresh.append(id)
	var pool: Array[String] = []
	var least := 99
	for id in (any if fresh.is_empty() else fresh):
		var times := str(map).count("\"%s\"" % id)
		if times < least:
			least = times
			pool.clear()
		if times == least:
			pool.append(id)
	return pool[rng.randi_range(0, pool.size() - 1)]


## Trilhas que saem de onde o jogador está.
func options() -> Array[int]:
	var out: Array[int] = []
	if is_won():
		return out
	if stage == 0:
		out.assign(map[0].keys())
	else:
		out.assign(map[stage - 1][path[stage - 1]]["next"])
	return out


func enter(lane: int) -> Dictionary:
	assert(options().has(lane) and path.size() == stage)
	path.append(lane)
	stock.clear()
	restocks = 0
	return here()


func here() -> Dictionary:
	return map[stage][path[stage]]


func is_won() -> bool:
	return stage >= NIGHTS.size()


func advance() -> void:
	stage += 1
	paid = {}
	fight = {}


# --- Duelos ---

## Quem você já matou pode estar esperando de novo, mais forte.
func is_rematch(enemy_id: String) -> bool:
	return beaten.has(enemy_id)


func enemy_souls(enemy_id: String, night: int) -> int:
	var e: Dictionary = CharacterDB.ENEMIES[enemy_id]
	var n := int(e["souls"])
	if e["tier"] == "duelo" and night >= 3:
		n += 1
	if e["tier"] == "elite" and sins >= 5:
		n += 1
	if is_rematch(enemy_id):
		n += 1
	return mini(n, Duel.MAX_SOULS)


func enemy_skill(enemy_id: String) -> float:
	return minf(float(CharacterDB.ENEMIES[enemy_id]["skill"]) + 0.05 * sins, 1.0)


func make_duel() -> Duel:
	var enemy_id: String = here()["enemy"]
	var foe := CharacterDB.enemy_fighter(enemy_id)
	foe.souls = enemy_souls(enemy_id, stage)
	foe.max_souls = foe.souls
	if sins >= 3:
		foe.ash += 2
	if sins >= 7 and foe.second_wind > 0:
		foe.second_wind += 1
	var d := Duel.new()
	if sins >= 4:
		d.midnight -= 2
	var me := CharacterDB.hero_fighter(hero, souls, deck, relics)
	me.items = items.duplicate()
	d.start(me, foe, _dice("duelo").randi())
	return d


## Semente das decisões do rival nesta parada.
func rival_seed() -> int:
	return _dice("rival").randi()


## Fecha um duelo vencido. Devolve {lines: [[motivo, pontos]], points, coins, relic}.
func settle(d: Duel) -> Dictionary:
	var me := d.fighters[0]
	var kind: String = here()["kind"]
	var enemy: String = here()["enemy"]
	souls = me.souls
	items = me.items.duplicate()
	if relics.has("coracao") and me.second_wind == 0:
		relics.erase("coracao")

	var lines: Array[Array] = [["Rival derrotado", POINTS[kind]]]
	var gained: int = COINS[kind]
	if me.lost == 0:
		lines.append(["Sem perder uma alma", PERFECT_POINTS])
		gained += 3
	if d.round_n - 1 <= FAST_ROUNDS:
		lines.append(["Em %d rodadas" % (d.round_n - 1), FAST_POINTS])
	if is_rematch(enemy):
		lines.append(["Revanche", REMATCH_POINTS])
		gained += REMATCH_COINS
	if relics.has("bolsa"):
		gained += 3
	if kind == "chefe":
		lines.append(["Almas no tambor", souls * 30])
		lines.append(["Óbolos guardados", coins * 3])
	var points := 0
	for l in lines:
		points += int(l[1])
	if sins > 0:
		var extra := points * sins * 15 / 100
		lines.append(["Pecados: +%d%%" % (sins * 15), extra])
		points += extra
	score += points
	coins += gained
	beaten.append(enemy)
	if kind != "chefe":
		heal(HEAL_AFTER_DUEL + (1 if relics.has("frasco") else 0) - int(sins >= 1))
	fight = {}
	paid = {"lines": lines, "points": points, "coins": gained,
		"relic": gain_relic() if kind == "elite" else ""}
	return paid


func reward_cards(n := 3) -> Array[String]:
	return _sample(CardDB.reward_pool(), n, _dice("cartas"))


# --- Corpo e bolsos ---

func heal(n: int) -> void:
	souls = mini(souls + n, Duel.MAX_SOULS)


func campfire_heal() -> int:
	return HEAL_CAMPFIRE - int(sins >= 1)


func missing_relics() -> Array[String]:
	var pool: Array[String] = []
	for id: String in CharacterDB.RELICS:
		if not relics.has(id):
			pool.append(id)
	return pool


## Entrega uma relíquia que o jogador ainda não tem ("" se já tem todas).
func gain_relic() -> String:
	var got := _sample(missing_relics(), 1, _dice("reliquia"))
	if got.is_empty():
		return ""
	relics.append(got[0])
	return got[0]


func can_remove_card() -> bool:
	return deck.size() > MIN_DECK


## Cartas que a forja ainda pode melhorar.
func forgeable() -> Array[int]:
	var out: Array[int] = []
	for i in deck.size():
		if not CardDB.is_forged(deck[i]):
			out.append(i)
	return out


func forge(index: int) -> void:
	deck[index] = CardDB.forged(deck[index])


# --- Vendedor de Almas ---

func price(base: int) -> int:
	return maxi(base + (2 if sins >= 2 else 0) - (2 if relics.has("chave") else 0), 1)


## Enche a carroça: três cartas, duas relíquias e três itens.
func open_shop() -> void:
	stock.clear()
	var rng := _dice("loja %d" % restocks)
	for id in _sample(CardDB.reward_pool(), 3, rng):
		var forged := rng.randf() < 0.3
		stock.append({"type": "carta", "id": CardDB.forged(id) if forged else id, "base": 9 if forged else 6})
	for id in _sample(missing_relics(), 2, rng):
		stock.append({"type": "reliquia", "id": id, "base": int(CharacterDB.RELICS[id]["price"])})
	var pool: Array[String] = []
	pool.assign(CharacterDB.ITEMS.keys())
	for id in _sample(pool, 3, rng):
		stock.append({"type": "item", "id": id, "base": int(CharacterDB.ITEMS[id]["price"])})


func can_buy(offer: Dictionary) -> bool:
	return not offer.get("sold", false) and coins >= price(offer["base"]) \
		and (offer["type"] != "item" or items.size() < MAX_ITEMS)


func buy(offer: Dictionary) -> bool:
	if not can_buy(offer):
		return false
	coins -= price(offer["base"])
	offer["sold"] = true
	match offer["type"]:
		"carta": deck.append(offer["id"])
		"reliquia": relics.append(offer["id"])
		"item": items.append(offer["id"])
	return true


func can_serve(service: String) -> bool:
	if coins < price(SERVICES[service]):
		return false
	match service:
		"curar": return souls < Duel.MAX_SOULS
		"forja": return not forgeable().is_empty()
		_: return can_remove_card()


func pay_service(service: String) -> void:
	coins -= price(SERVICES[service])


func can_restock() -> bool:
	return coins >= price(RESTOCK_PRICE)


func restock() -> void:
	coins -= price(RESTOCK_PRICE)
	restocks += 1
	open_shop()


func can_sell_soul() -> bool:
	return souls > 1


func sell_soul() -> void:
	souls -= 1
	coins += SOUL_WORTH


# --- Sorte ---

## Um dado só para este assunto, neste lugar do mapa.
func _dice(about: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	var lane := path[stage] if path.size() > stage else -1
	rng.seed = ("%d|%d|%d|%s" % [seed_value, stage, lane, about]).hash()
	return rng


static func _mix(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = list[i]
		list[i] = list[j]
		list[j] = tmp


static func _sample(from: Array[String], n: int, rng: RandomNumberGenerator) -> Array[String]:
	var pool := from.duplicate()
	var out: Array[String] = []
	while out.size() < n and not pool.is_empty():
		var i := rng.randi_range(0, pool.size() - 1)
		out.append(pool[i])
		pool.remove_at(i)
	return out
