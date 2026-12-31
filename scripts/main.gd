extends Control
## Navegação entre telas: menu, história, personagens, caminho, duelos e finais.

const KIND_NAMES := {
	"duelo": "Duelo", "elite": "Duelo de elite", "chefe": "O dono da mesa",
	"fogueira": "Fogueira", "mercador": "Vendedor de Almas",
}
const LEFT := -1
const CENTER := 0
const RIGHT := 1

var run: RunState
var screen: Control
var backdrop := Backdrop.new()
var grain := ColorRect.new()
var veil := ColorRect.new()
var veil_tween: Tween
var pause_menu: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.make_theme()
	Settings.load_file()
	add_child(Sfx.new())
	add_child(backdrop)
	_overlay(veil, preload("res://shaders/veil.gdshader"), 40)
	_overlay(grain, preload("res://shaders/grain.gdshader"), 50)
	grain.visible = Settings.grain
	show_menu()


## Camada de tela inteira acima da interface, que nunca recebe o mouse.
func _overlay(rect: ColorRect, shader: Shader, order: int) -> void:
	var layer := CanvasLayer.new()
	layer.layer = order
	add_child(layer)
	var mat := ShaderMaterial.new()
	mat.shader = shader
	rect.material = mat
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.resized.connect(func() -> void: mat.set_shader_parameter("area", rect.size))
	layer.add_child(rect)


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
	(pause_menu as ColorRect).color = Color(0.02, 0.015, 0.03, 0.82)
	pause_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.z_index = 20
	add_child(pause_menu)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.add_child(center)
	var col := _panel(center, 400, 10)
	_heading(col, "Pausa", 260)
	var first := UIKit.button("Continuar", close_pause, 300)
	col.add_child(first)
	col.add_child(UIKit.button("Voltar ao menu", func() -> void:
		close_pause()
		show_menu(), 300))
	if run:
		col.add_child(UIKit.label("Voltar ao menu encerra a jornada.", UIKit.NOTE, UIKit.MUTED, 320))
	col.add_child(UIKit.button("Sair do jogo", func() -> void: get_tree().quit(), 300))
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
	Sfx.music("menu")
	var box := _page("rua", 8, LEFT, 0.12)
	var hero := UIKit.portrait("pistoleiro", 600)
	hero.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 56)
	screen.add_child(hero)
	screen.move_child(hero, 1)
	box.add_child(UIKit.image("ui/letreiro.webp", Vector2(520, 222)))
	box.add_child(UIKit.label("Seis almas no tambor. Uma mesa no fim da rua.", UIKit.NOTE, UIKit.BONE))
	box.add_child(_gap(18))
	box.add_child(UIKit.button("Nova jornada", show_intro, 320))
	box.add_child(UIKit.button("Como jogar", show_rules, 320))
	var last := _row(box, 4)
	last.add_child(UIKit.button("Créditos", show_credits, 172))
	last.add_child(UIKit.button("Sair", func() -> void: get_tree().quit(), 172))
	box.add_child(_gap(10))
	var row := _row(box, 4)
	_option(row, func() -> String: return "Volume: %d%%" % roundi(Settings.volume * 100), _cycle_volume)
	_option(row, func() -> String: return "Tremor: %s" % ("sim" if Settings.shake else "não"),
		func() -> void: Settings.shake = not Settings.shake)
	_option(row, func() -> String: return "Grão: %s" % ("sim" if Settings.grain else "não"), _toggle_grain)
	var keys := UIKit.label("Esc: pausa      F11: tela cheia ou janela", UIKit.NOTE, UIKit.MUTED)
	box.add_child(keys)


## Botão de preferência: muda, grava e atualiza o próprio texto.
func _option(row: Control, read: Callable, change: Callable) -> void:
	var b := UIKit.button(read.call(), change, 172)
	b.add_theme_font_size_override("font_size", 21)
	b.pressed.connect(func() -> void:
		Settings.save_file()
		b.text = read.call())
	row.add_child(b)


func _cycle_volume() -> void:
	var steps: Array[float] = [1.0, 0.8, 0.5, 0.25, 0.0]
	var at := 0
	for i in steps.size():
		if is_equal_approx(steps[i], Settings.volume):
			at = i
	Settings.volume = steps[(at + 1) % steps.size()]


func _toggle_grain() -> void:
	Settings.grain = not Settings.grain
	grain.visible = Settings.grain


