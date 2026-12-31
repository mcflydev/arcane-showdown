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
		"story": "Matou o próprio irmão por uma recompensa que nunca foi paga. Na manhã seguinte, a bala estava de volta no tambor, ainda quente. Ela sussurra com a voz dele e só cala quando Silas mata de novo.",
		"ending": "Silas abre o tambor do Barão e conta as caveiras até achar a do irmão. Pede uma coisa só ao céu vazio: que ele descanse. A voz na bala se cala pela primeira vez em dez anos.\n\nEntão Silas percebe que continua sentado, na cadeira do Barão. As cartas já estão nas mãos dele. Lá fora, alguém bate à porta."},
	"elfo": {"name": "Vaelith", "title": "A Elfa Corrompida", "power": "olho", "extra": "olhado",
		"story": "A última de uma floresta que virou dormente de ferrovia. Os trilhos levavam pás até o corpo de Deus. As raízes mortas ainda crescem por trás dos olhos dela, e enxergam o que os vivos escondem.",
		"ending": "Vaelith enfia a mão no peito do Barão e tira de lá uma semente. Planta-a na ferida, bem onde ficava o coração de Deus, e rega com todas as almas da casa.\n\nAo amanhecer há um amanhecer, o primeiro em anos. A luz passa entre galhos do tamanho de montanhas. A floresta voltou. Tem dentes, e lembra o nome de cada lenhador."},
	"esqueleto": {"name": "Sete Covas", "title": "O Esqueleto", "power": "ossos", "extra": "poncho",
		"story": "Foi enterrado sete vezes em Santa Agonia, e sete vezes a terra o devolveu. O chão daqui não aceita quem já foi roubado. Alguém tirou a alma dele antes da primeira cova.",
		"ending": "A alma dele era a primeira bala do Barão, a mais gasta de todas. Sete Covas a encaixa entre as costelas. Ela não serve mais.\n\nEle ri, e o riso desce pela terra. Um a um, os mortos de Santa Agonia se levantam para ouvir a piada. Desta vez é a cidade que vai ser enterrada, e ele faz questão de segurar a pá."},
	"bruxo": {"name": "Mordecai Vell", "title": "O Bruxo", "power": "pacto", "extra": "febre",
		"story": "Vendeu a mesma alma a três demônios. Quando Deus morreu, não sobrou juiz para desfazer o negócio, e os três vieram cobrar juntos. Mordecai só precisa de um trono mais alto que o deles.",
		"ending": "Mordecai lê o contrato do Barão, acha graça da letra miúda e troca um nome pelo outro. O céu vazio aceita a assinatura.\n\nOs três demônios chegam para cobrar e encontram um deus sentado à mesa, embaralhando. Ele aponta as cadeiras. Eles se ajoelham. Ninguém jamais rezou com tanto medo."},
}

