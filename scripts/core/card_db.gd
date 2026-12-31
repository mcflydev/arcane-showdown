class_name CardDB
## Naipes e cartas. Cada naipe vence o seguinte: Chumbo > Praga > Sudário > Chumbo.

const CHUMBO := 0
const PRAGA := 1
const SUDARIO := 2
const SUIT_NAMES: Array[String] = ["Chumbo", "Praga", "Sudário"]

## cal = calibre (desempata naipes iguais) | dmg = almas arrancadas ao vencer pelo naipe
## win_ash / win_steal / win_heal = efeitos ao vencer
## lose_ash / lose_shield / lose_extra = efeitos ao perder
## win_burn: Cinzas que o rival perde | venom: almas que o veneno tira na rodada seguinte
## tie_dmg: almas arrancadas ao vencer pelo calibre | pierce: ignora toda defesa
## thorn: almas que o vencedor perde (veneno e espinho nunca tiram a última)
## revenge / late / desperate: almas a mais depois de perder, da rodada LATE em diante, com poucas almas
const LATE := 5
const DESPERATE := 2
const CARDS := {
	"revolver": {"name": "Revólver Enferrujado", "suit": 0, "cal": 2, "dmg": 1},
	"prata": {"name": "Bala de Prata", "suit": 0, "cal": 4, "dmg": 1},
	"espingarda": {"name": "Espingarda do Coveiro", "suit": 0, "cal": 1, "dmg": 2},
	"costas": {"name": "Tiro pelas Costas", "suit": 0, "cal": 3, "dmg": 1, "win_steal": 2, "reward": true},
	"rifle": {"name": "Rifle do Carrasco", "suit": 0, "cal": 5, "dmg": 1, "win_ash": 1, "reward": true, "heavy": true},
	"ultima": {"name": "Última Bala", "suit": 0, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true, "heavy": true},
	"gatling": {"name": "Metralhadora de Ossos", "suit": 0, "cal": 3, "dmg": 1, "tie_dmg": 2, "reward": true},
	"dinamite": {"name": "Dinamite do Mineiro", "suit": 0, "cal": 1, "dmg": 2, "win_burn": 3, "reward": true},
	"prego": {"name": "Prego de Caixão", "suit": 0, "cal": 2, "dmg": 2, "pierce": 1, "reward": true, "heavy": true},
	"espora": {"name": "Espora Vingativa", "suit": 0, "cal": 3, "dmg": 1, "revenge": 1, "reward": true},

	"olhado": {"name": "Mau-Olhado", "suit": 1, "cal": 2, "dmg": 1},
	"febre": {"name": "Febre do Deserto", "suit": 1, "cal": 4, "dmg": 1},
	"sangue": {"name": "Nome Escrito em Sangue", "suit": 1, "cal": 1, "dmg": 2},
	"sanguessuga": {"name": "Sanguessuga de Almas", "suit": 1, "cal": 2, "dmg": 1, "win_heal": 1, "reward": true, "heavy": true},
	"coro": {"name": "Coro dos Enforcados", "suit": 1, "cal": 5, "dmg": 1, "lose_ash": 1, "reward": true},
	"contrato": {"name": "Contrato do Diabo", "suit": 1, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true, "heavy": true},
	"cascavel": {"name": "Beijo da Cascavel", "suit": 1, "cal": 2, "dmg": 1, "venom": 1, "reward": true, "heavy": true},
	"boneca": {"name": "Boneca de Agulhas", "suit": 1, "cal": 1, "dmg": 2, "thorn": 1, "reward": true, "heavy": true},
	"corvo": {"name": "Corvo Carteiro", "suit": 1, "cal": 4, "dmg": 1, "win_steal": 1, "reward": true},
	"caldeirao": {"name": "Caldeirão da Bruxa", "suit": 1, "cal": 3, "dmg": 1, "desperate": 2, "reward": true},

	"poncho": {"name": "Poncho do Defunto", "suit": 2, "cal": 2, "dmg": 1},
	"caixao": {"name": "Caixão de Ferro", "suit": 2, "cal": 4, "dmg": 1},
	"viuva": {"name": "Abraço da Viúva", "suit": 2, "cal": 1, "dmg": 2},
	"veu": {"name": "Véu de Cinzas", "suit": 2, "cal": 3, "dmg": 1, "win_ash": 2, "lose_ash": 1, "reward": true},
	"rosario": {"name": "Rosário de Dentes", "suit": 2, "cal": 3, "dmg": 1, "lose_shield": 1, "reward": true},
	"cova": {"name": "Cova Aberta", "suit": 2, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true, "heavy": true},
	"coroa": {"name": "Coroa de Espinhos", "suit": 2, "cal": 3, "dmg": 1, "thorn": 1, "reward": true},
	"ampulheta": {"name": "Ampulheta de Pó", "suit": 2, "cal": 2, "dmg": 1, "late": 1, "reward": true},
	"mariposa": {"name": "Mariposa do Luto", "suit": 2, "cal": 3, "dmg": 1, "lose_ash": 3, "reward": true},
	"corrente": {"name": "Corrente do Purgatório", "suit": 2, "cal": 4, "dmg": 1, "win_burn": 2, "reward": true},
}