func show_rules() -> void:
	var box := _page("saloon", 10, CENTER, 0.55)
	_heading(box, "Como jogar")
	var suits := _row(box, 16)
	var why: Array[String] = [
		"A bala chega antes de o feitiço terminar.",
		"A maldição atravessa pano e caixão.",
		"Bala não mata o que já foi enterrado."]
	for s in 3:
		var col := _panel(suits, 340, 2)
		col.add_child(UIKit.icon(CardArt.SUIT_FILES[s], 56, CardDB.suit_color(s)))
		col.add_child(_name("%s vence %s" % [CardDB.SUIT_NAMES[s], CardDB.SUIT_NAMES[(s + 1) % 3]],
			CardDB.suit_color(s).lightened(0.15)))
		col.add_child(UIKit.label(why[s], UIKit.NOTE, UIKit.MUTED, 270))
	var text := _panel(box, 1052)
	var lines := UIKit.label("\n".join([
		"Os dois duelistas escolhem uma carta em segredo e sacam juntos.",
		"Caveiras na carta: almas que ela arranca ao vencer pelo naipe.",
		"Número na carta: calibre. Naipes iguais, vence o maior, e o golpe vale 1 alma.",
		"Cinzas: +1 por rodada e +1 quando perde. Pagam a habilidade e a aposta.",
		"Subir a Aposta: quem perder a rodada perde 1 alma a mais, seja quem for.",
		"Os naipes na mão de cada um ficam à vista. Leia o rival e não seja previsível.",
		"Um golpe tira no máximo 3 almas. A partir da rodada 10, todo golpe tira 1 a mais.",
		"Sem almas no tambor, acabou.",
	]), UIKit.BODY, UIKit.BONE, 960)
	text.add_child(lines)
	box.add_child(UIKit.button("Voltar", show_menu))


## A licença das músicas e das letras pede o nome dos autores aqui.
func show_credits() -> void:
	var box := _page("saloon", 12, CENTER, 0.6)
	_heading(box, "Créditos")
	var text := _panel(box, 860, 6)
	text.add_child(_name("Música", UIKit.BRASS))
	text.add_child(UIKit.label("\n".join([
		"“A Dragon's Lullaby”, “Katabasis I”, “Juggernaut”,",
		"“Eyes In The Void” e “Desperation”, de Scott Buckley.",
		"Licença CC-BY 4.0. www.scottbuckley.com.au",
	]), UIKit.BODY, UIKit.BONE))
	text.add_child(_name("Efeitos sonoros", UIKit.BRASS))
	text.add_child(UIKit.label("\n".join([
		"Shark_Anthony, LilMati, csaszi, Breviceps, cedarstudios, shelbyshark,",
		"serøutōnin--deprivəd, timgormly, dsp9000, daandraait, MKzing,",
		"aoristos (freesound.org) e Kenney (kenney.nl). Domínio público, CC0.",
	]), UIKit.BODY, UIKit.BONE))
	text.add_child(_name("Letras", UIKit.BRASS))
	text.add_child(UIKit.label("\n".join([
		"Pirata One, de Rodrigo Fuenzalida e Nicolas Massi.",
		"IM Fell English, de Igino Marini.",
		"Licença SIL Open Font.",
	]), UIKit.BODY, UIKit.BONE))
	text.add_child(_name("Feito com Godot Engine", UIKit.BRASS))
	box.add_child(UIKit.button("Voltar", show_menu))


func show_intro(page := 0) -> void:
	var part := CharacterDB.INTRO[page]
	var last := page == CharacterDB.INTRO.size() - 1
	var box := _page("igreja", 14, CENTER, 0.35)
	var sheet := UIKit.paper(780)
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(sheet)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	sheet.add_child(col)
	var head := UIKit.label("A Gazeta de Santa Agonia", UIKit.TITLE, UIKit.INK)
	head.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	col.add_child(head)
	col.add_child(UIKit.image("ui/traco.png", Vector2(620, 10), UIKit.INK))
	var title := _name(part["head"], UIKit.INK)
	title.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	col.add_child(title)
	var text := UIKit.print_label(part["text"], 670)
	text.custom_minimum_size.y = 250
	text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	col.add_child(text)
	var buttons := _row(box, 14)
	if last:
		buttons.add_child(UIKit.button("Entrar na cidade", show_heroes, 300))
	else:
		buttons.add_child(UIKit.button("Virar a página", show_intro.bind(page + 1), 300))
		buttons.add_child(UIKit.button("Pular", show_heroes, 160))