const ENEMIES := {
	"coveiro": {"name": "Coveiro Cego", "tier": "duelo", "souls": 3, "power": "", "skill": 0.2,
		"deck": ["poncho", "caixao"], "hint": "Prefere Sudário.",
		"line": "Cavei a cova de Deus. A sua eu faço antes do jantar."},
	"bandoleiro": {"name": "Bandoleiro Possuído", "tier": "duelo", "souls": 3, "power": "", "skill": 0.3,
		"deck": ["revolver", "costas"], "hint": "Prefere Chumbo.",
		"line": "Bebi do sangue Dele. Agora somos quatro aqui dentro, e todos têm sede."},
	"viuva": {"name": "Viúva da Forca", "tier": "duelo", "souls": 3, "power": "", "skill": 0.4,
		"deck": ["olhado", "sanguessuga"], "hint": "Prefere Praga e recupera almas.",
		"line": "Sete maridos, sete cordas. Você tem um pescoço bonito."},
	"oco": {"name": "Elfo Oco", "tier": "duelo", "souls": 3, "power": "ossos", "skill": 0.4,
		"deck": ["coro", "mariposa"], "hint": "Pode anular uma derrota.",
		"line": "Tiraram tudo de mim. O vento entrou e aprendeu a atirar."},
	"xerife": {"name": "Xerife Sem Rosto", "tier": "elite", "souls": 4, "power": "tiro", "skill": 0.6,
		"deck": ["rifle", "ultima", "prego"], "hint": "Prefere Chumbo e atira para matar.",
		"line": "A lei morreu com Ele. Eu só visto a pele dela."},
	"madre": {"name": "Madre Carniça", "tier": "elite", "souls": 4, "power": "pacto", "skill": 0.6,
		"deck": ["sanguessuga", "contrato", "boneca"], "hint": "Troca naipes em segredo.",
		"line": "Isto é o corpo Dele, criança. Abra a boca. Ainda está fresco."},
	"carrasco": {"name": "Carrasco de Cal", "tier": "elite", "souls": 4, "power": "ossos", "skill": 0.6,
		"deck": ["rosario", "cova", "coroa"], "hint": "Prefere Sudário e resiste à derrota.",
		"line": "Eu conto até três. Ninguém nunca ouviu o três."},
	"barao": {"name": "Barão Asmodeu", "tier": "chefe", "souls": 5, "power": "tiro", "skill": 0.9,
		"deck": ["contrato", "veu", "rifle", "cascavel"], "second_wind": 2, "hint": "Recarrega o tambor uma vez.",
		"line": "Deus também se sentou nessa cadeira. Ainda guardo a bala."},
}

const RELICS := {
	"dado": {"name": "Dado de Osso", "price": 13, "text": "Comece cada duelo com +2 Cinzas."},
	"ferradura": {"name": "Ferradura Torta", "price": 12, "text": "Você vence empates de mesmo naipe e calibre."},
	"frasco": {"name": "Frasco de Lágrimas", "price": 13, "text": "Recupera 1 alma a mais depois de cada duelo."},
	"dente": {"name": "Dente do Enforcado", "price": 15, "text": "Na primeira perda de cada duelo, perde 1 alma a menos."},
	"estrela": {"name": "Estrela do Xerife Morto", "price": 11, "text": "Suas cartas de Chumbo têm +1 de calibre."},
	"vela": {"name": "Vela Negra", "price": 11, "text": "Suas cartas de Praga têm +1 de calibre."},
	"mortalha": {"name": "Mortalha Santa", "price": 11, "text": "Suas cartas de Sudário têm +1 de calibre."},
	"luva": {"name": "Luva do Trapaceiro", "price": 12, "text": "Subir a Aposta custa 1 Cinza a menos."},
	"relogio": {"name": "Relógio Parado", "price": 9, "text": "A meia-noite não aumenta as almas que você perde."},
	"pena": {"name": "Pena de Corvo", "price": 11, "text": "Vencer pelo calibre rende +2 Cinzas."},
	"anel": {"name": "Anel da Viúva", "price": 16, "text": "Sua primeira vitória em cada duelo arranca 1 alma a mais."},
	"chave": {"name": "Chave do Ossuário", "price": 8, "text": "Tudo na carroça do vendedor custa 2 óbolos a menos."},
	"bolsa": {"name": "Bolsa de Pele", "price": 10, "text": "Ganha 3 óbolos a mais em cada vitória."},
	"coracao": {"name": "Coração de Reserva", "price": 17, "text": "Uma única vez, volte da morte com 2 almas."},
}

