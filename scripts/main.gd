extends Control
## Navegação entre telas: menu, história, personagens, caminho, duelos e finais.

const KIND_NAMES := {
	"duelo": "Duelo", "elite": "Duelo de elite", "chefe": "O dono da mesa",
	"fogueira": "Fogueira", "mercador": "Vendedor de Almas",
}

var run: RunState
var screen: Control


func _ready() -> void:
	theme = UIKit.make_theme()
	Settings.load_file()
	add_child(Sfx.new())
	add_child(Backdrop.new())
	show_menu()


# --- Telas ---

func show_menu() -> void:
	Sfx.music("town")
	var box := _page(26)
	box.add_child(UIKit.label("ARCANE SHOWDOWN", 116))
	box.add_child(UIKit.label("Seis almas no tambor. Uma mesa no fim da rua.", 32, UIKit.BLOOD.lightened(0.25)))
	box.add_child(_gap(30))
	var first := UIKit.button("Nova jornada", show_intro)
	box.add_child(first)
	box.add_child(UIKit.button("Como jogar", show_rules))
	var row := _row(box)
	row.add_child(UIKit.button("Volume: %d%%" % roundi(Settings.volume * 100), _cycle_volume, 240))
	row.add_child(UIKit.button("Tremor: %s" % ("ligado" if Settings.shake else "desligado"), _toggle_shake, 300))
	box.add_child(UIKit.button("Sair", func() -> void: get_tree().quit()))
	first.grab_focus()


func _cycle_volume() -> void:
	var steps: Array[float] = [1.0, 0.8, 0.5, 0.25, 0.0]
	var at := 0
	for i in steps.size():
		if is_equal_approx(steps[i], Settings.volume):
			at = i
	Settings.volume = steps[(at + 1) % steps.size()]
	Settings.save_file()
	show_menu()


func _toggle_shake() -> void:
	Settings.shake = not Settings.shake
	Settings.save_file()
	show_menu()


func show_rules() -> void:
	var box := _page(22)
	box.add_child(UIKit.label("Como jogar", 60))
	var suits := HBoxContainer.new()
	suits.alignment = BoxContainer.ALIGNMENT_CENTER
	suits.add_theme_constant_override("separation", 70)
	var why: Array[String] = [
		"A bala chega antes de o feitiço terminar.",
		"A maldição atravessa pano e caixão.",
		"Bala não mata o que já foi enterrado."]
	for s in 3:
		var col := VBoxContainer.new()
		var icon := TextureRect.new()
		icon.texture = UIKit.SUIT_ICONS[s]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(90, 90)
		col.add_child(icon)
		col.add_child(UIKit.label("%s vence %s" % [CardDB.SUIT_NAMES[s], CardDB.SUIT_NAMES[(s + 1) % 3]],
			28, CardDB.suit_color(s)))
		col.add_child(UIKit.label(why[s], 21, UIKit.MUTED, 340))
		suits.add_child(col)
	box.add_child(suits)
	box.add_child(UIKit.label("\n".join([
		"Os dois duelistas escolhem uma carta em segredo e sacam juntos.",
		"Caveiras na carta: almas que ela arranca ao vencer pelo naipe.",
		"Número na carta: calibre. Naipes iguais, vence o maior calibre e o golpe vale 1 alma.",
		"Cinzas: você ganha 1 por rodada e mais 1 quando perde. Elas pagam a habilidade e a aposta.",
		"Subir a Aposta: quem perder a rodada perde 1 alma a mais, seja quem for.",
		"Os naipes na mão de cada um ficam à vista. Leia o rival e não seja previsível.",
		"Um golpe tira no máximo 3 almas. A partir da rodada 10, todo golpe tira 1 a mais.",
		"Sem almas no tambor, acabou.",
	]), 26, UIKit.BONE, 1300))
	box.add_child(UIKit.button("Voltar", show_menu))


func show_intro() -> void:
	var box := _page(40)
	box.add_child(UIKit.label(CharacterDB.INTRO, 32, UIKit.BONE, 1200))
	box.add_child(UIKit.button("Entrar na cidade", show_heroes))


func show_heroes() -> void:
	var box := _page(26)
	box.add_child(UIKit.label("Quem se senta à mesa?", 56))
	var row := _row(box)
	for id: String in CharacterDB.HEROES:
		var h: Dictionary = CharacterDB.HEROES[id]
		var p: Dictionary = CharacterDB.POWERS[h["power"]]
		var col := _panel(row, 400)
		col.add_child(UIKit.portrait(id, 230))
		col.add_child(UIKit.label(str(h["name"]), 34))
		col.add_child(UIKit.label(str(h["title"]), 23, UIKit.BLOOD.lightened(0.25)))
		col.add_child(UIKit.label(str(h["story"]), 21, UIKit.MUTED, 360))
		col.add_child(_spring())
		col.add_child(UIKit.label("%s (%d Cinzas)" % [p["name"], p["cost"]], 24, Color("e08a4a"), 360))
		col.add_child(UIKit.label(str(p["text"]), 21, UIKit.BONE, 360))
		col.add_child(UIKit.button("Escolher", start_run.bind(id), 260))
	box.add_child(UIKit.button("Voltar", show_menu))