func show_heroes(focus_id := "pistoleiro") -> void:
	var box := _page("saloon", 8, CENTER, 0.5)
	_heading(box, "Quem se senta à mesa?")
	var row := _row(box, 26)
	var sheet := UIKit.panel(1060)
	sheet.custom_minimum_size.y = 380
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(sheet)
	var faces := {}
	for id: String in CharacterDB.HEROES:
		var pick := Button.new()
		pick.custom_minimum_size = Vector2(124, 124)
		for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			pick.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var face := UIKit.face(id, 116)
		face.pivot_offset = Vector2(58, 58)
		pick.add_child(face)
		faces[id] = face
		var show := func() -> void:
			_fill_hero(sheet, id)
			for other: String in faces:
				faces[other].modulate = Color.WHITE if other == id else Color(0.62, 0.58, 0.64)
				faces[other].scale = Vector2.ONE * (1.1 if other == id else 0.94)
		pick.focus_entered.connect(show)
		pick.mouse_entered.connect(pick.grab_focus)
		pick.pressed.connect(func() -> void:
			Sfx.play("card")
			for b: Button in sheet.find_children("*", "Button", true, false):
				b.grab_focus())
		row.add_child(pick)
		if id == focus_id:
			show.call()
			pick.grab_focus.call_deferred(true)
	box.add_child(UIKit.button("Voltar", show_menu))


