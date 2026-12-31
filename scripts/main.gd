extends Control
## Navegação entre telas: menu, história, personagens, caminho, duelos e finais.

const KIND_NAMES := {
	"duelo": "Duelo", "elite": "Duelo de elite", "chefe": "O dono da mesa",
	"fogueira": "Fogueira", "mercador": "Vendedor de Almas",
}

var run: RunState
var screen: Control
var backdrop := Backdrop.new()
var tube := ColorRect.new()
var pause_menu: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.make_theme()
	Settings.load_file()
	add_child(Sfx.new())
	add_child(backdrop)
	_add_tube()
	show_menu()


## Efeito de tela de tubo por cima de tudo.
func _add_tube() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/crt.gdshader")
	tube.material = mat
	tube.set_anchors_preset(Control.PRESET_FULL_RECT)
	tube.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tube.resized.connect(func() -> void: mat.set_shader_parameter("rows", tube.size.y))
	layer.add_child(tube)
	tube.visible = Settings.crt


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if (event as InputEventKey).keycode == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif event.is_action("ui_cancel"):
		if pause_menu:
			close_pause()
		else:
			open_pause()


# --- Pausa ---

func open_pause() -> void:
	get_tree().paused = true
	screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	pause_menu = ColorRect.new()
	(pause_menu as ColorRect).color = Color(0.02, 0.01, 0.03, 0.78)
	pause_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.z_index = 20
	add_child(pause_menu)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.add_child(center)
	var col := _panel(center, 200)
	col.add_child(UIKit.label("Pausa", 2))
	var first := UIKit.button("Continuar", close_pause, 160)
	col.add_child(first)
	col.add_child(UIKit.button("Voltar ao menu", func() -> void:
		close_pause()
		show_menu(), 160))
	if run:
		col.add_child(UIKit.label("Voltar ao menu encerra a jornada.", 1, UIKit.MUTED, 170))
	col.add_child(UIKit.button("Sair do jogo", func() -> void: get_tree().quit(), 160))
	first.grab_focus()


func close_pause() -> void:
	get_tree().paused = false
	pause_menu.queue_free()
	pause_menu = null
	screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	_focus_first()


# --- Telas ---

func show_menu() -> void:
	run = null
	Sfx.music("town")
	var box := _page(5, 0.0)
	var logo := UIKit.image("ui/logo")
	box.add_child(logo)
	box.add_child(UIKit.label("Seis almas no tambor. Uma mesa no fim da rua.", 1, UIKit.BONE))
	box.add_child(_gap(22))
	box.add_child(UIKit.button("Nova jornada", show_intro, 160))
	box.add_child(UIKit.button("Como jogar", show_rules, 160))
	var row := _row(box, 5)
	row.add_child(UIKit.button("Volume: %d%%" % roundi(Settings.volume * 100), _cycle_volume, 96))
	row.add_child(UIKit.button("Tremor: %s" % ("sim" if Settings.shake else "não"), _toggle_shake, 96))
	row.add_child(UIKit.button("Tela de tubo: %s" % ("sim" if Settings.crt else "não"), _toggle_crt, 120))
	box.add_child(UIKit.button("Sair", func() -> void: get_tree().quit(), 160))
	var keys := UIKit.panel(0)
	keys.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	keys.add_child(UIKit.label("Esc: pausa    F11: tela cheia ou janela", 1, UIKit.MUTED))
	box.add_child(keys)


func _cycle_volume() -> void:
	var steps: Array[float] = [1.0, 0.8, 0.5, 0.25, 0.0]
	var at := 0
	for i in steps.size():
		if is_equal_approx(steps[i], Settings.volume):
			at = i
	Settings.volume = steps[(at + 1) % steps.size()]
	_save_option("Volume")


func _toggle_shake() -> void:
	Settings.shake = not Settings.shake
	_save_option("Tremor")


func _toggle_crt() -> void:
	Settings.crt = not Settings.crt
	tube.visible = Settings.crt
	_save_option("Tela de tubo")


