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
var run_open := false
var sins_pick := 0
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
	Profile.load_file()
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
	if run_open:
		_keep()
		col.add_child(UIKit.label("A jornada fica salva. Você continua deste ponto.", UIKit.NOTE, UIKit.MUTED, 320))
	col.add_child(UIKit.button("Sair do jogo", _quit, 300))
	first.grab_focus()


func close_pause() -> void:
	get_tree().paused = false
	pause_menu.queue_free()
	pause_menu = null
	screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	_focus_first()


func show_menu() -> void:
	_keep()
	run_open = false
	run = null
	var saved := SaveGame.read()
	Sfx.music("menu")
	var box := _page("rua", 7, LEFT, 0.12)
	var hero := UIKit.portrait("pistoleiro", 600)
	hero.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 56)
	screen.add_child(hero)
	screen.move_child(hero, 1)
	box.add_child(UIKit.image("ui/letreiro.webp", Vector2(500, 213)))
	box.add_child(UIKit.label("Seis almas no tambor. Uma mesa no fim da rua.", UIKit.NOTE, UIKit.BONE))
	box.add_child(_gap(8))
	var doors: Array[Array] = [["Nova jornada", show_intro], ["Desafios", show_challenges], ["Recordes", show_records],
		["Como jogar", show_rules], ["Créditos", show_credits], ["Sair", _quit]]
	if saved:
		box.add_child(UIKit.button("Continuar jornada", resume_run, 352))
		box.add_child(UIKit.label(_saved_text(saved), UIKit.NOTE, UIKit.SOUL))
	else:
		box.add_child(UIKit.button("Nova jornada", show_intro, 352))
		doors.pop_front()
	var pair: HBoxContainer
	for i in doors.size():
		if i % 2 == 0:
			pair = _row(box, 8)
		pair.add_child(UIKit.button(doors[i][0], doors[i][1], 172))
	box.add_child(_gap(4))
	var row := _row(box, 4)
	_option(row, func() -> String: return "Volume: %d%%" % roundi(Settings.volume * 100), _cycle_volume)
	_option(row, func() -> String: return "Tremor: %s" % ("sim" if Settings.shake else "não"),
		func() -> void: Settings.shake = not Settings.shake)
	_option(row, func() -> String: return "Grão: %s" % ("sim" if Settings.grain else "não"), _toggle_grain)
	_option(row, func() -> String: return "Tempo: %s" % ("livre" if Settings.clock == 0 else "%d s" % Settings.clock),
		func() -> void: Settings.clock = Settings.CLOCKS[(Settings.CLOCKS.find(Settings.clock) + 1) % Settings.CLOCKS.size()])
	if Profile.best() > 0:
		box.add_child(UIKit.label("Recorde: %d pontos" % Profile.best(), UIKit.BODY, UIKit.BRASS))
	box.add_child(UIKit.label("Esc: pausa      F11: tela cheia ou janela", UIKit.NOTE, UIKit.MUTED))


## Botão de preferência: muda, grava e atualiza o próprio texto.
func _option(row: Control, read: Callable, change: Callable) -> void:
	var b := UIKit.button(read.call(), change, 134)
	b.add_theme_font_size_override("font_size", 19)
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
	var box := _page("saloon", 4, CENTER, 0.55)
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
		"Os naipes na mão de cada um ficam à vista. O rival também lê os seus hábitos.",
		"Um golpe tira no máximo 3 almas. A partir da rodada 10, todo golpe tira 1 a mais.",
		"Óbolos compram cartas, relíquias e itens. Itens são usados no duelo, antes de sacar.",
		"O pavio marca o tempo da rodada. Se ele acabar, a sua carta sai sozinha.",
		"Veneno e espinhos nunca tiram a última alma.",
		"Vencer sem perder almas, ou em poucas rodadas, rende mais pontos.",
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
	var play := UIKit.button("Jogar com %s" % h["name"], show_builder.bind(id), 340)
	play.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(play)


## Começa uma jornada. Só existe uma por vez: se houver outra salva, pergunta antes.
func start_run(hero: String, seed_value := randi(), sins := 0, daily := false, deck: Array[String] = []) -> void:
	var old := SaveGame.read()
	if old and (old.daily or not old.path.is_empty()):
		_ask_to_drop(old, func() -> void:
			Profile.close_run(old, false)
			SaveGame.erase()
			start_run(hero, seed_value, sins, daily, deck))
		return
	run = RunState.new()
	run.start(hero, seed_value, sins, deck)
	run.daily = daily
	if daily:
		Profile.spend_daily(Profile.today())
	run_open = true
	show_path()


