class_name CardDB
## Naipes e cartas. Cada naipe vence o seguinte: Chumbo > Praga > Sudário > Chumbo.

const CHUMBO := 0
const PRAGA := 1
const SUDARIO := 2
const SUIT_NAMES: Array[String] = ["Chumbo", "Praga", "Sudário"]

## cal = calibre (desempata naipes iguais) | dmg = almas arrancadas ao vencer pelo naipe
## win_ash / win_steal / win_heal = efeitos ao vencer
## lose_ash / lose_shield / lose_extra = efeitos ao perder
const CARDS := {
	"revolver": {"name": "Revólver Enferrujado", "suit": 0, "cal": 2, "dmg": 1},
	"prata": {"name": "Bala de Prata", "suit": 0, "cal": 4, "dmg": 1},
	"espingarda": {"name": "Espingarda do Coveiro", "suit": 0, "cal": 1, "dmg": 2},
	"costas": {"name": "Tiro pelas Costas", "suit": 0, "cal": 3, "dmg": 1, "win_steal": 2, "reward": true},
	"rifle": {"name": "Rifle do Carrasco", "suit": 0, "cal": 5, "dmg": 1, "win_ash": 1, "reward": true},
	"ultima": {"name": "Última Bala", "suit": 0, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true},

	"olhado": {"name": "Mau-Olhado", "suit": 1, "cal": 2, "dmg": 1},
	"febre": {"name": "Febre do Deserto", "suit": 1, "cal": 4, "dmg": 1},
	"sangue": {"name": "Nome Escrito em Sangue", "suit": 1, "cal": 1, "dmg": 2},
	"sanguessuga": {"name": "Sanguessuga de Almas", "suit": 1, "cal": 2, "dmg": 1, "win_heal": 1, "reward": true},
	"coro": {"name": "Coro dos Enforcados", "suit": 1, "cal": 5, "dmg": 1, "lose_ash": 1, "reward": true},
	"contrato": {"name": "Contrato do Diabo", "suit": 1, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true},

	"poncho": {"name": "Poncho do Defunto", "suit": 2, "cal": 2, "dmg": 1},
	"caixao": {"name": "Caixão de Ferro", "suit": 2, "cal": 4, "dmg": 1},
	"viuva": {"name": "Abraço da Viúva", "suit": 2, "cal": 1, "dmg": 2},
	"veu": {"name": "Véu de Cinzas", "suit": 2, "cal": 3, "dmg": 1, "win_ash": 2, "lose_ash": 1, "reward": true},
	"rosario": {"name": "Rosário de Dentes", "suit": 2, "cal": 3, "dmg": 1, "lose_shield": 1, "reward": true},
	"cova": {"name": "Cova Aberta", "suit": 2, "cal": 1, "dmg": 3, "lose_extra": 1, "reward": true},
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
		parts.append("Vitória: rouba %d Cinzas" % val(id, "win_steal"))
	if val(id, "win_heal") > 0:
		parts.append("Vitória: recupera %d alma" % val(id, "win_heal"))
	if val(id, "lose_ash") > 0:
		parts.append("Derrota: +%d Cinza" % val(id, "lose_ash"))
	if val(id, "lose_shield") > 0:
		parts.append("Derrota: perde %d alma a menos" % val(id, "lose_shield"))
	if val(id, "lose_extra") > 0:
		parts.append("Derrota: perde %d alma a mais" % val(id, "lose_extra"))
	return "\n".join(parts)


static func reward_pool() -> Array[String]:
	var out: Array[String] = []
	for id: String in CARDS:
		if CARDS[id].has("reward"):
			out.append(id)
	return out