## Redesenha o menu e deixa o foco no botão que acabou de ser usado.
func _save_option(name_start: String) -> void:
	Settings.save_file()
	show_menu()
	await get_tree().process_frame
	for b: Button in screen.find_children("*", "Button", true, false):
		if b.text.begins_with(name_start):
			b.grab_focus()


func show_rules() -> void:
	var box := _page(6)
	box.add_child(UIKit.label("Como jogar", 2))
	var suits := _row(box, 14)
	var why: Array[String] = [
		"A bala chega antes de o feitiço terminar.",
		"A maldição atravessa pano e caixão.",
		"Bala não mata o que já foi enterrado."]
	for s in 3:
		var col := _panel(suits, 170)
		col.add_child(UIKit.image("icons/" + CardArt.SUIT_FILES[s], 2))
		col.add_child(UIKit.label("%s vence %s" % [CardDB.SUIT_NAMES[s], CardDB.SUIT_NAMES[(s + 1) % 3]],
			1, CardDB.suit_color(s).lightened(0.25)))
		col.add_child(UIKit.label(why[s], 1, UIKit.MUTED, 150))
	var text := _panel(box, 560)
	text.add_child(UIKit.label("\n".join([
		"Os dois duelistas escolhem uma carta em segredo e sacam juntos.",
		"Caveiras na carta: almas que ela arranca ao vencer pelo naipe.",
		"Número na carta: calibre. Naipes iguais, vence o maior, e o golpe vale 1 alma.",
		"Cinzas: +1 por rodada e +1 quando perde. Pagam a habilidade e a aposta.",
		"Subir a Aposta: quem perder a rodada perde 1 alma a mais, seja quem for.",
		"Os naipes na mão de cada um ficam à vista. Leia o rival e não seja previsível.",
		"Um golpe tira no máximo 3 almas. A partir da rodada 10, todo golpe tira 1 a mais.",
		"Sem almas no tambor, acabou.",
	]), 1, UIKit.BONE, 540))
	box.add_child(UIKit.button("Voltar", show_menu))


func show_intro() -> void:
	var box := _page(12)
	var text := _panel(box, 440)
	text.add_child(UIKit.label(CharacterDB.INTRO, 1, UIKit.BONE, 410))
	box.add_child(UIKit.button("Entrar na cidade", show_heroes))


func show_heroes(focus_id := "pistoleiro") -> void:
	var box := _page(8)
	box.add_child(UIKit.label("Quem se senta à mesa?", 2))
	var row := _row(box, 8)
	var sheet := _panel(box, 520)
	sheet.custom_minimum_size.y = 146
	for id: String in CharacterDB.HEROES:
		var pick := Button.new()
		pick.custom_minimum_size = Vector2(74, 74)
		var face := UIKit.image("portraits/" + id)
		face.position = Vector2(5, 5)
		pick.add_child(face)
		pick.focus_entered.connect(_fill_hero.bind(sheet, id))
		pick.pressed.connect(func() -> void:
			Sfx.play("card")
			_fill_hero(sheet, id))
		row.add_child(pick)
	_fill_hero(sheet, focus_id)
	box.add_child(UIKit.button("Voltar", show_menu))


func _fill_hero(sheet: VBoxContainer, id: String) -> void:
	for c in sheet.get_children():
		sheet.remove_child(c)
		c.queue_free()
	var h: Dictionary = CharacterDB.HEROES[id]
	var p: Dictionary = CharacterDB.POWERS[h["power"]]
	var row := _row(sheet, 12)
	row.add_child(UIKit.portrait(id, 2))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	row.add_child(col)
	col.add_child(UIKit.label(str(h["name"]), 2))
	col.add_child(UIKit.label(str(h["title"]), 1, UIKit.EMBER))
	col.add_child(UIKit.label(str(h["story"]), 1, UIKit.MUTED, 340))
	col.add_child(UIKit.label("%s (%d Cinzas): %s" % [p["name"], p["cost"], p["text"]], 1, UIKit.BONE, 340))
	col.add_child(UIKit.button("Jogar com %s" % h["name"], func() -> void: start_run(id), 180))


func start_run(hero: String, seed_value := randi()) -> void:
	run = RunState.new()
	run.start(hero, seed_value)
	show_path()