func _fill_hero(sheet: Control, id: String) -> void:
	for c in sheet.get_children():
		sheet.remove_child(c)
		c.queue_free()
	var h: Dictionary = CharacterDB.HEROES[id]
	var p: Dictionary = CharacterDB.POWERS[h["power"]]
	var row := _row(sheet, 34)
	row.add_child(UIKit.portrait(id, 326))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 5)
	row.add_child(col)
	var power := HBoxContainer.new()
	power.add_theme_constant_override("separation", 8)
	power.add_child(_name(str(p["name"]), UIKit.ARCANE))
	power.add_child(UIKit.icon("cinza", 24, UIKit.ARCANE))
	power.add_child(UIKit.label("%d Cinzas" % p["cost"], UIKit.BODY, UIKit.ARCANE))
	for part: Control in [UIKit.label(str(h["name"]), UIKit.TITLE), UIKit.label(str(h["title"]), UIKit.BODY, UIKit.BRASS),
			UIKit.label(str(h["story"]), UIKit.NOTE, UIKit.MUTED, 600), _gap(6), power,
			UIKit.label(str(p["text"]), UIKit.BODY, UIKit.BONE, 600), _gap(6)]:
		if part is Label:
			(part as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		col.add_child(part)
	var play := UIKit.button("Jogar com %s" % h["name"], func() -> void: start_run(id), 340)
	play.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(play)


func start_run(hero: String, seed_value := randi()) -> void:
	run = RunState.new()
	run.start(hero, seed_value)
	show_path()


func show_path() -> void:
	Sfx.music("mapa")
	var box := _page("rua", 10, CENTER, 0.45)
	_trail(box)
	var night := CharacterDB.NIGHTS[run.stage]
	_heading(box, night["name"])
	box.add_child(UIKit.label(night["text"], UIKit.NOTE, UIKit.BONE))
	var row := _row(box, 22)
	for opt in run.options:
		var kind: String = opt["kind"]
		var col := _panel(row, 392, 3)
		(col.get_parent() as Control).size_flags_vertical = Control.SIZE_FILL
		col.add_child(UIKit.label(KIND_NAMES[kind], UIKit.NOTE, UIKit.BRASS))
		if opt.has("enemy"):
			var e: Dictionary = CharacterDB.ENEMIES[opt["enemy"]]
			col.add_child(UIKit.portrait(opt["enemy"], 164))
			col.add_child(_name(str(e["name"])))
			col.add_child(UIKit.label("%d almas. %s" % [e["souls"], e["hint"]], UIKit.BODY, UIKit.MUTED, 330))
			var prize := "Prêmio: uma carta"
			if kind == "elite":
				prize = "Prêmio: uma relíquia e uma carta"
			elif kind == "chefe":
				prize = "Prêmio: todas as almas da cidade"
			col.add_child(UIKit.label(prize, UIKit.BODY, UIKit.SOUL, 330))
			col.add_child(_gap(2))
			col.add_child(UIKit.button("Duelar", start_duel.bind(str(opt["enemy"]), kind)))
		elif kind == "fogueira":
			col.add_child(_vista("fogueira"))
			col.add_child(UIKit.label("Recupere almas ou queime uma carta.", UIKit.BODY, UIKit.BONE, 330))
			col.add_child(UIKit.button("Descansar", show_campfire))
		else:
			col.add_child(_vista("mercador"))
			col.add_child(UIKit.label("Troque almas por poder.", UIKit.BODY, UIKit.BONE, 330))
			col.add_child(UIKit.button("Negociar", show_merchant))
	_status(box)


## Sete paradas até o Barão: vencidas apagadas, a atual entre estrelas.
func _trail(box: Control) -> void:
	var trail := _row(box, 6)
	for i in RunState.STAGES.size():
		if i > 0:
			var road := UIKit.image("ui/traco.png", Vector2(46, 9), UIKit.BRASS if i <= run.stage else Color("6b6070"))
			road.stretch_mode = TextureRect.STRETCH_SCALE
			trail.add_child(road)
		var kinds: Array = RunState.STAGES[i]
		var icon := "caveira"
		if kinds.has("fogueira"):
			icon = "fogueira"
		elif not kinds.has("chefe") and not kinds.has("elite"):
			icon = "chumbo"
		var here := i == run.stage
		if here:
			trail.add_child(UIKit.icon("astro", 20, UIKit.ARCANE))
		var tint := UIKit.BONE if here else (Color("5d5560") if i < run.stage else Color("9a8f86"))
		if kinds.has("chefe"):
			trail.add_child(UIKit.image("portraits/barao_rosto.webp", Vector2(66, 66), Color.WHITE if here else Color(0.7, 0.66, 0.7)))
		else:
			trail.add_child(UIKit.icon(icon, 46 if here else 34, tint))
		if here:
			trail.add_child(UIKit.icon("astro", 20, UIKit.ARCANE))


## Janela para um lugar da cidade.
func _vista(id: String) -> Control:
	var pic := UIKit.image("scene/%s.webp" % id, Vector2(326, 180))
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.clip_contents = true
	return pic


## Rodapé do caminho: suas almas, relíquias e baralho.
func _status(box: Control) -> void:
	var bar := UIKit.plate(0)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(bar)
	var status := _row(bar, 16)
	status.add_child(_name(str(CharacterDB.HEROES[run.hero]["name"])))
	status.add_child(_soul_row())
	if run.relics.is_empty():
		status.add_child(UIKit.label("Nenhuma relíquia ainda", UIKit.NOTE, UIKit.MUTED))
	for r in run.relics:
		var icon := UIKit.icon(r, 42)
		icon.mouse_filter = Control.MOUSE_FILTER_STOP
		icon.tooltip_text = "%s: %s" % [CharacterDB.RELICS[r]["name"], CharacterDB.RELICS[r]["text"]]
		status.add_child(icon)
	var deck := UIKit.button("Ver baralho (%d)" % run.deck.size(), show_deck, 220)
	deck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status.add_child(deck)


## Seis caveiras em fila: acesas as almas que restam.
func _soul_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 3)
	for i in Duel.MAX_SOULS:
		row.add_child(UIKit.icon("caveira", 32, UIKit.SOUL if i < run.souls else Color("463e4a")))
	return row


func show_deck() -> void:
	var box := _page("", 8, CENTER, 0.62)
	_heading(box, "Seu baralho")
	var caption := _card_grid(box, run.deck, func(_i: int) -> void: pass)
	if not run.relics.is_empty():
		var row := _row(box, 14)
		for r in run.relics:
			var icon := UIKit.icon(r, 46)
			icon.mouse_filter = Control.MOUSE_FILTER_STOP
			icon.focus_mode = Control.FOCUS_ALL
			icon.pivot_offset = Vector2(23, 23)
			var read := func() -> void:
				caption.text = "%s\n%s" % [CharacterDB.RELICS[r]["name"], CharacterDB.RELICS[r]["text"]]
				icon.scale = Vector2(1.25, 1.25)
			var rest := func() -> void: icon.scale = Vector2.ONE
			icon.mouse_entered.connect(read)
			icon.focus_entered.connect(read)
			icon.mouse_exited.connect(rest)
			icon.focus_exited.connect(rest)
			row.add_child(icon)
	box.add_child(UIKit.button("Voltar", show_path))