## Itens de uma vez só. Ficam no bolso e são usados durante o duelo.
const ITEMS := {
	"uisque": {"name": "Uísque de Defunto", "price": 4, "text": "Ganha 3 Cinzas na hora."},
	"agua": {"name": "Água Benta Vencida", "price": 6, "text": "Recupera 2 almas na hora."},
	"polvora": {"name": "Pólvora de Osso", "price": 5, "text": "Se vencer esta rodada, arranca 1 alma a mais."},
	"sal": {"name": "Círculo de Sal", "price": 5, "text": "Se perder esta rodada, perde 2 almas a menos."},
	"espelho": {"name": "Espelho Rachado", "price": 6, "text": "Mostra o naipe que o rival vai jogar nesta rodada."},
	"manga": {"name": "Carta na Manga", "price": 3, "text": "Troca a sua mão inteira por cartas novas."},
}

## Dificuldades que se somam: jogar no terceiro pecado liga os três primeiros.
const SINS: Array[Dictionary] = [
	{"name": "Gula", "text": "Descanso e vitória devolvem 1 alma a menos."},
	{"name": "Avareza", "text": "O vendedor cobra 2 óbolos a mais por tudo."},
	{"name": "Inveja", "text": "Os rivais começam com +2 Cinzas."},
	{"name": "Preguiça", "text": "A meia-noite chega duas rodadas antes."},
	{"name": "Ira", "text": "Rivais de elite têm 1 alma a mais."},
	{"name": "Luxúria", "text": "Você começa a jornada com 1 alma a menos."},
	{"name": "Soberba", "text": "O Barão recarrega com 1 alma a mais."},
]

## Páginas da Gazeta, na abertura. Na história, o duelo se chama Ritual.
const INTRO: Array[Dictionary] = [
	{"head": "Deus morreu", "text": "Foi no verão de 1871. O corpo caiu no deserto, e a queda durou sete dias.\n\nNinguém rezou. Vieram com pás. Dos ossos Dele tiraram o Chumbo. Do sangue, uma Praga que obedece a quem souber chamá-la. Da pele, um Sudário que nem a morte atravessa.\n\nEm volta da ferida cresceu uma cidade. Chama-se Santa Agonia, e o chão dela ainda está morno."},
	{"head": "O trono vazio", "text": "Desde então o sol não nasce, porque não há mais quem mande nele. O trono lá em cima está vazio, e o Barão Asmodeu pretende ocupá-lo.\n\nUm deus se faz com almas. As que se entregam não servem: ele precisa das que lutaram até o fim. Por isso comprou a igreja, a mina e o cemitério, e pôs uma mesa de jogo em cima do lugar onde batia o coração."},
	{"head": "O Ritual", "text": "Quem entra em Santa Agonia tem a alma partida em seis e trancada no tambor de um revólver. À meia-noite, dois se sentam e sacam uma carta. Quem perde a última alma vira bala na arma do Barão.\n\nSão sete noites até a mesa dele. Dizem que quem o vencer poderá fazer um pedido ao céu sem dono.\n\nSeu nome já está na lista de hoje. A letra é sua."},
]

## Uma frase para cada noite do caminho.
const NIGHTS: Array[Dictionary] = [
	{"name": "Primeira noite", "text": "O chão está morno. Ninguém na rua comenta."},
	{"name": "Segunda noite", "text": "Os sinos tocam. Vêm de baixo da terra."},
	{"name": "Terceira noite", "text": "As casas vazias acendem a luz quando você passa."},
	{"name": "Quarta noite", "text": "Alguém gravou seu nome numa lápide. Falta só a data."},
	{"name": "Quinta noite", "text": "A lua chegou mais perto. Ela está olhando."},
	{"name": "Sexta noite", "text": "Não há mais cavalos na cidade. Há marcas de dentes."},
	{"name": "Última noite", "text": "O chão começou a pulsar. Alguma coisa quer acordar."},
]

const DEFEAT := "A última caveira se apaga. Não dói. Você só vai encolhendo, até caber num tambor de revólver.\n\nO Barão ergue você contra a luz da vela, sopra a poeira e fecha o tambor. O trono está uma bala mais perto.\n\nLá fora, na estrada, alguém acaba de ler o próprio nome numa lista. A letra é dele."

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