func show_path() -> void:
	var box := _page(7)
	var trail := _row(box, 3)
	for i in RunState.STAGES.size():
		if i > 0:
			var road := UIKit.label("- - -", 1, UIKit.EMBER if i <= run.stage else UIKit.MUTED.darkened(0.45))
			trail.add_child(road)
		var kinds: Array = RunState.STAGES[i]
		var icon := "caveira"
		if kinds.has("fogueira"):
			icon = "fogueira"
		elif not kinds.has("chefe") and not kinds.has("elite"):
			icon = "chumbo"
		var stop := UIKit.panel(0, "button_hover" if i == run.stage else "button_disabled")
		stop.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var art := UIKit.image("icons/" + icon)
		if kinds.has("chefe"):
			art = UIKit.image("portraits/barao")
			art.custom_minimum_size = Vector2(32, 32)
		if i < run.stage:
			art.modulate = Color(0.4, 0.33, 0.38)
		stop.add_child(art)
		trail.add_child(stop)
	box.add_child(UIKit.label("Escolha seu caminho" if run.options.size() > 1 else "Só resta um caminho", 2))
	var row := _row(box, 14)
	for opt in run.options:
		var kind: String = opt["kind"]
		var col := _panel(row, 224)
		col.add_child(UIKit.label(KIND_NAMES[kind], 1, UIKit.EMBER))
		if opt.has("enemy"):
			var e: Dictionary = CharacterDB.ENEMIES[opt["enemy"]]
			col.add_child(UIKit.portrait(opt["enemy"]))
			col.add_child(UIKit.label(str(e["name"])))
			col.add_child(UIKit.label("%d almas. %s" % [e["souls"], e["hint"]], 1, UIKit.MUTED, 204))
			var prize := "Prêmio: uma carta"
			if kind == "elite":
				prize = "Prêmio: uma relíquia e uma carta"
			elif kind == "chefe":
				prize = "Prêmio: todas as almas da cidade"
			col.add_child(UIKit.label(prize, 1, UIKit.WIN, 204))
			col.add_child(UIKit.button("Duelar", start_duel.bind(str(opt["enemy"]), kind)))
		elif kind == "fogueira":
			col.add_child(UIKit.image("scene/campfire"))
			col.add_child(UIKit.label("Recupere almas ou queime uma carta.", 1, UIKit.BONE, 204))
			col.add_child(UIKit.button("Descansar", show_campfire))
		else:
			col.add_child(UIKit.image("scene/merchant"))
			col.add_child(UIKit.label("Troque almas por poder.", 1, UIKit.BONE, 204))
			col.add_child(UIKit.button("Negociar", show_merchant))
	_status(box)


## Rodapé do caminho: suas almas, relíquias e baralho.
func _status(box: Control) -> void:
	var bar := UIKit.panel(0)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(bar)
	var status := _row(bar, 10)
	status.add_child(_soul_row())
	status.add_child(UIKit.label(str(CharacterDB.HEROES[run.hero]["name"])))
	var note := UIKit.label("Nenhuma relíquia ainda" if run.relics.is_empty() else "Relíquias:", 1, UIKit.MUTED)
	status.add_child(note)
	for r in run.relics:
		var icon := UIKit.image("icons/" + r)
		icon.mouse_filter = Control.MOUSE_FILTER_STOP
		icon.tooltip_text = "%s: %s" % [CharacterDB.RELICS[r]["name"], CharacterDB.RELICS[r]["text"]]
		status.add_child(icon)
	var deck := UIKit.button("Ver baralho (%d)" % run.deck.size(), show_deck, 110)
	deck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status.add_child(deck)


## Seis caveiras em fila: acesas as almas que restam.
func _soul_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	for i in Duel.MAX_SOULS:
		var skull := UIKit.image("icons/caveira")
		skull.modulate = Color("c8fff0") if i < run.souls else Color(0.22, 0.17, 0.24)
		row.add_child(skull)
	return row