func _ask_to_drop(old: RunState, on_yes: Callable) -> void:
	var col := _panel(_page("cemiterio", 0, CENTER, 0.6), 640, 10)
	_heading(col, "Há uma jornada em andamento")
	col.add_child(UIKit.face(old.hero, 130))
	col.add_child(UIKit.label(_saved_text(old), UIKit.BODY, UIKit.SOUL))
	col.add_child(UIKit.label("Começar outra encerra esta como derrota.", UIKit.BODY, UIKit.BONE, 540))
	col.add_child(UIKit.button("Continuar a que está salva", resume_run, 380))
	col.add_child(UIKit.button("Desistir dela e começar outra", on_yes, 380))
	col.add_child(UIKit.button("Voltar ao menu", show_menu, 380))


func _saved_text(saved: RunState) -> String:
	return "%s, %s, %d pontos" % [CharacterDB.HEROES[saved.hero]["name"],
		str(CharacterDB.NIGHTS[saved.stage]["name"]).to_lower(), saved.score]


## Volta ao ponto exato em que a jornada parou, até no meio de um duelo.
func resume_run() -> void:
	run = SaveGame.read()
	if run == null:
		show_menu()
		return
	run_open = true
	if run.path.size() == run.stage:
		show_path()
	elif not run.paid.is_empty():
		show_reward(run.paid)
	elif run.here()["kind"] == "fogueira":
		show_campfire()
	elif run.here()["kind"] == "mercador":
		if run.stock.is_empty():
			run.open_shop()
		show_merchant()
	else:
		start_duel()


## Montar o baralho: a coleção à esquerda, as dez cartas escolhidas à direita.
func show_builder(hero: String, on_done := Callable(), on_back := Callable()) -> void:
	var deck := Profile.deck_of(hero)
	var box := _page("saloon", 6, CENTER, 0.66)
	_heading(box, "O baralho de %s" % CharacterDB.HEROES[hero]["name"], 560)
	var row := _row(box, 16)
	var grid := GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 3)
	row.add_child(grid)
	var sheet := UIKit.plate(270)
	sheet.custom_minimum_size.y = 420
	row.add_child(sheet)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 1)
	sheet.add_child(list)
	var caption := UIKit.label("", UIKit.BODY, UIKit.BONE, 1180)
	caption.custom_minimum_size.y = 58
	box.add_child(caption)
	var tags := {}
	var go := UIKit.button("Usar este baralho", func() -> void:
		Profile.keep_deck(hero, deck)
		if on_done.is_valid():
			on_done.call()
		else:
			show_sins(hero), 300)

	var refresh := func(again: Callable, at: int) -> void:
		for c in list.get_children():
			list.remove_child(c)
			c.queue_free()
		var problem := CardDB.deck_problem(deck)
		list.add_child(_name("%d de %d cartas" % [deck.size(), CardDB.DECK_SIZE]))
		list.add_child(UIKit.label("Peso %d de %d" % [CardDB.deck_weight(deck), CardDB.MAX_WEIGHT], UIKit.BODY, UIKit.BRASS))
		var rows: Array[Button] = []
		for id: String in CardDB.CARDS:
			var n := deck.count(id)
			tags[id].text = "Peso %d%s" % [CardDB.weight(id), "" if n == 0 else "   x%d" % n]
			tags[id].add_theme_color_override("font_color", UIKit.SOUL if n > 0 else UIKit.MUTED)
			if n == 0:
				continue
			var b := UIKit.button("%s%s" % [CardDB.title(id), "" if n == 1 else "  x%d" % n], func() -> void: pass, 240)
			b.custom_minimum_size.y = 31
			b.add_theme_font_size_override("font_size", 19)
			for state: String in ["normal", "hover", "pressed"]:
				b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", CardDB.suit_color(CardDB.suit(id)).lightened(0.15))
			var place := rows.size()
			b.pressed.connect(func() -> void:
				deck.erase(id)
				Sfx.play("card", -3.0)
				caption.text = "%s saiu do baralho." % CardDB.title(id)
				again.call(again, place))
			rows.append(b)
			list.add_child(b)
		list.add_child(UIKit.label("Clique para tirar." if problem == "" else problem, UIKit.NOTE,
			UIKit.MUTED if problem == "" else UIKit.BLOOD.lightened(0.2), 230))
		go.disabled = problem != ""
		if at >= 0 and not rows.is_empty():
			rows[mini(at, rows.size() - 1)].grab_focus()

	for s in 3:
		for id: String in CardDB.CARDS:
			if CardDB.suit(id) != s:
				continue
			var owned := Profile.owns(id)
			var cell := VBoxContainer.new()
			cell.add_theme_constant_override("separation", 0)
			grid.add_child(cell)
			var b := Button.new()
			b.custom_minimum_size = Vector2(82, 114)
			for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
				b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
			var face := CardFace.new(CardArt.face(id), Vector2(82, 114))
			face.lively = owned
			face.dim = 0.0 if owned else 1.0
			b.add_child(face)
			cell.add_child(b)
			var tag := UIKit.label("", UIKit.NOTE, UIKit.MUTED)
			tag.add_theme_font_size_override("font_size", 16)
			cell.add_child(tag)
			tags[id] = tag
			b.mouse_entered.connect(func() -> void: b.grab_focus(true))
			b.focus_exited.connect(func() -> void: face.glow = 0.0)
			b.focus_entered.connect(func() -> void:
				face.glow = 0.7
				var about := CardDB.text(id).replace("\n", ". ")
				caption.text = "%s. %s, calibre %d, arranca %d.\n%s" % [CardDB.title(id), CardDB.SUIT_NAMES[s],
					CardDB.val(id, "cal"), CardDB.val(id, "dmg"),
					(about if about != "" else "Sem efeito especial.") if owned else "Trancada: ganhe ou compre esta carta numa jornada para usar aqui."])
			b.pressed.connect(func() -> void:
				var no := CardDB.refuse(deck, id) if owned else "Trancada: ganhe ou compre esta carta numa jornada para usar aqui."
				if no != "":
					Sfx.play("clash", -10.0)
					caption.text = no
					return
				deck.append(id)
				Sfx.play("card")
				refresh.call(refresh, -1))
	refresh.call(refresh, -1)
	var help: String = "Escolha %d cartas. Pelo menos %d de cada naipe, até %d iguais, e peso até %d.\nCartas ganhas ou compradas nas jornadas entram na coleção." % [
		CardDB.DECK_SIZE, CardDB.MIN_SUIT, CardDB.MAX_COPIES, CardDB.MAX_WEIGHT]
	caption.set_deferred("text", help)
	var buttons := _row(box, 12)
	buttons.add_child(go)
	buttons.add_child(UIKit.button("Baralho padrão", func() -> void:
		deck.assign(CharacterDB.hero_deck(hero))
		refresh.call(refresh, -1)
		caption.text = help, 240))
	buttons.add_child(UIKit.button("Voltar", on_back if on_back.is_valid() else show_heroes.bind(hero), 180))
	go.grab_focus.call_deferred(true)