func start_duel(enemy: String, kind: String) -> void:
	Sfx.music("duelo" if kind == "duelo" else "chefe")
	backdrop.go(Backdrop.PLACES[enemy], true)
	var view := DuelScreen.new()
	view.setup(run.make_duel(enemy), run.hero, enemy, run.rng.randi())
	view.finished.connect(_on_duel_finished.bind(kind))
	_swap(view)


func _on_duel_finished(won: bool, souls: int, kind: String) -> void:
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
	Sfx.music("mapa")
	var box := _page("", 8, CENTER, 0.5)
	_heading(box, "O corpo ainda está quente")
	var souls := _row(box, 14)
	souls.add_child(UIKit.label("Você recupera o fôlego:", UIKit.NOTE, UIKit.BONE))
	souls.add_child(_soul_row())
	_relic_line(box, relic)
	box.add_child(UIKit.label("Leve uma carta", UIKit.BODY, UIKit.BRASS))
	_offer(box, run.reward_cards())
	box.add_child(UIKit.button("Não levar nada", _next))


func show_campfire() -> void:
	var box := _side_panel("fogueira", RIGHT, "Fogueira", "O fogo não aquece, mas afasta o que anda lá fora.")
	box.add_child(UIKit.button("Dormir: recupera %d almas" % RunState.HEAL_CAMPFIRE, func() -> void:
		run.heal(RunState.HEAL_CAMPFIRE)
		_next(), 360))
	var burn := UIKit.button("Queimar uma carta", show_burn, 360)
	burn.disabled = not run.can_remove_card()
	box.add_child(burn)


func show_burn() -> void:
	var box := _page("fogueira", 8, CENTER, 0.6)
	_heading(box, "O que vai para o fogo?")
	_card_grid(box, run.deck, func(i: int) -> void:
		run.deck.remove_at(i)
		_next())
	box.add_child(UIKit.button("Voltar", show_campfire))


func show_merchant() -> void:
	var box := _side_panel("mercador", LEFT, "Vendedor de Almas", "“Não aceito ouro. Ouro não grita.”")
	var relic := UIKit.button("Pagar 2 almas: uma relíquia", func() -> void:
		run.souls -= 2
		show_relic(run.gain_relic()), 360)
	relic.disabled = run.souls <= 2 or run.relics.size() >= CharacterDB.RELICS.size()
	box.add_child(relic)
	var card := UIKit.button("Pagar 1 alma: 1 de 4 cartas", func() -> void:
		run.souls -= 1
		show_card_deal(), 360)
	card.disabled = run.souls <= 1
	box.add_child(card)
	box.add_child(UIKit.button("Ir embora", _next, 360))


func show_relic(relic: String) -> void:
	var box := _page("mercador", 16, CENTER, 0.4)
	_heading(box, "Negócio fechado")
	_relic_line(box, relic)
	box.add_child(UIKit.button("Seguir viagem", _next))


func show_card_deal() -> void:
	var box := _page("mercador", 14, CENTER, 0.5)
	_heading(box, "Escolha uma carta")
	_offer(box, run.reward_cards(4))


func show_end(won: bool) -> void:
	Sfx.music("menu" if won else "derrota")
	Sfx.play("victory" if won else "defeat", 0.0, 0.0)
	var box := _page("saloon" if won else "cemiterio", 12, CENTER, 0.42)
	box.add_child(UIKit.label("O Barão caiu" if won else "Você virou munição", UIKit.SHOUT, UIKit.SOUL if won else UIKit.BLOOD))
	var row := _row(box, 26)
	var face := UIKit.portrait(run.hero, 320)
	if not won:
		face.modulate = Color(0.72, 0.62, 0.68)
	row.add_child(face)
	var sheet := UIKit.paper(620)
	sheet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sheet)
	sheet.add_child(UIKit.print_label(str(CharacterDB.HEROES[run.hero]["ending"]) if won else CharacterDB.DEFEAT, 510))
	box.add_child(UIKit.label("Etapas vencidas: %d de %d" % [run.stage, RunState.STAGES.size()], UIKit.BODY, UIKit.BRASS))
	var buttons := _row(box, 14)
	buttons.add_child(UIKit.button("Nova jornada", show_heroes.bind(run.hero)))
	buttons.add_child(UIKit.button("Menu", show_menu))


# --- Apoio ---

func _next() -> void:
	run.advance()
	show_path()