func show_deck() -> void:
	var box := _page(6)
	box.add_child(UIKit.label("Seu baralho", 2))
	var caption := _card_grid(box, run.deck, func(_i: int) -> void: pass)
	if not run.relics.is_empty():
		var row := _row(box, 8)
		for r in run.relics:
			var icon := UIKit.image("icons/" + r)
			icon.mouse_filter = Control.MOUSE_FILTER_STOP
			icon.focus_mode = Control.FOCUS_ALL
			var read := func() -> void:
				caption.text = "%s\n%s" % [CharacterDB.RELICS[r]["name"], CharacterDB.RELICS[r]["text"]]
			icon.mouse_entered.connect(read)
			icon.focus_entered.connect(read)
			row.add_child(icon)
	box.add_child(UIKit.button("Voltar", show_path))


func start_duel(enemy: String, kind: String) -> void:
	Sfx.music("duel")
	backdrop.sit(true)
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
	var box := _page(5)
	box.add_child(UIKit.label("O corpo ainda está quente", 2))
	var souls := _row(box, 8)
	souls.add_child(UIKit.label("Você recupera o fôlego:", 1, UIKit.MUTED))
	souls.add_child(_soul_row())
	_relic_line(box, relic)
	box.add_child(UIKit.label("Leve uma carta", 1, UIKit.EMBER))
	var offer := run.reward_cards()
	_offer(box, offer)
	box.add_child(UIKit.button("Não levar nada", _next))


func show_campfire() -> void:
	var box := _page(7)
	box.add_child(UIKit.label("Fogueira", 2))
	box.add_child(_framed("scene/campfire"))
	box.add_child(UIKit.label("O fogo não aquece, mas afasta o que anda lá fora.", 1, UIKit.MUTED))
	var souls := _row(box, 0)
	souls.add_child(_soul_row())
	box.add_child(UIKit.button("Dormir: recupera %d almas" % RunState.HEAL_CAMPFIRE, func() -> void:
		run.heal(RunState.HEAL_CAMPFIRE)
		_next(), 210))
	var burn := UIKit.button("Queimar uma carta do baralho", show_burn, 210)
	burn.disabled = not run.can_remove_card()
	box.add_child(burn)


func show_burn() -> void:
	var box := _page(6)
	box.add_child(UIKit.label("O que vai para o fogo?", 2))
	_card_grid(box, run.deck, func(i: int) -> void:
		run.deck.remove_at(i)
		_next())
	box.add_child(UIKit.button("Voltar", show_campfire))


func show_merchant() -> void:
	var box := _page(6)
	box.add_child(UIKit.label("Vendedor de Almas", 2))
	box.add_child(_framed("scene/merchant"))
	box.add_child(UIKit.label("“Não aceito ouro. Ouro não grita.”", 1, UIKit.EMBER))
	var souls := _row(box, 0)
	souls.add_child(_soul_row())
	var relic := UIKit.button("Pagar 2 almas: uma relíquia", func() -> void:
		run.souls -= 2
		show_relic(run.gain_relic()), 230)
	relic.disabled = run.souls <= 2 or run.relics.size() >= CharacterDB.RELICS.size()
	box.add_child(relic)
	var card := UIKit.button("Pagar 1 alma: escolher 1 de 4 cartas", func() -> void:
		run.souls -= 1
		show_card_deal(), 230)
	card.disabled = run.souls <= 1
	box.add_child(card)
	box.add_child(UIKit.button("Ir embora", _next, 230))


func show_relic(relic: String) -> void:
	var box := _page(10)
	box.add_child(UIKit.label("Negócio fechado", 2))
	_relic_line(box, relic)
	box.add_child(UIKit.button("Seguir viagem", _next))


func show_card_deal() -> void:
	var box := _page(8)
	box.add_child(UIKit.label("Escolha uma carta", 2))
	_offer(box, run.reward_cards(4))


func show_end(won: bool) -> void:
	Sfx.play("victory" if won else "defeat", 0.0, 0.0)
	var box := _page(8)
	box.add_child(UIKit.label("O BARÃO CAIU" if won else "VOCÊ VIROU MUNIÇÃO", 3, UIKit.WIN if won else UIKit.BLOOD))
	box.add_child(UIKit.portrait(run.hero, 2))
	var text := _panel(box, 440)
	text.add_child(UIKit.label(str(CharacterDB.HEROES[run.hero]["ending"]) if won else CharacterDB.DEFEAT, 1, UIKit.BONE, 410))
	box.add_child(UIKit.label("Etapas vencidas: %d de %d" % [run.stage, RunState.STAGES.size()], 1, UIKit.EMBER))
	var row := _row(box, 8)
	row.add_child(UIKit.button("Nova jornada", show_heroes.bind(run.hero)))
	row.add_child(UIKit.button("Menu", show_menu))