## O mapa: o boneco anda até a parada escolhida, e só então a cena muda.
func show_path() -> void:
	_keep()
	Sfx.music("mapa")
	backdrop.go("trilha")
	var map := TrailMap.new(run)
	_swap(map)

	var head := VBoxContainer.new()
	head.add_theme_constant_override("separation", -2)
	head.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	head.grow_horizontal = Control.GROW_DIRECTION_BOTH
	head.offset_top = 6
	head.z_index = 4
	map.add_child(head)
	var night := CharacterDB.NIGHTS[run.stage]
	head.add_child(UIKit.label(night["name"], UIKit.TITLE))
	head.add_child(UIKit.label(night["text"], UIKit.NOTE, UIKit.BONE))
	for l: Label in head.get_children():
		l.add_theme_constant_override("outline_size", 10)
		l.add_theme_color_override("font_outline_color", Color(0.06, 0.035, 0.06, 0.85))

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	foot.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	foot.grow_horizontal = Control.GROW_DIRECTION_BOTH
	foot.grow_vertical = Control.GROW_DIRECTION_BEGIN
	foot.offset_bottom = -10
	map.add_child(foot)
	foot.add_child(_status())
	var info := UIKit.plate(640)
	info.custom_minimum_size.y = 146
	foot.add_child(info)
	map.looked.connect(func(n: int, lane: int) -> void: _describe_stop(info, n, lane))
	map.arrived.connect(_enter_stop)


## Canto do mapa: almas, óbolos, pontos, bolsos e baralho.
func _status() -> Control:
	var bar := UIKit.plate(560)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 5)
	bar.add_child(col)
	var top := _row(col, 14)
	top.add_child(_soul_row())
	top.add_child(_purse())
	top.add_child(UIKit.label("%d pontos" % run.score, UIKit.BODY, UIKit.BONE))
	var mid := _row(col, 5)
	if run.relics.is_empty() and run.items.is_empty():
		mid.add_child(UIKit.label("Bolsos vazios", UIKit.NOTE, UIKit.MUTED))
	for r in run.relics + run.items:
		var about: Dictionary = CharacterDB.RELICS.get(r, CharacterDB.ITEMS.get(r, {}))
		var icon := UIKit.icon(r, 38 if run.relics.size() + run.items.size() < 12 else 29)
		icon.mouse_filter = Control.MOUSE_FILTER_STOP
		icon.tooltip_text = "%s: %s" % [about["name"], about["text"]]
		mid.add_child(icon)
	var low := _row(col, 12)
	var deck := UIKit.button("Baralho (%d)" % run.deck.size(), show_deck, 170)
	deck.custom_minimum_size.y = 40
	low.add_child(deck)
	low.add_child(UIKit.label("%s   %s" % [_sins_text(run.sins), run.code()], UIKit.BODY, UIKit.MUTED))
	return bar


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
	if not (run.relics + run.items).is_empty():
		var row := _row(box, 10)
		for r in run.relics + run.items:
			var about: Dictionary = CharacterDB.RELICS.get(r, CharacterDB.ITEMS.get(r, {}))
			var icon := UIKit.icon(r, 44)
			icon.mouse_filter = Control.MOUSE_FILTER_STOP
			icon.focus_mode = Control.FOCUS_ALL
			icon.pivot_offset = Vector2(22, 22)
			var read := func() -> void:
				caption.text = "%s\n%s" % [about["name"], about["text"]]
				icon.scale = Vector2(1.25, 1.25)
			var rest := func() -> void: icon.scale = Vector2.ONE
			icon.mouse_entered.connect(read)
			icon.focus_entered.connect(read)
			icon.mouse_exited.connect(rest)
			icon.focus_exited.connect(rest)
			row.add_child(icon)
	box.add_child(UIKit.button("Voltar", show_path))