## Troca a tela; a tinta cobre o corte e se recolhe.
func _swap(next: Control) -> void:
	if screen:
		screen.queue_free()
	screen = next
	screen.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(screen)
	if veil_tween:
		veil_tween.kill()
	veil_tween = create_tween()
	veil_tween.tween_method(func(v: float) -> void:
		(veil.material as ShaderMaterial).set_shader_parameter("cover", v), 0.86, 0.0, 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not screen is DuelScreen:
		_focus_first.call_deferred()


## Toda tela abre com um controle em foco, para jogar sem mouse.
func _focus_first() -> void:
	for b: Button in screen.find_children("*", "Button", true, false):
		if not b.disabled:
			b.grab_focus(true)
			return


## Tela comum sobre um lugar da cidade ("" mantém o atual), com a coluna no lado pedido.
func _page(place: String, separation: int, side := CENTER, shade_alpha := 0.5) -> VBoxContainer:
	backdrop.go(place)
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.022, 0.04, shade_alpha)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 72 if side == LEFT else 0)
	margin.add_theme_constant_override("margin_right", 72 if side == RIGHT else 0)
	page.add_child(margin)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if side == CENTER else (Control.SIZE_SHRINK_BEGIN if side == LEFT else Control.SIZE_SHRINK_END)
	box.add_theme_constant_override("separation", separation)
	margin.add_child(box)
	_swap(page)
	return box


## Encontro na estrada: o lugar ocupa a tela e a conversa fica num painel lateral.
func _side_panel(place: String, side: int, title: String, line: String) -> VBoxContainer:
	var box := _panel(_page(place, 0, side, 0.0), 450, 10)
	_heading(box, title, 330)
	box.add_child(UIKit.label(line, UIKit.NOTE, UIKit.BRASS, 370))
	box.add_child(_soul_row())
	box.add_child(_gap(4))
	return box


## Título com o traço de pincel que assina todas as telas.
func _heading(parent: Control, text: String, width := 420) -> void:
	parent.add_child(UIKit.label(text, UIKit.TITLE))
	parent.add_child(UIKit.image("ui/traco.png", Vector2(width, 10), Color("8c2f45")))


## Nome próprio em letra gótica pequena.
func _name(text: String, color := UIKit.BONE) -> Label:
	var l := UIKit.label(text, UIKit.TITLE, color)
	l.add_theme_font_size_override("font_size", 28)
	return l


func _row(parent: Control, separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", separation)
	parent.add_child(row)
	return row


func _panel(parent: Control, width: int, separation := 6) -> VBoxContainer:
	var panel := UIKit.panel(width)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", separation)
	panel.add_child(col)
	return col


## Cartas à escolha, com o efeito escrito embaixo.
func _offer(parent: Control, ids: Array[String]) -> void:
	var row := _row(parent, 14)
	for id in ids:
		var col := _panel(row, 270)
		(col.get_parent() as Control).size_flags_vertical = Control.SIZE_FILL
		col.alignment = BoxContainer.ALIGNMENT_BEGIN
		var card := CardView.new(id)
		card.pressed.connect(func() -> void:
			Sfx.play("card")
			run.deck.append(id)
			_next())
		col.add_child(card)
		col.add_child(_gap(4))
		var title := _name(CardDB.title(id), CardDB.suit_color(CardDB.suit(id)).lightened(0.15))
		title.add_theme_font_size_override("font_size", 25)
		col.add_child(title)
		col.add_child(UIKit.label(CardDB.text(id), UIKit.BODY, UIKit.BONE, 220))


func _card_grid(parent: Control, ids: Array[String], on_pick: Callable) -> Label:
	var grid := GridContainer.new()
	grid.columns = clampi(ceili(ids.size() / 2.0), 5, 7)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var caption := UIKit.label("Passe por uma carta para ler.", UIKit.BODY, UIKit.BONE, 1000)
	caption.custom_minimum_size.y = 54
	if ids.size() > 14:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(7 * (CardView.CARD_SIZE.x + 12) + 34, 396)
		scroll.follow_focus = true
		var pad := MarginContainer.new()
		for side: String in ["left", "top", "bottom"]:
			pad.add_theme_constant_override("margin_" + side, 14)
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
	var panel := UIKit.plate(0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	parent.add_child(panel)
	var row := _row(panel, 18)
	row.add_child(UIKit.icon(id, 72))
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	row.add_child(col)
	for l: Label in [_name("Relíquia: %s" % CharacterDB.RELICS[id]["name"], UIKit.BRASS),
			UIKit.label(str(CharacterDB.RELICS[id]["text"]))]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		col.add_child(l)


func _gap(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	return c
