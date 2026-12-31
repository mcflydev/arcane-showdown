class_name Duel
extends RefCounted
## Regras puras do duelo, sem interface. Os dois lados escolhem em segredo e
## resolve() aplica a rodada. Com a mesma semente, o resultado é sempre o mesmo.
##
## Escolha: {"index": carta na mão, "stake": subiu a aposta, "power": usou a habilidade}

const HAND_SIZE := 4
const MAX_SOULS := 6
const MAX_ASH := 6
const STAKE_COST := 2
const MAX_DAMAGE := 3
const MIDNIGHT := 10
const HEART_SOULS := 2


class Fighter:
	var name := ""
	var power := ""
	var power_cost := 3
	var souls := MAX_SOULS
	var max_souls := MAX_SOULS
	var ash := 1
	var second_wind := 0
	var relics: Array[String] = []
	var draw_pile: Array[String] = []
	var hand: Array[String] = []
	var discard: Array[String] = []
	var history: Array[int] = []
	var tooth_used := false
	var ring_used := false
	var items: Array[String] = []
	var powder := false      # pólvora: vale só nesta rodada
	var salt := false        # círculo de sal: vale só nesta rodada
	var lost := 0            # almas perdidas no duelo inteiro
	var venom := 0           # almas que o veneno tira no fim da próxima rodada
	var fell := false        # perdeu a rodada anterior

	func hand_suits() -> Array[int]:
		var counts: Array[int] = [0, 0, 0]
		for id in hand:
			counts[CardDB.suit(id)] += 1
		return counts

	func calibre(id: String, as_suit: int) -> int:
		var c := CardDB.val(id, "cal")
		var suit_relics: Array[String] = ["estrela", "vela", "mortalha"]
		if relics.has(suit_relics[as_suit]):
			c += 1
		return c

	## Almas que a carta arranca agora, ao vencer pelo naipe.
	func bite(id: String, round_now: int) -> int:
		return CardDB.val(id, "dmg") + (CardDB.val(id, "revenge") if fell else 0) \
			+ (CardDB.val(id, "late") if round_now >= CardDB.LATE else 0) \
			+ (CardDB.val(id, "desperate") if souls <= CardDB.DESPERATE else 0)

	## Perda fora do golpe. Nunca tira a última alma.
	func bleed(n: int) -> int:
		var taken := clampi(n, 0, maxi(souls - 1, 0))
		souls -= taken
		lost += taken
		return taken

	func stake_cost() -> int:
		return STAKE_COST - int(relics.has("luva"))

	func gain_ash(n: int) -> void:
		ash = clampi(ash + n, 0, MAX_ASH)


var fighters: Array[Fighter] = []
var round_n := 1
var midnight := MIDNIGHT
var rng := RandomNumberGenerator.new()


func start(a: Fighter, b: Fighter, seed_value: int) -> void:
	rng.seed = seed_value
	fighters = [a, b]
	for f in fighters:
		if f.relics.has("dado"):
			f.gain_ash(2)
		if f.relics.has("coracao"):
			f.second_wind = HEART_SOULS
		_shuffle(f.draw_pile)
		_refill(f)


func is_over() -> bool:
	return fighters[0].souls <= 0 or fighters[1].souls <= 0


func is_midnight() -> bool:
	return round_n >= midnight


func choice_suit(side: int, choice: Dictionary) -> int:
	var s := CardDB.suit(fighters[side].hand[int(choice["index"])])
	if choice.get("power", false) and fighters[side].power == "pacto":
		return CardDB.counter_of(s)
	return s


## Visão do elfo: paga o custo e revela um naipe que o rival NÃO vai jogar.
func use_sight(side: int, rival_choice: Dictionary) -> int:
	var f := fighters[side]
	if f.power != "olho" or f.ash < f.power_cost:
		return -1
	f.ash -= f.power_cost
	var played := choice_suit(1 - side, rival_choice)
	return (played + rng.randi_range(1, 2)) % 3