func start_duel() -> void:
	var enemy: String = run.here()["enemy"]
	Sfx.music("duelo" if run.here()["kind"] == "duelo" else "chefe")
	backdrop.go(Backdrop.PLACES[enemy], true)
	var view := DuelScreen.new()
	view.setup(run.make_duel(), run.hero, enemy, run.enemy_skill(enemy), run.rival_seed())
	view.time_limit = 45.0 if run.daily else float(Settings.clock)
	if not run.fight.is_empty():
		view.resume(run.fight)
		if view.duel.is_over():
			_on_duel_finished(view.duel.fighters[1].souls <= 0, view)
			view.free()
			return
	view.changed.connect(func() -> void:
		run.fight = view.snapshot()
		SaveGame.write(run))
	view.finished.connect(_on_duel_finished.bind(view))
	_swap(view)


func _on_duel_finished(won: bool, view: DuelScreen) -> void:
	if not won:
		show_end(false)
		return
	var paid := run.settle(view.duel)
	if run.here()["kind"] == "chefe":
		run.advance()
		show_end(true)
		return
	show_reward(paid)


func show_reward(paid: Dictionary) -> void:
	Sfx.music("mapa")
	Sfx.play("coin")
	var box := _page("", 6, CENTER, 0.5)
	_keep()
	_heading(box, "O corpo ainda está quente")
	var gains := _row(box, 18)
	gains.add_child(_soul_row())
	gains.add_child(UIKit.icon("obolo", 32))
	gains.add_child(_name("+%d" % paid["coins"], UIKit.BRASS))
	gains.add_child(_name("+%d pontos" % paid["points"], UIKit.SOUL))
	var why: Array[String] = []
	for l: Array in paid["lines"]:
		why.append("%s %d" % [l[0], l[1]])
	box.add_child(UIKit.label(",  ".join(why), UIKit.NOTE, UIKit.BONE))
	_relic_line(box, paid["relic"])
	box.add_child(UIKit.label("Leve uma carta. Ela também entra na sua coleção.", UIKit.BODY, UIKit.BRASS))
	_offer(box, run.reward_cards())
	box.add_child(UIKit.button("Não levar nada", _next))


func show_campfire() -> void:
	var box := _side_panel("fogueira", RIGHT, "Fogueira", "O fogo não aquece, mas afasta o que anda lá fora.")
	box.add_child(UIKit.button("Dormir: recupera %d almas" % run.campfire_heal(), func() -> void:
		run.heal(run.campfire_heal())
		_next(), 360))
	var burn := UIKit.button("Queimar uma carta", show_burn, 360)
	burn.disabled = not run.can_remove_card()
	box.add_child(burn)


func show_burn() -> void:
	_pick_card("fogueira", "O que vai para o fogo?", run.deck, func(i: int) -> void:
		run.deck.remove_at(i)
		_next(), show_campfire)


func show_merchant() -> void:
	var box := _page("mercador", 7, CENTER, 0.55)
	_fill_shop(box, 0, "“Não aceito ouro. Ouro não grita. Traga a moeda que fechou os olhos de alguém.”")