func start_run(hero: String, seed_value := randi()) -> void:
	run = RunState.new()
	run.start(hero, seed_value)
	show_path()


func show_path() -> void:
	var box := _page(26)
	var trail := _row(box)
	trail.add_theme_constant_override("separation", 14)
	for i in RunState.STAGES.size():
		var dot := UIKit.label("X" if i < run.stage else str(i + 1), 34 if i != run.stage else 50,
			UIKit.BLOOD if i < run.stage else (Color("ffe3a3") if i == run.stage else UIKit.MUTED))
		dot.custom_minimum_size.x = 60
		trail.add_child(dot)
	box.add_child(UIKit.label("Escolha seu caminho" if run.options.size() > 1 else "Só resta um caminho", 50))
	var row := _row(box)
	for opt in run.options:
		var col := _panel(row, 480)
		var kind: String = opt["kind"]
		col.add_child(UIKit.label(KIND_NAMES[kind], 28, UIKit.BLOOD.lightened(0.25)))
		if opt.has("enemy"):
			var e: Dictionary = CharacterDB.ENEMIES[opt["enemy"]]
			col.add_child(UIKit.portrait(opt["enemy"], 220))
			col.add_child(UIKit.label(str(e["name"]), 34))
			col.add_child(UIKit.label("%d almas. %s" % [e["souls"], e["hint"]], 23, UIKit.MUTED, 430))
			var prize := "Prêmio: uma carta"
			if kind == "elite":
				prize = "Prêmio: uma relíquia e uma carta"
			elif kind == "chefe":
				prize = "Prêmio: todas as almas da cidade"
			col.add_child(UIKit.label(prize, 23, Color("e08a4a"), 430))
			col.add_child(UIKit.button("Duelar", start_duel.bind(str(opt["enemy"]), kind), 280))
		elif kind == "fogueira":
			col.add_child(UIKit.label("O fogo não aquece, mas afasta o que anda lá fora.", 25, UIKit.BONE, 430))
			col.add_child(UIKit.label("Recupere almas ou queime uma carta.", 23, UIKit.MUTED, 430))
			col.add_child(UIKit.button("Descansar", show_campfire, 280))
		else:
			col.add_child(UIKit.label("Uma carroça sem cavalos. O dono sorri com dentes que não são dele.", 25, UIKit.BONE, 430))
			col.add_child(UIKit.label("Troque almas por poder.", 23, UIKit.MUTED, 430))
			col.add_child(UIKit.button("Negociar", show_merchant, 280))
	var status := _row(box)
	var cyl := SoulCylinder.new(150)
	cyl.set_souls(run.souls, false)
	status.add_child(cyl)
	var owned: Array[String] = []
	for r in run.relics:
		owned.append("%s: %s" % [CharacterDB.RELICS[r]["name"], CharacterDB.RELICS[r]["text"]])
	status.add_child(UIKit.label("%s   Baralho: %d cartas\n%s" % [CharacterDB.HEROES[run.hero]["name"],
		run.deck.size(), "\n".join(owned) if owned.size() > 0 else "Nenhuma relíquia ainda"], 22, UIKit.MUTED))
	var deck_button := UIKit.button("Ver baralho", show_deck, 240)
	deck_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status.add_child(deck_button)


func show_deck() -> void:
	var box := _page(26)
	box.add_child(UIKit.label("Seu baralho", 50))
	_card_grid(box, run.deck, func(_i: int) -> void: pass)
	box.add_child(UIKit.button("Voltar", show_path))


func start_duel(enemy: String, kind: String) -> void:
	Sfx.music("duel")
	var view := DuelScreen.new()
	view.setup(run.make_duel(enemy), run.hero, enemy, run.rng.randi())
	view.finished.connect(_on_duel_finished.bind(kind))
	_swap(view)


func _on_duel_finished(won: bool, souls: int, kind: String) -> void:
	Sfx.music("town")
	if not won:
		show_end(false)
		return
	run.after_victory(souls)
	if kind == "chefe":
		run.advance()
		show_end(true)
		return
	show_reward(run.gain_relic() if kind == "elite" else "")


func show_reward(relic: String) -> void:
	var box := _page(26)
	box.add_child(UIKit.label("O corpo ainda está quente", 50))
	box.add_child(UIKit.label("Você recupera o fôlego: %d de %d almas no tambor." % [run.souls, Duel.MAX_SOULS], 26, UIKit.MUTED))
	if relic != "":
		_relic_line(box, relic)
	box.add_child(UIKit.label("Leve uma carta", 32))
	var offer := run.reward_cards()
	_card_grid(box, offer, func(i: int) -> void:
		run.deck.append(offer[i])
		_next())
	box.add_child(UIKit.button("Não levar nada", _next))