## Usa um item do bolso antes de sacar. Devolve o naipe visto no Espelho, ou -1.
func use_item(side: int, id: String, rival_choice: Dictionary) -> int:
	var f := fighters[side]
	if not can_use(side, id):
		return -1
	f.items.erase(id)
	match id:
		"uisque": f.gain_ash(3)
		"agua": f.souls = mini(f.souls + 2, f.max_souls)
		"polvora": f.powder = true
		"sal": f.salt = true
		"espelho": return choice_suit(1 - side, rival_choice)
		"manga":
			f.discard.append_array(f.hand)
			f.hand.clear()
			_refill(f)
	return -1


func can_use(side: int, id: String) -> bool:
	var f := fighters[side]
	if not f.items.has(id):
		return false
	match id:
		"uisque": return f.ash < MAX_ASH
		"agua": return f.souls < f.max_souls
		"polvora": return not f.powder
		"sal": return not f.salt
		_: return true


func resolve(choice_a: Dictionary, choice_b: Dictionary) -> Dictionary:
	var choices: Array[Dictionary] = [choice_a, choice_b]
	var cards: Array[String] = []
	var suits: Array[int] = []
	var stakes: Array[bool] = [false, false]
	var powers: Array[bool] = [false, false]
	var notes: Array[String] = []

	for i in 2:
		var f := fighters[i]
		# Nunca confia no que o jogador diz poder pagar: confere aqui.
		if choices[i].get("power", false) and f.power != "olho" and f.ash >= f.power_cost:
			f.ash -= f.power_cost
			powers[i] = true
		if choices[i].get("stake", false) and f.ash >= f.stake_cost():
			f.ash -= f.stake_cost()
			stakes[i] = true
			notes.append("%s subiu a aposta." % f.name)
		var checked := {"index": choices[i]["index"], "power": powers[i]}
		cards.append(f.hand[int(checked["index"])])
		suits.append(choice_suit(i, checked))
		if powers[i]:
			notes.append("%s usou %s." % [f.name, CharacterDB.POWERS[f.power]["name"]])

	var winner := -1
	var by := "empate"
	if CardDB.beats(suits[0], suits[1]):
		winner = 0
		by = "naipe"
	elif CardDB.beats(suits[1], suits[0]):
		winner = 1
		by = "naipe"
	else:
		var ca := fighters[0].calibre(cards[0], suits[0])
		var cb := fighters[1].calibre(cards[1], suits[1])
		if ca != cb:
			winner = 0 if ca > cb else 1
			by = "calibre"
		elif fighters[0].relics.has("ferradura") != fighters[1].relics.has("ferradura"):
			winner = 0 if fighters[0].relics.has("ferradura") else 1
			by = "calibre"
			notes.append("A Ferradura Torta decidiu o empate.")

	var due: Array[int] = [fighters[0].venom, fighters[1].venom]
	fighters[0].venom = 0
	fighters[1].venom = 0
	var damage := 0
	var lost: Array[int] = [0, 0]
	if winner >= 0:
		damage = _apply_hit(winner, by, cards, stakes, powers, notes)
		lost[1 - winner] += damage
		var stung := fighters[winner].bleed(CardDB.val(cards[1 - winner], "thorn"))
		lost[winner] += stung
		if stung > 0:
			notes.append("%s fere quem venceu." % CardDB.title(cards[1 - winner]))
	if not is_over():
		for i in 2:
			var sick := fighters[i].bleed(due[i])
			lost[i] += sick
			if sick > 0:
				notes.append("O veneno tira %d alma de %s." % [sick, fighters[i].name])

	for i in 2:
		var f := fighters[i]
		f.gain_ash(1)
		f.powder = false
		f.salt = false
		f.fell = winner == 1 - i
		f.history.append(CardDB.suit(cards[i]))
		f.hand.remove_at(int(choices[i]["index"]))
		f.discard.append(cards[i])
		_refill(f)
	round_n += 1

	return {
		"cards": cards, "suits": suits, "winner": winner, "by": by,
		"damage": damage, "lost": lost, "notes": notes, "stakes": stakes, "powers": powers,
	}