func show_end(won: bool) -> void:
	run_open = false
	SaveGame.erase()
	var result := Profile.close_run(run, won)
	Sfx.music("menu" if won else "derrota")
	Sfx.play("victory" if won else "defeat", 0.0, 0.0)
	var box := _page("saloon" if won else "cemiterio", 8, CENTER, 0.42)
	box.add_child(UIKit.label("O Barão caiu" if won else "Você virou munição", UIKit.SHOUT, UIKit.SOUL if won else UIKit.BLOOD))
	var row := _row(box, 26)
	var face := UIKit.portrait(run.hero, 300)
	if not won:
		face.modulate = Color(0.72, 0.62, 0.68)
	row.add_child(face)
	var sheet := UIKit.paper(620)
	sheet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sheet)
	sheet.add_child(UIKit.print_label(str(CharacterDB.HEROES[run.hero]["ending"]) if won else CharacterDB.DEFEAT, 510))
	var points := _row(box, 18)
	points.add_child(UIKit.label("%d pontos" % run.score, UIKit.TITLE, UIKit.BRASS))
	var news: Array[String] = ["Noites vencidas: %d de %d, %s" % [run.stage, RunState.NIGHTS.size(), _sins_text(run.sins)]]
	if result["record"]:
		news.append("Novo recorde!")
	elif result["place"] > 0:
		news.append("%dº lugar nos seus recordes" % result["place"])
	if Profile.streak > 1:
		news.append("%d vitórias seguidas" % Profile.streak)
	if result["unlocked"] > 0:
		news.append("Pecado liberado: %s" % CharacterDB.SINS[result["unlocked"] - 1]["name"])
	points.add_child(UIKit.label("\n".join(["%s" % news[0], ",  ".join(news.slice(1))]).strip_edges(), UIKit.BODY, UIKit.BONE))
	var buttons := _row(box, 14)
	buttons.add_child(UIKit.button("Nova jornada", show_heroes.bind(run.hero)))
	var share := UIKit.button("Copiar desafio: %s" % run.code(), func() -> void: pass, 360)
	share.add_theme_font_override("font", UIKit.BODY_FONT)
	share.add_theme_font_size_override("font_size", 22)
	share.pressed.connect(func() -> void:
		DisplayServer.clipboard_set("Fiz %d pontos em Arcane Showdown. Tente me vencer: Desafios, código %s" % [run.score, run.code()])
		share.text = "Copiado!")
	buttons.add_child(share)
	buttons.add_child(UIKit.button("Menu", show_menu, 160))


## Grava a jornada como está. Fechar o jogo ou ir ao menu não perde nada.
func _keep() -> void:
	if not run_open:
		return
	if screen is DuelScreen and run.paid.is_empty():
		run.fight = (screen as DuelScreen).snapshot()
	SaveGame.write(run)


func _quit() -> void:
	_keep()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_keep()


## Dificuldade: cada pecado se soma aos anteriores e paga mais pontos.
func show_sins(hero: String) -> void:
	sins_pick = mini(sins_pick, Profile.unlocked)
	var box := _page("igreja", 8, CENTER, 0.55)
	_heading(box, "Quantos pecados você carrega?", 560)
	box.add_child(UIKit.label("Eles se somam. Cada um rende 15% a mais de pontos.", UIKit.NOTE, UIKit.BONE))
	var row := _row(box, 8)
	var list := _panel(box, 760, 3)
	var go := UIKit.button("", func() -> void: start_run(hero, randi(), sins_pick, false, Profile.deck_of(hero)), 340)
	var lines: Array[Label] = []
	for sin in CharacterDB.SINS:
		var l := UIKit.label("", UIKit.BODY, UIKit.BONE)
		l.custom_minimum_size = Vector2(690, 31)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lines.append(l)
		list.add_child(l)
	var marks: Array[Button] = []
	var show := func() -> void:
		for i in lines.size():
			var on := i < sins_pick
			var open := i < Profile.unlocked
			lines[i].text = "%d. %s: %s" % [i + 1, CharacterDB.SINS[i]["name"], CharacterDB.SINS[i]["text"]] if open \
				else "%d. Vença com %d para revelar." % [i + 1, i]
			lines[i].add_theme_color_override("font_color", UIKit.BLOOD.lightened(0.2) if on else (UIKit.MUTED if open else Color("6b6070")))
		for i in marks.size():
			marks[i].set_pressed_no_signal(i == sins_pick)
		go.text = "Entrar sem pecados" if sins_pick == 0 else ("Entrar com 1 pecado" if sins_pick == 1 else "Entrar com %d pecados" % sins_pick)
	for i in CharacterDB.SINS.size() + 1:
		var b := UIKit.button(str(i), func() -> void:
			sins_pick = i
			show.call(), 84)
		b.toggle_mode = true
		b.disabled = i > Profile.unlocked
		if b.disabled:
			b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("focus", UIKit.frame("foco", Vector2(30, 20), Vector2(26, 7)))
		marks.append(b)
		row.add_child(b)
	show.call()
	box.add_child(_gap(2))
	var buttons := _row(box, 14)
	buttons.add_child(go)
	buttons.add_child(UIKit.button("Voltar", show_builder.bind(hero), 200))
	marks[sins_pick].grab_focus.call_deferred(true)


