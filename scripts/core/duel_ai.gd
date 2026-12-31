class_name DuelAI
## Adversário honesto: só usa informação pública (naipes na mão do rival, cinzas,
## almas e histórico). Aprende os hábitos do jogador; repetir naipe é perigoso.


static func choose(d: Duel, side: int, skill: float, rng: RandomNumberGenerator,
		not_suit := -1) -> Dictionary:
	var me := d.fighters[side]
	var foe := d.fighters[1 - side]
	var odds := _predict(foe, skill, not_suit)

	var best := {}
	var best_score := -INF
	var can_pact := me.power == "pacto" and me.ash >= me.power_cost
	for i in me.hand.size():
		for pact: bool in ([false, true] if can_pact else [false]):
			var ev := _value(me, foe, me.hand[i], pact, odds, d.round_n)
			# Ruído impede que o jogador decore a resposta "certa" da máquina.
			var noise := rng.randf_range(-1.0, 1.0) * lerpf(1.6, 0.7, skill)
			var score := ev + noise - (0.45 if pact else 0.0)
			if score > best_score:
				best_score = score
				best = {"index": i, "power": pact, "stake": false, "ev": ev}

	var ev: float = best["ev"]
	var ash := me.ash - (me.power_cost if best["power"] else 0)
	if me.power == "tiro" and ash >= me.power_cost and ev > 0.0 and rng.randf() < 0.6:
		best["power"] = true
		ash -= me.power_cost
	elif me.power == "ossos" and ash >= me.power_cost and (ev < 0.1 or me.souls <= 2) \
			and rng.randf() < 0.7:
		best["power"] = true
		ash -= me.power_cost
	if ash >= me.stake_cost() and ev > 0.25 and rng.randf() < 0.2 + 0.35 * skill:
		best["stake"] = true
	best.erase("ev")
	return best


static func _predict(foe: Duel.Fighter, skill: float, not_suit: int) -> Array[float]:
	var counts := foe.hand_suits()
	var recent := foe.history.slice(-6)
	var odds: Array[float] = [0.0, 0.0, 0.0]
	var total := 0.0
	for s in 3:
		if s == not_suit:
			continue
		var habit := 0.33
		if recent.size() >= 2:
			habit = float(recent.count(s)) / recent.size()
		odds[s] = counts[s] * (0.6 + habit * skill)
		total += odds[s]
	if total <= 0.0:
		return [1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0]
	for s in 3:
		odds[s] /= total
	return odds


static func _value(me: Duel.Fighter, foe: Duel.Fighter, id: String, pact: bool,
		odds: Array[float], round_now: int) -> float:
	var suit := CardDB.suit(id)
	if pact:
		suit = CardDB.counter_of(suit)
	var out := 0.0
	for s in 3:
		if CardDB.beats(suit, s):
			var dmg := me.bite(id, round_now)
			out += odds[s] * (dmg + (1.5 if dmg >= foe.souls else 0.0)
				+ 0.7 * CardDB.val(id, "venom") + 0.12 * CardDB.val(id, "win_burn"))
		elif CardDB.beats(s, suit):
			var hurt := 1.3 + CardDB.val(id, "lose_extra") - CardDB.val(id, "lose_shield") - 0.8 * CardDB.val(id, "thorn")
			out -= odds[s] * (hurt + (1.0 if me.souls <= 1 else 0.0))
		else:
			out += odds[s] * clampf((me.calibre(id, suit) - 2.5) * 0.4, -0.8, 0.8) + (0.4 if CardDB.val(id, "tie_dmg") > 1 else 0.0)
	return out
