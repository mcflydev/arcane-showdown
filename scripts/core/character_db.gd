class_name CharacterDB
## Personagens, habilidades, inimigos, relíquias e textos da história.

const POWERS := {
	"tiro": {"name": "Gatilho Maldito", "cost": 2,
		"text": "Se vencer esta rodada, arranca 1 alma a mais."},
	"olho": {"name": "Olho da Mata Morta", "cost": 3,
		"text": "Revela um naipe que o rival NÃO vai jogar nesta rodada."},
	"ossos": {"name": "Recusa do Túmulo", "cost": 4,
		"text": "Se perder esta rodada, não perde nenhuma alma."},
	"pacto": {"name": "Pacto Torto", "cost": 3,
		"text": "Sua carta vira, em segredo, o naipe que a venceria."},
}

const HEROES := {
	"pistoleiro": {"name": "Silas Corvo", "title": "O Pistoleiro", "power": "tiro", "extra": "revolver",
		"story": "Matou o próprio irmão por uma recompensa que nunca foi paga. A bala voltou para o tambor sozinha.",
		"ending": "Silas gira o tambor do Barão e reconhece uma das caveiras: a do irmão. Ele a liberta. As outras, guarda no bolso. Alguém precisa ser o próximo dono da mesa."},
	"elfo": {"name": "Vaelith", "title": "A Elfa Corrompida", "power": "olho", "extra": "olhado",
		"story": "A última de uma floresta que virou dormente de ferrovia. As raízes mortas ainda sussurram por trás dos olhos dela.",
		"ending": "Vaelith planta o coração do Barão no meio da rua. Ao amanhecer nasce uma árvore. Ela tem dentes. A floresta está voltando, e está com fome."},
	"esqueleto": {"name": "Sete Covas", "title": "O Esqueleto", "power": "ossos", "extra": "poncho",
		"story": "Foi enterrado sete vezes. Na oitava, o coveiro só deixou a pá e pediu desculpas.",
		"ending": "Sete Covas recebe a própria alma de volta e a encaixa entre as costelas. Ela não serve mais. Ele ri pela primeira vez em cem anos, e a cidade inteira escuta."},
	"bruxo": {"name": "Mordecai Vell", "title": "O Bruxo", "power": "pacto", "extra": "febre",
		"story": "Vendeu a mesma alma a três demônios diferentes. Esta noite, os três vieram cobrar.",
		"ending": "Mordecai lê o contrato do Barão, risca um nome e assina outro. O Inferno muda de dono sem fazer barulho. A primeira ordem dele: abrir as portas."},
}

const ENEMIES := {
	"coveiro": {"name": "Coveiro Cego", "tier": "duelo", "souls": 3, "power": "", "skill": 0.2,
		"deck": ["poncho", "caixao"], "hint": "Prefere Sudário.",
		"line": "Não preciso te ver. Só preciso da sua altura."},
	"bandoleiro": {"name": "Bandoleiro Possuído", "tier": "duelo", "souls": 3, "power": "", "skill": 0.3,
		"deck": ["revolver", "costas"], "hint": "Prefere Chumbo.",
		"line": "Tem quatro vozes na minha cabeça. Todas querem o seu cavalo."},
	"viuva": {"name": "Viúva da Forca", "tier": "duelo", "souls": 3, "power": "", "skill": 0.4,
		"deck": ["olhado", "sanguessuga"], "hint": "Prefere Praga e recupera almas.",
		"line": "Meu marido também jurou que venceria."},
	"oco": {"name": "Elfo Oco", "tier": "duelo", "souls": 3, "power": "ossos", "skill": 0.4,
		"deck": ["coro"], "hint": "Pode anular uma derrota.",
		"line": "Aqui dentro só mora vento. E ele aprendeu a atirar."},
	"xerife": {"name": "Xerife Sem Rosto", "tier": "elite", "souls": 4, "power": "tiro", "skill": 0.6,
		"deck": ["rifle", "ultima"], "hint": "Prefere Chumbo e atira para matar.",
		"line": "A lei morreu. Eu só visto a pele dela."},
	"madre": {"name": "Madre Carniça", "tier": "elite", "souls": 4, "power": "pacto", "skill": 0.6,
		"deck": ["sanguessuga", "contrato"], "hint": "Troca naipes em segredo.",
		"line": "Ajoelhe-se, criança. Facilita o corte."},
	"carrasco": {"name": "Carrasco de Cal", "tier": "elite", "souls": 4, "power": "ossos", "skill": 0.6,
		"deck": ["rosario", "cova"], "hint": "Prefere Sudário e resiste à derrota.",
		"line": "Eu conto até três. Ninguém nunca ouviu o três."},
	"barao": {"name": "Barão Asmodeu", "tier": "chefe", "souls": 5, "power": "tiro", "skill": 0.9,
		"deck": ["contrato", "veu", "rifle"], "second_wind": 2, "hint": "Recarrega o tambor uma vez.",
		"line": "Você chegou longe. Pena que a casa nunca perde."},
}

const RELICS := {
	"dado": {"name": "Dado de Osso", "text": "Comece cada duelo com +2 Cinzas."},
	"ferradura": {"name": "Ferradura Torta", "text": "Você vence empates de mesmo naipe e calibre."},
	"frasco": {"name": "Frasco de Lágrimas", "text": "Recupera 1 alma a mais depois de cada duelo."},
	"dente": {"name": "Dente do Enforcado", "text": "Na primeira perda de cada duelo, perde 1 alma a menos."},
	"estrela": {"name": "Estrela do Xerife Morto", "text": "Suas cartas de Chumbo têm +1 de calibre."},
	"vela": {"name": "Vela Negra", "text": "Suas cartas de Praga têm +1 de calibre."},
	"mortalha": {"name": "Mortalha Santa", "text": "Suas cartas de Sudário têm +1 de calibre."},
}

const INTRO := "Deus morreu no verão de 1871, e ninguém apareceu para o enterro.\n\nDesde então o sol não nasce em Última Graça. O Barão Asmodeu comprou a cidade, as minas e os mortos, e montou uma mesa no fim da rua principal.\n\nToda meia-noite ele abre o Arcane Showdown. Cada duelista aposta o que lhe resta: seis almas, presas no tambor de um revólver. Quem vencer o Barão leva todas as almas que ele já tomou.\n\nQuem perder vira munição."

const DEFEAT := "A última caveira se apaga. O Barão recolhe o tambor, sopra a poeira e guarda você junto dos outros.\n\nLá fora, mais um forasteiro chega à cidade."


static func hero_fighter(id: String, souls: int, deck: Array[String], relics: Array[String]) -> Duel.Fighter:
	var f := Duel.Fighter.new()
	f.name = HEROES[id]["name"]
	f.power = HEROES[id]["power"]
	f.power_cost = POWERS[f.power]["cost"]
	f.souls = souls
	f.draw_pile = deck.duplicate()
	f.relics = relics.duplicate()
	return f


static func hero_deck(id: String) -> Array[String]:
	var deck := CardDB.STARTER.duplicate()
	deck.append(str(HEROES[id]["extra"]))
	return deck


static func enemy_fighter(id: String) -> Duel.Fighter:
	var e: Dictionary = ENEMIES[id]
	var f := Duel.Fighter.new()
	f.name = e["name"]
	f.power = e["power"]
	if f.power != "":
		f.power_cost = POWERS[f.power]["cost"]
	f.souls = e["souls"]
	f.max_souls = e["souls"]
	f.second_wind = int(e.get("second_wind", 0))
	f.draw_pile = CardDB.STARTER.duplicate()
	for card: String in e["deck"]:
		f.draw_pile.append(card)
	return f