## Duas formas de competir sem internet: a jornada do dia e o código de um amigo.
func show_challenges() -> void:
	var box := _page("cemiterio", 12, CENTER, 0.5)
	_heading(box, "Desafios")
	var row := _row(box, 24)

	var date := Profile.today()
	var plan := RunState.daily_plan(date)
	var used := Profile.daily_date == date
	var day := _panel(row, 520, 7)
	day.add_child(_name("O Ritual do Dia", UIKit.BRASS))
	day.add_child(UIKit.face(plan["hero"], 130))
	day.add_child(UIKit.label("%s, %s" % [CharacterDB.HEROES[plan["hero"]]["name"], ("com " if plan["sin"] > 0 else "") + _sins_text(plan["sin"])], UIKit.BODY))
	day.add_child(UIKit.label("O mesmo mapa, os mesmos rivais e a mesma loja para todo mundo que jogar hoje. O baralho é o padrão do personagem, e só a primeira tentativa vale.",
		UIKit.BODY, UIKit.MUTED, 440))
	if used:
		day.add_child(UIKit.label("Sua tentativa de hoje: %s" % ("%d pontos" % Profile.daily_score if Profile.daily_score >= 0 else "abandonada"),
			UIKit.BODY, UIKit.SOUL, 440))
	day.add_child(UIKit.button("Treinar de novo" if used else "Começar o Ritual", func() -> void:
		start_run(plan["hero"], plan["seed"], plan["sin"], not used), 320))

	var duel := _panel(row, 520, 7)
	duel.add_child(_name("Código de um amigo", UIKit.BRASS))
	duel.add_child(UIKit.label("Toda jornada tem um código, mostrado no mapa e no final. Quem digitar o mesmo código enfrenta o mesmo caminho, com o mesmo personagem e o baralho que quiser. Vence quem fizer mais pontos.",
		UIKit.BODY, UIKit.MUTED, 440))
	var field := LineEdit.new()
	field.placeholder_text = "10-ABCDEF"
	field.max_length = 12
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(320, 54)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field.add_theme_font_override("font", UIKit.BODY_FONT)
	field.add_theme_font_size_override("font_size", 32)
	field.add_theme_stylebox_override("normal", UIKit.frame("tarja", Vector2(20, 20), Vector2(18, 6)))
	field.add_theme_stylebox_override("focus", UIKit.frame("foco", Vector2(30, 20), Vector2(18, 6)))
	duel.add_child(field)
	var answer := UIKit.label("", UIKit.BODY, UIKit.BLOOD.lightened(0.15), 440)
	answer.custom_minimum_size.y = 30
	var go := func() -> void:
		var found := RunState.read_code(field.text)
		if found.is_empty():
			answer.text = "Esse código não existe. Confira as letras."
		else:
			show_builder(found["hero"], func() -> void:
				start_run(found["hero"], found["seed"], found["sin"], false, Profile.deck_of(found["hero"])), show_challenges)
	field.text_submitted.connect(func(_t: String) -> void: go.call())
	duel.add_child(UIKit.button("Aceitar o desafio", go, 320))
	duel.add_child(answer)
	box.add_child(UIKit.button("Voltar", show_menu))


func _sins_text(n: int) -> String:
	return "sem pecados" if n == 0 else ("1 pecado" if n == 1 else "%d pecados" % n)


func show_records() -> void:
	var box := _page("cemiterio", 10, CENTER, 0.55)
	_heading(box, "Recordes")
	var sheet := _panel(box, 1120, 4)
	if Profile.table.is_empty():
		sheet.add_child(UIKit.label("Nenhum nome gravado ainda. O primeiro pode ser o seu.", UIKit.BODY, UIKit.BONE, 900))
	else:
		var grid := GridContainer.new()
		grid.columns = 6
		grid.add_theme_constant_override("h_separation", 34)
		grid.add_theme_constant_override("v_separation", 5)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sheet.add_child(grid)
		for title: String in ["", "Pontos", "Personagem", "Pecados", "Fim", "Código"]:
			grid.add_child(UIKit.label(title, UIKit.NOTE, UIKit.BRASS))
		for i in Profile.table.size():
			var r := Profile.table[i]
			var tint := UIKit.SOUL if r["won"] else UIKit.BONE
			grid.add_child(_name("%d" % (i + 1), UIKit.BRASS))
			grid.add_child(_name(str(r["score"]), tint))
			for text: String in [str(CharacterDB.HEROES[r["hero"]]["name"]), str(r["sin"]),
					"Venceu o Barão" if r["won"] else "Caiu na noite %d" % r["night"], str(r["code"])]:
				grid.add_child(UIKit.label(text + ("  (do dia)" if r.get("daily", false) and text == r["code"] else ""), UIKit.BODY, tint))
	box.add_child(UIKit.label("Jornadas: %d      Vitórias: %d      Vitórias seguidas: %d      Melhor sequência: %d" % [
		Profile.runs, Profile.wins, Profile.streak, Profile.best_streak], UIKit.BODY, UIKit.BRASS))
	box.add_child(UIKit.button("Voltar", show_menu))


