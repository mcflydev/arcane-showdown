extends SceneTree
## Joga jornadas inteiras apertando os botões de verdade e salva imagens das telas.
## Rodar: godot --path . --windowed --resolution 1280x720 --audio-driver Dummy --script res://tests/play_ui.gd -- <pasta> <personagem> [semente]
## Joga 6 jornadas. Com uma semente, joga outras 6 sem fotografar.

var out := ""
var hero := "pistoleiro"
var shots := {}
var main: Control
var rng := RandomNumberGenerator.new()
var used := 0
var resumes := 0
var quiet := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	hero = args[1]
	quiet = args.size() > 2
	rng.seed = hash(hero + ("" if not quiet else args[2]))
	seed(rng.seed)
	_run()


func _run() -> void:
	Profile.path = "user://teste_jogo_%s%s.cfg" % [hero, quiet]
	SaveGame.path = "user://teste_jogo_%s%s.save" % [hero, quiet]
	SaveGame.erase()
	DirAccess.remove_absolute(Profile.path)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _wait(0.3)
	await _shot("menu")
	main.show_rules()
	await _shot("regras")
	main.show_intro()
	await _shot("historia")
	main.show_heroes()
	await _shot("personagens")
	main.show_challenges()
	await _shot("desafios")
	main.show_builder(hero)
	await _shot("baralho_montar")
	main.show_sins(hero)
	await _shot("pecados")
	Engine.time_scale = 20.0
	var wins := 0
	var duels := 0
	var last_duel: DuelScreen
	for n in 6:
		main.start_run(hero, rng.randi(), n % 4)
		var steps := 0
		while steps < 600:
			steps += 1
			await process_frame
			# De vez em quando fecha o jogo e volta pelo save.
			if rng.randf() < 0.04 and main.run_open and not (main.screen is TrailMap and main.screen.busy):
				var before := [main.run.stage, main.run.score, main.run.souls, main.run.coins, main.run.deck.size()]
				main.show_menu()
				await _shot("menu_continuar")
				main.resume_run()
				resumes += 1
				if not main.run_open:
					break
				var after := [main.run.stage, main.run.score, main.run.souls, main.run.coins, main.run.deck.size()]
				if before != after and main.run.paid.is_empty():
					push_error("Assertion: save mudou a jornada %s %s" % [before, after])
				continue
			if main.screen is DuelScreen:
				var d: DuelScreen = main.screen
				if d.busy:
					continue
				if d.duel.round_n == 1 and d != last_duel:
					last_duel = d
					duels += 1
				await _play_round(d)
				continue
			if main.screen is TrailMap:
				var map: TrailMap = main.screen
				if map.busy:
					continue
				await _shot("mapa_%d" % main.run.stage)
				if rng.randf() < 0.1:
					main.show_deck()
					continue
				var lanes: Array[int] = main.run.options()
				(map.stops["%d/%d" % [main.run.stage, lanes[rng.randi_range(0, lanes.size() - 1)]]] as Button).pressed.emit()
				continue
			var name := _screen_name()
			await _shot(name)
			if name == "vitoria" or name == "derrota":
				wins += int(name == "vitoria")
				break
			var buttons: Array[Button] = []
			_collect(main.screen, buttons)
			if name != "baralho":
				buttons = buttons.filter(func(b: Button) -> bool: return b.text != "Voltar" and not b.text.begins_with("Ver baralho") or rng.randf() < 0.1)
			assert(not buttons.is_empty())
			buttons[rng.randi_range(0, buttons.size() - 1)].pressed.emit()
	main.show_records()
	await _shot("recordes")
	main.show_menu()
	DirAccess.remove_absolute(Profile.path)
	print("%s: 6 jornadas, %d duelos, %d vitórias, %d itens usados, %d retomadas. Telas: %s" % [hero, duels, wins, used, resumes, ", ".join(shots.keys())])
	main.queue_free()
	await _wait(0.5)
	quit()


func _play_round(d: DuelScreen) -> void:
	await _shot("duelo_inicio")
	for b: Button in d.pockets.get_children():
		if is_instance_valid(b) and rng.randf() < 0.25:
			used += 1
			b.pressed.emit()
			break
	if not d.power_button.disabled and rng.randf() < 0.6:
		if d.power_button.toggle_mode:
			d.power_button.button_pressed = true
		d.power_button.pressed.emit()
	var pick := DuelAI.choose(d.duel, 0, 0.8, rng, d.not_suit)
	d.cards[int(pick["index"])].pressed.emit()
	if not d.stake_button.disabled and rng.randf() < 0.3:
		d.stake_button.button_pressed = true
		d.stake_button.pressed.emit()
	if d.not_suit >= 0 or d.power_button.button_pressed:
		await _shot("duelo_escolha")
	assert(not d.draw_button.disabled)
	d.draw_button.pressed.emit()
	if not quiet and not shots.has("duelo_resultado"):
		shots["duelo_resultado"] = true
		Engine.time_scale = 1.0
		var frames: Array[Image] = []
		var began := Time.get_ticks_msec()
		for at: int in [120, 700, 1050, 1370, 1520, 1600, 1680, 1800, 2000, 2300, 2700, 3200]:
			while Time.get_ticks_msec() - began < at:
				await process_frame
			await RenderingServer.frame_post_draw
			frames.append(root.get_texture().get_image())
		for i in frames.size():
			frames[i].save_png("%s/%s_anim_%02d.png" % [out, hero, i])
		Engine.time_scale = 20.0
	while is_instance_valid(d) and d.is_inside_tree() and main.screen == d and d.busy:
		await process_frame


func _screen_name() -> String:
	var texts: Array[String] = []
	_texts(main.screen, texts)
	var all := " ".join(texts)
	for pair: Array in [["O Barão caiu", "vitoria"], ["virou munição", "derrota"], ["ainda está quente", "recompensa"],
			["Seu baralho", "baralho"], ["vai para o fogo", "queimar"], ["Dormir:", "fogueira"],
			["Ir embora", "mercador"], ["para a bigorna", "forja"], ["Qual carta ele leva", "queima_paga"]]:
		if all.contains(pair[0]):
			return pair[1]
	push_error("Tela desconhecida: " + all)
	return "desconhecida"


func _texts(node: Node, into: Array[String]) -> void:
	if node is Label or node is Button:
		into.append(node.text)
	for c in node.get_children():
		_texts(c, into)


func _collect(node: Node, into: Array[Button]) -> void:
	if node is Button and not node.disabled:
		into.append(node)
	for c in node.get_children():
		_collect(c, into)


func _wait(t: float) -> void:
	await create_timer(t).timeout


func _shot(name: String) -> void:
	if quiet or shots.has(name):
		return
	shots[name] = true
	var speed := Engine.time_scale
	Engine.time_scale = 1.0
	await _wait(0.75)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, hero, name])
	Engine.time_scale = speed