# --- Apoio ---

func _next() -> void:
	run.advance()
	show_path()


func _swap(next: Control) -> void:
	if screen:
		screen.queue_free()
	screen = next
	screen.process_mode = Node.PROCESS_MODE_PAUSABLE
	screen.modulate.a = 0.0
	add_child(screen)
	screen.create_tween().tween_property(screen, "modulate:a", 1.0, 0.25)
	if not screen is DuelScreen:
		_focus_first.call_deferred()


## Toda tela abre com um controle em foco, para jogar sem mouse.
func _focus_first() -> void:
	for b: Button in screen.find_children("*", "Button", true, false):
		if not b.disabled:
			b.grab_focus(true)
			return


func _page(separation: int, shade_alpha := 0.6) -> VBoxContainer:
	backdrop.sit(false)
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.012, 0.03, shade_alpha)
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


func _row(parent: Control, separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", separation)
	parent.add_child(row)
	return row


func _panel(parent: Control, width: int) -> VBoxContainer:
	var panel := UIKit.panel(width)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	return col


func _framed(path: String) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UIKit.frame("frame", 3, 3))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_child(UIKit.image(path))
	return frame


## Cartas à escolha, com nome e efeito escritos embaixo.
func _offer(parent: Control, ids: Array[String]) -> void:
	var row := _row(parent, 8)
	for id in ids:
		var col := _panel(row, 140)
		(col.get_parent() as Control).size_flags_vertical = Control.SIZE_FILL
		col.alignment = BoxContainer.ALIGNMENT_BEGIN
		var card := CardView.new(id)
		card.pressed.connect(func() -> void:
			Sfx.play("card")
			run.deck.append(id)
			_next())
		col.add_child(card)
		col.add_child(_gap(2))
		col.add_child(UIKit.label(CardDB.title(id), 1, CardDB.suit_color(CardDB.suit(id)).lightened(0.3), 122))
		col.add_child(UIKit.label(CardDB.text(id), 1, UIKit.BONE, 122))


func _card_grid(parent: Control, ids: Array[String], on_pick: Callable) -> Label:
	var grid := GridContainer.new()
	grid.columns = clampi(ceili(ids.size() / 2.0), 5, 7)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	var caption := UIKit.label("Passe por uma carta para ler.", 1, UIKit.BONE, 520)
	caption.custom_minimum_size.y = 26
	if ids.size() > 14:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(7 * (CardView.CARD_SIZE.x + 6) + 16, 218)
		scroll.follow_focus = true
		var pad := MarginContainer.new()
		for side: String in ["left", "top", "bottom"]:
			pad.add_theme_constant_override("margin_" + side, 6)
		pad.add_child(grid)
		scroll.add_child(pad)
		parent.add_child(scroll)
	else:
		parent.add_child(grid)
	parent.add_child(caption)
	for i in ids.size():
		var card := CardView.new(ids[i])
		card.pressed.connect(func() -> void: Sfx.play("card"))
		card.pressed.connect(on_pick.bind(i))
		card.peeked.connect(func(id: String) -> void:
			caption.text = CardDB.title(id) + ("\n" + CardDB.text(id).replace("\n", "   ") if CardDB.text(id) != "" else ""))
		grid.add_child(card)
	return caption


func _relic_line(parent: Control, id: String) -> void:
	if id == "":
		return
	var panel := UIKit.panel(0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	var row := _row(panel, 10)
	row.add_child(UIKit.image("icons/" + id))
	row.add_child(UIKit.label("Relíquia: %s\n%s" % [CharacterDB.RELICS[id]["name"], CharacterDB.RELICS[id]["text"]], 1, UIKit.EMBER))


func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	return c