## Quem espera na parada, quanto aguenta e o que ela paga.
func _describe_stop(info: Control, night: int, lane: int) -> void:
	for c in info.get_children():
		info.remove_child(c)
		c.queue_free()
	var node: Dictionary = run.map[night][lane]
	var kind: String = node["kind"]
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 1)
	info.add_child(col)
	var tint := UIKit.BRASS
	if kind in ["elite", "chefe"]:
		tint = UIKit.BLOOD.lightened(0.15)
	elif kind == "mercador":
		tint = UIKit.ARCANE
	var top := _row(col, 14)
	var lines: Array[String] = []
	if node.has("enemy"):
		var id: String = node["enemy"]
		var e: Dictionary = CharacterDB.ENEMIES[id]
		top.add_child(_name(str(e["name"])))
		var count := HBoxContainer.new()
		count.add_theme_constant_override("separation", 1)
		for i in run.enemy_souls(id, night):
			count.add_child(UIKit.icon("caveira", 26, UIKit.SOUL))
		top.add_child(count)
		top.add_child(UIKit.label("Revanche" if run.is_rematch(id) else KIND_NAMES[kind], UIKit.NOTE, tint))
		lines.append(str(e["hint"]) + (" Voltou da cova mais forte." if run.is_rematch(id) else ""))
		var coins: int = RunState.COINS[kind] + (RunState.REMATCH_COINS if run.is_rematch(id) else 0)
		match kind:
			"duelo": lines.append("Prêmio: uma carta e %d óbolos" % coins)
			"elite": lines.append("Prêmio: uma relíquia, uma carta e %d óbolos" % coins)
			_: lines.append("Prêmio: todas as almas da cidade")
	elif kind == "fogueira":
		top.add_child(_name(KIND_NAMES[kind]))
		lines.append("Recupere almas ou queime uma carta.")
	else:
		top.add_child(_name(KIND_NAMES[kind]))
		lines.append("Cartas, relíquias, itens, cura e forja. Paga-se em óbolos.")
	for i in lines.size():
		col.add_child(UIKit.label(lines[i], UIKit.BODY, UIKit.SOUL if i == 1 else UIKit.BONE, 590))


func _enter_stop(lane: int) -> void:
	var node := run.enter(lane)
	_keep()
	match node["kind"]:
		"fogueira": show_campfire()
		"mercador":
			run.open_shop()
			show_merchant()
		_: start_duel()


func _purse() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(UIKit.icon("obolo", 32))
	row.add_child(_name(str(run.coins), UIKit.BRASS))
	return row


## Escolher uma carta do baralho para fazer algo com ela.
func _pick_card(place: String, title: String, ids: Array[String], on_pick: Callable, back: Callable) -> void:
	var box := _page(place, 8, CENTER, 0.6)
	_heading(box, title)
	_card_grid(box, ids, on_pick)
	box.add_child(UIKit.button("Voltar", back))


## Monta a carroça de novo a cada negócio, sem trocar de tela. at: mercadoria que fica em foco.
func _fill_shop(box: Control, at: int, line: String) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	_keep()
	_heading(box, "Vendedor de Almas")
	var wallet := _row(box, 18)
	wallet.add_child(_purse())
	wallet.add_child(_soul_row())
	wallet.add_child(UIKit.label("Bolso: %d de %d itens" % [run.items.size(), RunState.MAX_ITEMS], UIKit.BODY, UIKit.BONE))
	var caption := UIKit.label(line, UIKit.BODY, UIKit.BONE, 1080)
	caption.custom_minimum_size.y = 52
	var wares: Array[Button] = []
	var shelf := _row(box, 10)
	var small := _row(box, 10)
	for i in run.stock.size():
		var offer := run.stock[i]
		var id: String = offer["id"]
		var about: Dictionary = CharacterDB.RELICS.get(id, CharacterDB.ITEMS.get(id, {}))
		var title: String = about.get("name", "")
		var text: String = about.get("text", "")
		var pic: Control
		var box_size := Vector2(152, 128)
		match offer["type"]:
			"carta":
				title = CardDB.title(id)
				text = "%s. %s" % [CardDB.SUIT_NAMES[CardDB.suit(id)], CardDB.text(id).replace("\n", ". ")]
				if CardDB.is_forged(id):
					text += " Forjada: +1 de calibre."
				pic = CardFace.new(CardArt.face(id))
				box_size = Vector2(158, 236)
			"reliquia":
				text = "Relíquia. " + text
				pic = UIKit.icon(id, 104)
				box_size = Vector2(178, 236)
			"item":
				text = "Item de uma vez só. " + text
				pic = UIKit.icon(id, 56)
		var sold: bool = offer.get("sold", false)
		var deny := "Já está com você." if sold else ("Seu bolso está cheio." if offer["type"] == "item" and run.items.size() >= RunState.MAX_ITEMS else "Faltam óbolos.")
		wares.append(_ware(small if offer["type"] == "item" else shelf, pic, box_size,
			"" if offer["type"] == "carta" else title, run.price(offer["base"]), run.can_buy(offer), sold,
			func() -> void: caption.text = "%s\n%s" % [title, text],
			func() -> void:
				if run.buy(offer):
					var fresh: bool = offer["type"] == "carta" and Profile.learn(id)
					Sfx.play("coin")
					_fill_shop(box, i, ("%s entrou também na sua coleção." if fresh else "%s: negócio fechado. Ele sorri com dentes que não são dele.") % title)
				else:
					Sfx.play("clash", -10.0)
					caption.text = deny))
	var n := run.stock.size()
	for s: Array in [["curar", "caveira", "Costurar a alma", "Recupera 2 almas agora.", "Suas almas estão inteiras."],
			["forja", "forja", "Forjar uma carta", "Uma carta sua ganha +1 de calibre para sempre.", "Todas as suas cartas já foram forjadas."],
			["fogo", "fogueira", "Queimar uma carta", "Tira uma carta do seu baralho.", "Seu baralho já está no mínimo de %d cartas." % RunState.MIN_DECK]]:
		var service: String = s[0]
		var cost := run.price(RunState.SERVICES[service])
		var tint: Color = {"curar": UIKit.SOUL, "forja": Color.WHITE, "fogo": Color("e39a55")}[service]
		wares.append(_ware(small, UIKit.icon(s[1], 56, tint), Vector2(152, 128), s[2], cost, run.can_serve(service), false,
			func() -> void: caption.text = "%s\n%s" % [s[2], s[3]],
			func() -> void:
				if not run.can_serve(service):
					Sfx.play("clash", -10.0)
					caption.text = "Faltam óbolos." if run.coins < cost else s[4]
				elif service == "curar":
					run.pay_service(service)
					run.heal(2)
					Sfx.play("coin")
					_fill_shop(box, n, "A agulha entra fria. Duas almas voltam a brilhar.")
				else:
					_serve_card(service)))
	box.add_child(caption)
	var row := _row(box, 12)
	var sell := UIKit.button("Vender 1 alma por %d" % RunState.SOUL_WORTH, func() -> void:
		run.sell_soul()
		Sfx.play("soul")
		_fill_shop(box, at, "Ele guarda sua alma num frasco e conta as moedas duas vezes."), 290)
	sell.disabled = not run.can_sell_soul()
	row.add_child(sell)
	var again := UIKit.button("Outras mercadorias: %d" % run.price(RunState.RESTOCK_PRICE), func() -> void:
		run.restock()
		Sfx.play("card")
		_fill_shop(box, 0, "Ele revira a carroça. Alguma coisa lá dentro revira de volta."), 290)
	again.disabled = not run.can_restock()
	row.add_child(again)
	row.add_child(UIKit.button("Ir embora", _next, 200))
	wares[at].grab_focus.call_deferred(true)
	caption.set_deferred("text", line)