func show_campfire() -> void:
	var box := _page(30)
	box.add_child(UIKit.label("Fogueira", 56))
	box.add_child(UIKit.label("Almas no tambor: %d de %d" % [run.souls, Duel.MAX_SOULS], 28, UIKit.MUTED))
	box.add_child(UIKit.button("Dormir: recupera %d almas" % RunState.HEAL_CAMPFIRE, func() -> void:
		run.heal(RunState.HEAL_CAMPFIRE)
		_next(), 560))
	var burn := UIKit.button("Queimar uma carta do baralho", show_burn, 560)
	burn.disabled = not run.can_remove_card()
	box.add_child(burn)


func show_burn() -> void:
	var box := _page(26)
	box.add_child(UIKit.label("O que vai para o fogo?", 50))
	_card_grid(box, run.deck, func(i: int) -> void:
		run.deck.remove_at(i)
		_next())
	box.add_child(UIKit.button("Voltar", show_campfire))


func show_merchant() -> void:
	var box := _page(30)
	box.add_child(UIKit.label("Vendedor de Almas", 56))
	box.add_child(UIKit.label("“Não aceito ouro. Ouro não grita.”", 30, UIKit.BLOOD.lightened(0.25)))
	box.add_child(UIKit.label("Almas no tambor: %d de %d" % [run.souls, Duel.MAX_SOULS], 28, UIKit.MUTED))
	var relic := UIKit.button("Pagar 2 almas: uma relíquia", func() -> void:
		run.souls -= 2
		show_relic(run.gain_relic()), 560)
	relic.disabled = run.souls <= 2 or run.relics.size() >= CharacterDB.RELICS.size()
	box.add_child(relic)
	var card := UIKit.button("Pagar 1 alma: escolher 1 de 4 cartas", func() -> void:
		run.souls -= 1
		show_card_deal(), 560)
	card.disabled = run.souls <= 1
	box.add_child(card)
	box.add_child(UIKit.button("Ir embora", _next, 560))


func show_relic(relic: String) -> void:
	var box := _page(30)
	box.add_child(UIKit.label("Negócio fechado", 56))
	_relic_line(box, relic)
	box.add_child(UIKit.button("Seguir viagem", _next))


func show_card_deal() -> void:
	var box := _page(26)
	box.add_child(UIKit.label("Escolha uma carta", 50))
	var offer := run.reward_cards(4)
	_card_grid(box, offer, func(i: int) -> void:
		run.deck.append(offer[i])
		_next())


func show_end(won: bool) -> void:
	Sfx.play("victory" if won else "defeat", 0.0, 0.0)
	var box := _page(34)
	box.add_child(UIKit.label("O BARÃO CAIU" if won else "VOCÊ VIROU MUNIÇÃO", 84,
		Color("9be0c8") if won else UIKit.BLOOD))
	box.add_child(UIKit.portrait(run.hero, 220))
	box.add_child(UIKit.label(str(CharacterDB.HEROES[run.hero]["ending"]) if won else CharacterDB.DEFEAT, 30, UIKit.BONE, 1150))
	box.add_child(UIKit.label("Etapas vencidas: %d de %d" % [run.stage, RunState.STAGES.size()], 26, UIKit.MUTED))
	box.add_child(UIKit.button("Nova jornada", show_heroes))
	box.add_child(UIKit.button("Menu", show_menu))


# --- Apoio ---

func _next() -> void:
	run.advance()
	show_path()


func _swap(next: Control) -> void:
	if screen:
		screen.queue_free()
	screen = next
	screen.modulate.a = 0.0
	add_child(screen)
	screen.create_tween().tween_property(screen, "modulate:a", 1.0, 0.25)


func _page(separation: int) -> VBoxContainer:
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.015, 0.015, 0.62)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(center)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", separation)
	center.add_child(box)
	_swap(page)
	return box


func _row(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	parent.add_child(row)
	return row


func _panel(parent: Control, width: int) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	panel.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.PANEL, 0.94), Color("5a4428"), 2, 20))
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 12)
	panel.add_child(col)
	return col


func _card_grid(parent: Control, ids: Array[String], on_pick: Callable) -> void:
	var grid := GridContainer.new()
	grid.columns = mini(ids.size(), 8)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	if ids.size() > 16:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(8 * (CardView.CARD_SIZE.x + 14) + 10, 2.3 * CardView.CARD_SIZE.y)
		scroll.add_child(grid)
		parent.add_child(scroll)
	else:
		parent.add_child(grid)
	for i in ids.size():
		var card := CardView.new(ids[i])
		card.pressed.connect(on_pick.bind(i))
		grid.add_child(card)


func _relic_line(parent: Control, id: String) -> void:
	if id == "":
		return
	parent.add_child(UIKit.label("Relíquia: %s" % CharacterDB.RELICS[id]["name"], 34, Color("e08a4a")))
	parent.add_child(UIKit.label(str(CharacterDB.RELICS[id]["text"]), 26))


func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	return c


func _spring() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c
