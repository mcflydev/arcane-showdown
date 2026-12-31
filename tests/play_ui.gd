extends SceneTree
## Joga jornadas inteiras apertando os botões de verdade e salva imagens das telas.
## Rodar: godot --path . --windowed --resolution 1280x720 --audio-driver Dummy --script res://tests/play_ui.gd -- <pasta> <personagem>

var out := ""
var hero := "pistoleiro"
var shots := {}
var main: Control
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out = args[0]
	hero = args[1]
	rng.seed = hash(hero)
	seed(hash(hero))
	_run()


func _run() -> void:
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
	Engine.time_scale = 16.0
	var wins := 0
	var duels := 0
	for n in 12:
		main.start_run(hero, rng.randi())
		var steps := 0
		while steps < 600:
			steps += 1
			await process_frame
			if main.screen is DuelScreen:
				var d: DuelScreen = main.screen
				if d.busy:
					continue
				if d.duel.round_n == 1:
					duels += 1
				await _play_round(d)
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
	print("%s: 12 jornadas, %d duelos, %d vitórias. Telas: %s" % [hero, duels, wins, ", ".join(shots.keys())])
	main.queue_free()
	await _wait(0.5)
	quit()


func _play_round(d: DuelScreen) -> void:
	await _shot("duelo_inicio")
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
	if not shots.has("duelo_resultado"):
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
		Engine.time_scale = 16.0
	while is_instance_valid(d) and d.is_inside_tree() and main.screen == d and d.busy:
		await process_frame


func _screen_name() -> String:
	var texts: Array[String] = []
	_texts(main.screen, texts)
	var all := " ".join(texts)
	for pair: Array in [["O BARÃO CAIU", "vitoria"], ["VIROU MUNIÇÃO", "derrota"], ["ainda está quente", "recompensa"],
			["Seu baralho", "baralho"], ["vai para o fogo", "queimar"], ["Dormir:", "fogueira"],
			["Ouro não grita", "mercador"], ["Negócio fechado", "reliquia"], ["Escolha uma carta", "compra"]]:
		if all.contains(pair[0]):
			return pair[1]
	return "caminho_%d" % mini(main.run.stage, 6)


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
	if shots.has(name):
		return
	shots[name] = true
	var speed := Engine.time_scale
	Engine.time_scale = 1.0
	await _wait(0.35)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [out, hero, name])
	Engine.time_scale = speed