func _apply_hit(winner: int, by: String, cards: Array[String], stakes: Array[bool],
		powers: Array[bool], notes: Array[String]) -> int:
	var loser := 1 - winner
	var w := fighters[winner]
	var l := fighters[loser]
	var wc := cards[winner]
	var lc := cards[loser]

	var damage := w.bite(wc, round_n) if by == "naipe" else maxi(CardDB.val(wc, "tie_dmg"), 1)
	damage += int(stakes[0]) + int(stakes[1])
	damage += CardDB.val(lc, "lose_extra")
	if powers[winner] and w.power == "tiro":
		damage += 1
	if w.powder:
		damage += 1
		notes.append("A Pólvora de Osso arranca mais uma alma.")
	if w.relics.has("anel") and not w.ring_used:
		w.ring_used = true
		damage += 1
		notes.append("O Anel da Viúva cobra a primeira alma.")
	if is_midnight() and not l.relics.has("relogio"):
		damage += 1
	damage = mini(damage, MAX_DAMAGE)

	if CardDB.val(wc, "pierce") == 0:
		damage -= CardDB.val(lc, "lose_shield")
		if damage > 0 and l.salt:
			damage -= 2
			notes.append("O Círculo de Sal segura o golpe.")
		if damage > 0 and l.relics.has("dente") and not l.tooth_used:
			l.tooth_used = true
			damage -= 1
			notes.append("O Dente do Enforcado segurou uma alma.")
		if powers[loser] and l.power == "ossos":
			damage = 0
	damage = maxi(damage, 0)
	l.lost += damage
	l.souls = maxi(l.souls - damage, 0)
	if by == "calibre" and w.relics.has("pena"):
		w.gain_ash(2)

	w.gain_ash(CardDB.val(wc, "win_ash"))
	var stolen := mini(CardDB.val(wc, "win_steal"), l.ash)
	l.gain_ash(-stolen)
	w.gain_ash(stolen)
	l.gain_ash(-CardDB.val(wc, "win_burn"))
	l.venom += CardDB.val(wc, "venom")
	w.souls = mini(w.souls + CardDB.val(wc, "win_heal"), w.max_souls)
	l.gain_ash(1 + CardDB.val(lc, "lose_ash"))

	if l.souls == 0 and l.second_wind > 0:
		l.souls = l.second_wind
		l.second_wind = 0
		notes.append("O Coração de Reserva volta a bater!" if l.relics.has("coracao")
			else "%s recarrega o tambor com almas roubadas!" % l.name)
	return damage


func _refill(f: Fighter) -> void:
	while f.hand.size() < HAND_SIZE:
		if f.draw_pile.is_empty():
			if f.discard.is_empty():
				return
			f.draw_pile = f.discard.duplicate()
			f.discard.clear()
			_shuffle(f.draw_pile)
		f.hand.append(f.draw_pile.pop_back())


func _shuffle(pile: Array[String]) -> void:
	for i in range(pile.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := pile[i]
		pile[i] = pile[j]
		pile[j] = tmp


# --- Guardar e retomar ---

func to_dict() -> Dictionary:
	return {"a": SaveGame.pack(fighters[0]), "b": SaveGame.pack(fighters[1]),
		"round": round_n, "midnight": midnight, "dice": rng.state}


static func from_dict(data: Dictionary) -> Duel:
	var d := Duel.new()
	for key: String in ["a", "b"]:
		var f := Fighter.new()
		SaveGame.unpack(f, data[key])
		d.fighters.append(f)
	d.round_n = data["round"]
	d.midnight = data["midnight"]
	d.rng.state = data["dice"]
	return d