## Forja e fogo pedem uma carta. Só cobra depois da escolha.
func _serve_card(service: String) -> void:
	if service == "fogo":
		_pick_card("mercador", "Qual carta ele leva?", run.deck, func(i: int) -> void:
			run.pay_service(service)
			run.deck.remove_at(i)
			show_merchant(), show_merchant)
		return
	var able := run.forgeable()
	var ids: Array[String] = []
	for i in able:
		ids.append(run.deck[i])
	_pick_card("mercador", "Qual carta vai para a bigorna?", ids, func(i: int) -> void:
		run.pay_service(service)
		run.forge(able[i])
		Sfx.play("reload")
		show_merchant(), show_merchant)


## Mercadoria: figura, nome e preço. Sem dinheiro ela fica apagada, mas ainda dá para ler.
func _ware(parent: Control, pic: Control, box_size: Vector2, title: String, cost: int, able: bool, sold: bool,
		on_look: Callable, on_press: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = box_size
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UIKit.frame("tarja", Vector2(20, 20), Vector2(10, 8)))
	b.mouse_entered.connect(func() -> void: b.grab_focus(true))
	b.focus_entered.connect(on_look)
	b.pressed.connect(on_press)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(pic)
	if title != "":
		var l := UIKit.label(title, UIKit.BODY, UIKit.BONE, int(box_size.x) - 16)
		l.add_theme_font_override("font", UIKit.TITLE_FONT)
		l.add_theme_font_size_override("font_size", 25 if box_size.y > 200 else 19)
		col.add_child(l)
	var tag := HBoxContainer.new()
	tag.alignment = BoxContainer.ALIGNMENT_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_theme_constant_override("separation", 4)
	col.add_child(tag)
	if sold:
		tag.add_child(UIKit.label("Vendido", UIKit.NOTE, UIKit.MUTED))
	else:
		tag.add_child(UIKit.icon("obolo", 24))
		var value := _name(str(cost), UIKit.BRASS if able else UIKit.BLOOD)
		value.add_theme_font_size_override("font_size", 25)
		tag.add_child(value)
	if pic is CardFace:
		(pic as CardFace).lively = not sold
		(pic as CardFace).dim = 0.0 if able else (1.0 if sold else 0.6)
	elif not able:
		pic.modulate = Color(0.45, 0.42, 0.48) if not sold else Color(0.2, 0.18, 0.22)
	parent.add_child(b)
	return b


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
	if screen is TrailMap:
		(screen as TrailMap).focus_stop()
		return
	var owner_now := get_viewport().gui_get_focus_owner()
	if owner_now and screen.is_ancestor_of(owner_now):
		return
	for b: Button in screen.find_children("*", "Button", true, false):
		if not b.disabled and b.focus_mode == Control.FOCUS_ALL:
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
			Profile.learn(id)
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