const STARTER: Array[String] = [
	"revolver", "prata", "espingarda",
	"olhado", "febre", "sangue",
	"poncho", "caixao", "viuva",
]


static func suit_color(suit: int) -> Color:
	match suit:
		CHUMBO: return Color("e8a83c")
		PRAGA: return Color("e2496a")
		_: return Color("9a7bf2")


## Carta forjada leva "+" no fim do nome interno e tem 1 de calibre a mais.
static func val(id: String, key: String) -> int:
	var card: Dictionary = CARDS[base(id)]
	return int(card.get(key, 0)) + int(key == "cal" and is_forged(id))


static func base(id: String) -> String:
	return id.trim_suffix("+")


static func is_forged(id: String) -> bool:
	return id.ends_with("+")


static func forged(id: String) -> String:
	return base(id) + "+"


static func suit(id: String) -> int:
	return val(id, "suit")


static func title(id: String) -> String:
	return str(CARDS[base(id)]["name"]) + (" +" if is_forged(id) else "")


static func beats(a: int, b: int) -> bool:
	return (a + 1) % 3 == b


## O naipe que vence o naipe informado.
static func counter_of(s: int) -> int:
	return (s + 2) % 3


static func text(id: String) -> String:
	var parts: Array[String] = []
	if val(id, "win_ash") > 0:
		parts.append("Vitória: +%d Cinza%s" % [val(id, "win_ash"), "s" if val(id, "win_ash") > 1 else ""])
	if val(id, "win_steal") > 0:
		parts.append("Vitória: rouba %d Cinza%s" % [val(id, "win_steal"), "s" if val(id, "win_steal") > 1 else ""])
	if val(id, "win_heal") > 0:
		parts.append("Vitória: recupera %d alma" % val(id, "win_heal"))
	if val(id, "lose_ash") > 0:
		parts.append("Derrota: +%d Cinza%s" % [val(id, "lose_ash"), "s" if val(id, "lose_ash") > 1 else ""])
	if val(id, "lose_shield") > 0:
		parts.append("Derrota: perde %d alma a menos" % val(id, "lose_shield"))
	if val(id, "lose_extra") > 0:
		parts.append("Derrota: perde %d alma a mais" % val(id, "lose_extra"))
	for s: Array in [["win_burn", "Vitória: queima %d Cinzas do rival"], ["venom", "Vitória: veneno tira mais %d alma na próxima rodada"],
			["tie_dmg", "Mesmo naipe: arranca %d almas"], ["thorn", "Derrota: quem venceu perde %d alma"],
			["revenge", "Perdeu a rodada anterior: arranca +%d"], ["late", "Da rodada 5 em diante: arranca +%d"],
			["desperate", "Com 2 almas ou menos: arranca +%d"]]:
		if val(id, s[0]) > 0:
			parts.append(s[1] % val(id, s[0]))
	if val(id, "pierce") > 0:
		parts.append("Nada segura este golpe")
	return "\n".join(parts)


static func reward_pool() -> Array[String]:
	var out: Array[String] = []
	for id: String in CARDS:
		if CARDS[id].has("reward"):
			out.append(id)
	return out


# --- Montar o baralho ---

const DECK_SIZE := 10
const MAX_COPIES := 2
const MIN_SUIT := 2
const MAX_WEIGHT := 16
## Cartas especiais que já vêm na coleção. As outras entram quando o jogador as ganha ou compra.
const GIFTS: Array[String] = ["costas", "gatling", "coro", "corvo", "veu", "mariposa"]


## Quanto a carta pesa no baralho: 1 as comuns, 2 as especiais, 3 as mais fortes.
static func weight(id: String) -> int:
	if not CARDS[base(id)].has("reward"):
		return 1
	return 3 if CARDS[base(id)].has("heavy") else 2


static func deck_weight(deck: Array[String]) -> int:
	var sum := 0
	for id in deck:
		sum += weight(id)
	return sum


## Por que a carta não entra no baralho agora ("" se entra).
static func refuse(deck: Array[String], id: String) -> String:
	if deck.size() >= DECK_SIZE:
		return "O baralho já tem %d cartas. Tire uma antes." % DECK_SIZE
	if deck.count(id) >= MAX_COPIES:
		return "Só cabem %d cópias da mesma carta." % MAX_COPIES
	if deck_weight(deck) + weight(id) > MAX_WEIGHT:
		return "Pesado demais: o limite é %d." % MAX_WEIGHT
	return ""


## O que falta para o baralho valer ("" se está pronto).
static func deck_problem(deck: Array[String]) -> String:
	for id in deck:
		if not CARDS.has(id) or deck.count(id) > MAX_COPIES:
			return "Só cabem %d cópias da mesma carta." % MAX_COPIES
	if deck.size() != DECK_SIZE:
		return "Faltam %d cartas." % (DECK_SIZE - deck.size()) if DECK_SIZE - deck.size() > 1 else "Falta 1 carta."
	if deck_weight(deck) > MAX_WEIGHT:
		return "Pesado demais: o limite é %d." % MAX_WEIGHT
	for s in 3:
		if deck.filter(func(id: String) -> bool: return suit(id) == s).size() < MIN_SUIT:
			return "Leve pelo menos %d cartas de %s." % [MIN_SUIT, SUIT_NAMES[s]]
	return ""
