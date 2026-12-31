class_name DuelScreen
extends Control
## Mostra um duelo e recolhe a escolha do jogador. As regras ficam em Duel.

signal finished(won: bool)
signal changed                    # algo que o save precisa guardar

const PLAYER := 0
const RIVAL := 1
const HIT_COLOR := UIKit.BLOOD

var duel: Duel
var hero_id := ""
var enemy_id := ""
var enemy_choice := {}
var ai_rng := RandomNumberGenerator.new()
var selected := -1
var peek := -1
var not_suit := -1         # visto pelo Olho: naipe que o rival não vai jogar
var seen_suit := -1        # visto no Espelho: naipe que ele vai jogar
var enemy_skill := 0.0
var sight_used := false
var busy := false
var time_limit := 0.0       # segundos por rodada; 0 = sem limite
var resumed := {}           # rodada retomada de um save
var fuse := Fuse.new()

var cylinders: Array[SoulCylinder] = []
var ashes: Array[AshPips] = []
var portraits: Array[Control] = []
var hand_box: HBoxContainer
var pockets: VBoxContainer
var rival_box: HBoxContainer
var slots: Array[CenterContainer] = []
var headline: Label
var detail: Label
var round_label: Label
var clock_label: Label
var stake_button: Button
var power_button: Button
var draw_button: Button
var cards: Array[CardView] = []
var fx: FxLayer
var vignette: ColorRect
var shake_tween: Tween


func setup(d: Duel, hero: String, enemy: String, skill: float, seed_value: int) -> void:
	duel = d
	hero_id = hero
	enemy_id = enemy
	enemy_skill = skill
	ai_rng.seed = seed_value


## O duelo como está agora, com a carta que o rival já travou.
func snapshot() -> Dictionary:
	return {"duel": duel.to_dict(), "dice": ai_rng.state, "choice": enemy_choice.duplicate(),
		"not_suit": not_suit, "seen_suit": seen_suit, "sight_used": sight_used, "left": fuse.left}


func resume(saved: Dictionary) -> void:
	duel = Duel.from_dict(saved["duel"])
	ai_rng.state = saved["dice"]
	resumed = saved


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette = ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/danger.gdshader")
	vignette.material = mat
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.resized.connect(func() -> void: mat.set_shader_parameter("area", vignette.size))
	vignette.visible = duel.fighters[PLAYER].souls <= 2
	add_child(vignette)
	_build()
	fx = FxLayer.new()
	fx.z_index = 5
	add_child(fx)
	for i in 2:
		cylinders[i].set_souls(duel.fighters[i].souls, false)
	_begin_round()
	_say("“%s”" % CharacterDB.ENEMIES[enemy_id]["line"], UIKit.BRASS, UIKit.NOTE)


func _build() -> void:
	var hero: Dictionary = CharacterDB.HEROES[hero_id]
	var enemy: Dictionary = CharacterDB.ENEMIES[enemy_id]
	_dock(_identity(hero_id, str(hero["name"])), Vector2(0, 1), Vector2(20, -14))
	_dock(_identity(enemy_id, str(enemy["name"])), Vector2(0, 0), Vector2(20, 14))

	rival_box = HBoxContainer.new()
	rival_box.add_theme_constant_override("separation", 10)
	_dock(rival_box, Vector2(0.5, 0), Vector2(0, 22))

	var info := UIKit.plate(260)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 3)
	info.add_child(lines)
	round_label = UIKit.label("", UIKit.TITLE)
	clock_label = UIKit.label("", UIKit.BODY, UIKit.BRASS, 220)
	lines.add_child(round_label)
	lines.add_child(clock_label)
	lines.add_child(UIKit.label(str(enemy["hint"]), UIKit.NOTE, UIKit.MUTED, 220))
	_dock(info, Vector2(1, 0), Vector2(-20, 14))

	# Mesa: carta do jogador, fala da rodada, carta do rival.
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 22)
	for i in 2:
		var slot := CenterContainer.new()
		slot.custom_minimum_size = CardView.CARD_SIZE + Vector2(8, 8)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slots.append(slot)
	var plate := UIKit.panel(440)
	plate.custom_minimum_size.y = 190
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var middle := VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.add_theme_constant_override("separation", 3)
	plate.add_child(middle)
	headline = UIKit.label("", UIKit.TITLE, UIKit.BONE, 380)
	detail = UIKit.label("", UIKit.BODY, UIKit.BONE, 380)
	middle.add_child(headline)
	middle.add_child(detail)
	mid.add_child(slots[PLAYER])
	mid.add_child(plate)
	mid.add_child(slots[RIVAL])
	_dock(mid, Vector2(0.5, 0.5), Vector2(0, -54))

	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 12)
	_dock(hand_box, Vector2(0.5, 1), Vector2(0, -20))
	_dock(fuse, Vector2(0.5, 1), Vector2(18, -236))
	fuse.burned.connect(_on_time_up)

	pockets = VBoxContainer.new()
	pockets.alignment = BoxContainer.ALIGNMENT_END
	pockets.add_theme_constant_override("separation", 6)
	_dock(pockets, Vector2(1, 1), Vector2(-306, -20))

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 3)
	var tray := UIKit.plate(280)
	tray.add_child(actions)
	var power: Dictionary = CharacterDB.POWERS[hero["power"]]
	power_button = UIKit.button("%s (%d)" % [power["name"], power["cost"]], _on_power, 240)
	power_button.toggle_mode = hero["power"] != "olho"
	actions.add_child(power_button)
	actions.add_child(UIKit.label(str(power["text"]), UIKit.NOTE, UIKit.BONE, 240))
	stake_button = UIKit.button("Subir a Aposta (%d)" % duel.fighters[PLAYER].stake_cost(), _update_hint, 240)
	stake_button.toggle_mode = true
	actions.add_child(stake_button)
	actions.add_child(UIKit.label("+1 alma para quem perder.", UIKit.NOTE, UIKit.BONE, 240))
	draw_button = UIKit.button("SACAR!", _on_draw, 240)
	draw_button.add_theme_font_size_override("font_size", 38)
	actions.add_child(draw_button)
	_dock(tray, Vector2(1, 1), Vector2(-20, -14))


## Prende um bloco a um ponto da tela (0 a 1 em cada eixo) e o deixa crescer para dentro.
func _dock(node: Control, at: Vector2, offset: Vector2) -> void:
	node.anchor_left = at.x
	node.anchor_right = at.x
	node.anchor_top = at.y
	node.anchor_bottom = at.y
	node.offset_left = offset.x
	node.offset_right = offset.x
	node.offset_top = offset.y
	node.offset_bottom = offset.y
	var grow := func(v: float) -> Control.GrowDirection:
		return Control.GROW_DIRECTION_END if v == 0.0 else (Control.GROW_DIRECTION_BEGIN if v == 1.0 else Control.GROW_DIRECTION_BOTH)
	node.grow_horizontal = grow.call(at.x)
	node.grow_vertical = grow.call(at.y)
	add_child(node)


func _identity(id: String, title: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	var pic := UIKit.face(id, 150)
	portraits.push_back(pic)
	row.add_child(pic)
	var cyl := SoulCylinder.new()
	cylinders.push_back(cyl)
	row.add_child(cyl)
	var plate := UIKit.plate(0)
	plate.custom_minimum_size.x = 210
	plate.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 1)
	plate.add_child(lines)
	var name_label := UIKit.label(title, UIKit.TITLE)
	name_label.add_theme_font_size_override("font_size", 28)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	lines.add_child(name_label)
	var ash := AshPips.new()
	ashes.push_back(ash)
	lines.add_child(ash)
	box.add_child(plate)
	return box


func _begin_round() -> void:
	selected = -1
	peek = -1
	not_suit = -1
	seen_suit = -1
	sight_used = false
	busy = false
	stake_button.set_pressed_no_signal(false)
	power_button.set_pressed_no_signal(false)
	var left := -1.0
	if resumed.is_empty() or resumed["choice"].is_empty():
		# O rival trava a carta antes do jogador e não vê nada do que ele fizer.
		enemy_choice = DuelAI.choose(duel, RIVAL, enemy_skill, ai_rng)
	else:
		enemy_choice = resumed["choice"]
		not_suit = resumed["not_suit"]
		seen_suit = resumed["seen_suit"]
		sight_used = resumed["sight_used"]
		left = resumed["left"]
	resumed = {}
	# A primeira rodada dá mais tempo, para ler as cartas com calma.
	fuse.light(time_limit * (1.5 if duel.round_n == 1 else 1.0), left)

	_deal_hand()
	_clear(rival_box)
	var suits: Array[int] = []
	for id in duel.fighters[RIVAL].hand:
		suits.append(CardDB.suit(id))
	suits.sort()
	for s in suits:
		var back := CardFace.new(CardArt.mini(s), CardArt.MINI)
		back.lively = false
		rival_box.add_child(back)
	for slot in slots:
		_clear(slot)
	slots[PLAYER].add_child(_empty_slot())
	slots[RIVAL].add_child(CardFace.new(CardArt.back()))
	if duel.round_n == duel.midnight:
		_say("Meia-noite", HIT_COLOR)
		Sfx.play("bell")
	else:
		_say("Escolha sua carta")
	if duel.fighters[PLAYER].souls <= 2:
		Sfx.play("heart")
	_refresh_status()
	_fill_pockets()
	_update_hint()
	cards[0].grab_focus(true)
	changed.emit()


## As cartas chegam à mão uma a uma.
func _deal_in(face: CardFace, order: int) -> void:
	face.modulate.a = 0.0
	face.art.position.y += 120.0
	var tw := create_tween()
	tw.tween_interval(order * 0.06)
	tw.tween_property(face, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(face.art, "position:y", -CardFace.PAD, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Marca na mesa onde a sua carta vai cair.
func _empty_slot() -> Control:
	return UIKit.image("ui/vaga.png", CardView.CARD_SIZE)


func _say(text: String, color := UIKit.BONE, level := UIKit.TITLE) -> void:
	headline.text = text
	UIKit.style(headline, level, color)


func _refresh_status() -> void:
	for i in 2:
		ashes[i].amount = duel.fighters[i].ash
	var left := duel.midnight - duel.round_n
	round_label.text = "Rodada %d" % duel.round_n
	clock_label.text = "Meia-noite: +1 alma em todo golpe!" if left <= 0 else "Meia-noite em %d rodada%s" % [left, "" if left == 1 else "s"]


func _select(i: int) -> void:
	if busy:
		return
	selected = i
	peek = -1
	Sfx.play("card", -3.0)
	for n in cards.size():
		cards[n].chosen = n == i
	_update_hint()


func _peek(i: int) -> void:
	if busy:
		return
	peek = i
	_update_hint()


func _on_power() -> void:
	if busy:
		return
	if power_button.button_pressed or not power_button.toggle_mode:
		Sfx.play("power")
	if duel.fighters[PLAYER].power == "olho" and not sight_used:
		not_suit = duel.use_sight(PLAYER, enemy_choice)
		sight_used = not_suit >= 0
		_refresh_status()
		changed.emit()
	_update_hint()


func _update_hint() -> void:
	var me := duel.fighters[PLAYER]
	var is_sight := me.power == "olho"
	var ash := me.ash
	if power_button.button_pressed and not is_sight:
		ash -= me.power_cost
	if stake_button.button_pressed:
		ash -= me.stake_cost()
	power_button.disabled = busy or (sight_used if is_sight else false) \
		or (not power_button.button_pressed and ash < me.power_cost)
	stake_button.disabled = busy or (not stake_button.button_pressed and ash < me.stake_cost())
	draw_button.disabled = busy or selected < 0
	for b: Button in pockets.get_children():
		b.disabled = busy

	var lines: Array[String] = []
	if not_suit >= 0:
		lines.append("O rival NÃO vai jogar %s." % CardDB.SUIT_NAMES[not_suit])
	if seen_suit >= 0:
		lines.append("No espelho: o rival vai jogar %s." % CardDB.SUIT_NAMES[seen_suit])
	if me.powder:
		lines.append("Pólvora de Osso no cano: +1 alma se vencer.")
	if me.salt:
		lines.append("Círculo de Sal fechado: -2 almas perdidas.")
	var shown := peek if peek >= 0 else selected
	if shown >= 0:
		var id := cards[shown].id
		_say(CardDB.title(id), CardDB.suit_color(CardDB.suit(id)).lightened(0.15))
		var s := CardDB.suit(id)
		if me.power == "pacto" and power_button.button_pressed:
			s = CardDB.counter_of(s)
			lines.append("Pacto Torto: a carta vira %s." % CardDB.SUIT_NAMES[s])
		lines.append("%s vence %s, perde para %s." % [CardDB.SUIT_NAMES[s],
			CardDB.SUIT_NAMES[(s + 1) % 3], CardDB.SUIT_NAMES[CardDB.counter_of(s)]])
		if CardDB.text(id) != "":
			lines.append(CardDB.text(id))
	else:
		lines.append("Chumbo vence Praga.\nPraga vence Sudário.\nSudário vence Chumbo.")
	detail.text = "\n".join(lines)


## O pavio acabou: sai a carta escolhida, ou uma qualquer da mão.
func _on_time_up() -> void:
	if busy:
		return
	if selected < 0:
		_select(randi_range(0, cards.size() - 1))
	_on_draw()


func _on_draw() -> void:
	if busy or selected < 0:
		return
	busy = true
	fuse.snuff()
	_update_hint()
	for n in cards.size():
		cards[n].disabled = true
		cards[n].chosen = false
		cards[n].face.dim = 0.0 if n == selected else 0.7
	var choice := {
		"index": selected, "stake": stake_button.button_pressed,
		"power": power_button.button_pressed and duel.fighters[PLAYER].power != "olho",
	}
	var result := duel.resolve(choice, enemy_choice)
	# Grava já: fechar o jogo durante a animação não desfaz a rodada.
	enemy_choice = {}
	not_suit = -1
	seen_suit = -1
	sight_used = false
	changed.emit()
	_play_result(result)


func _play_result(r: Dictionary) -> void:
	_say("...")
	detail.text = ""

	# A carta escolhida voa da mão para a mesa.
	var start := cards[selected].global_position
	cards[selected].modulate.a = 0.0
	_clear(slots[PLAYER])
	var back := CardFace.new(CardArt.back())
	back.modulate.a = 0.0
	slots[PLAYER].add_child(back)
	await get_tree().process_frame
	var home := back.position
	back.global_position = start
	back.modulate.a = 1.0
	Sfx.play("card")
	back.create_tween().tween_property(back, "position", home, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _pause(0.28)
	Sfx.play("cylinder")
	await _pause(0.55)

	# As duas viram juntas, em 3D.
	Sfx.play("card", 3.0)
	var faces: Array[CardFace] = [back, slots[RIVAL].get_child(0)]
	for i in 2:
		faces[i].lively = false
		faces[i].pivot_offset = CardView.CARD_SIZE / 2
		var id: String = r["cards"][i]
		var bonus := duel.fighters[i].calibre(id, CardDB.suit(id)) - CardDB.val(id, "cal")
		faces[i].flip_to(CardArt.face(id, bonus), 0.32)
	await _pause(0.6)

	# Recuam e avançam uma contra a outra.
	for i in 2:
		var dir := 1.0 if i == PLAYER else -1.0
		var tw := faces[i].create_tween()
		tw.tween_property(faces[i], "position:x", home.x - dir * 26, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(faces[i], "position:x", home.x + dir * 58, 0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await _pause(0.25)
	_impact(r, faces, home)
	await _pause(0.12)
	_show_verdict(r)
	var refill := _take_souls(r)
	_refresh_status()
	if not refill.is_empty():
		await _pause(1.0)
		Sfx.play("reload")
		cylinders[refill[0]].set_souls(refill[1])
		_shake(6.0)
	await _pause(1.8)

	if duel.is_over():
		await _finish()
		finished.emit(duel.fighters[RIVAL].souls <= 0)
	else:
		_begin_round()


func _impact(r: Dictionary, faces: Array[CardFace], home: Vector2) -> void:
	var winner: int = r["winner"]
	var damage: int = r["damage"]
	var center := func(i: int) -> Vector2:
		return faces[i].global_position + CardView.CARD_SIZE / 2 - global_position
	if winner < 0:
		Sfx.play("clash")
		var a: Vector2 = center.call(0)
		var b: Vector2 = center.call(1)
		fx.clash((a + b) / 2)
		_shake(5.0)
		for v in faces:
			v.create_tween().tween_property(v, "position", home, 0.35) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return

	var loser := 1 - winner
	var suit: int = r["suits"][winner]
	Sfx.play(Sfx.SUIT_HITS[suit], 1.5 * damage)
	var away := 1.0 if loser == RIVAL else -1.0
	var rest := home + Vector2(away * 22, 9)
	# Mira onde a carta atingida vai parar, para os furos ficarem nela.
	var target := slots[loser].global_position - global_position + rest + CardView.CARD_SIZE / 2
	fx.strike(suit, center.call(winner), target, damage)
	if damage == 0:
		Sfx.play("clash", -4.0)
	_shake(3.0 + 4.0 * damage)
	faces[winner].create_tween().tween_property(faces[winner], "position", home, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var hit := faces[loser]
	hit.modulate = Color(1.9, 1.7, 1.6)
	var tw := hit.create_tween().set_parallel()
	tw.tween_property(hit, "position", rest, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(hit, "rotation", away * (0.06 + 0.04 * damage), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(hit, "modulate", Color(0.55, 0.48, 0.5), 0.45)


func _show_verdict(r: Dictionary) -> void:
	var winner: int = r["winner"]
	var suits: Array[int] = r["suits"]
	var lines: Array[String] = []
	if winner < 0:
		_say("Empate!")
		lines.append("As balas se encontram no ar. Ninguém perde almas.")
	else:
		_say("Você venceu!" if winner == PLAYER else "O rival venceu!",
			UIKit.SOUL if winner == PLAYER else HIT_COLOR)
		var why := "%s vence %s." % [CardDB.SUIT_NAMES[suits[winner]], CardDB.SUIT_NAMES[suits[1 - winner]]]
		if r["by"] == "calibre":
			why = "Mesmo naipe: o calibre decidiu."
		lines.append("%s\nAlmas perdidas: %d" % [why, r["damage"]])
	lines.append_array(r["notes"])
	detail.text = "\n".join(lines)
	headline.pivot_offset = headline.size / 2
	headline.scale = Vector2(1.35, 1.35)
	headline.create_tween().tween_property(headline, "scale", Vector2.ONE, 0.22) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Apaga as caveiras. Devolve quem recarregou o tambor e com quantas almas, ou [] se ninguém.
func _take_souls(r: Dictionary) -> Array[int]:
	var refill: Array[int] = []
	for i in 2:
		var cyl := cylinders[i]
		var after := duel.fighters[i].souls
		var before := cyl.souls
		var lost := mini(r["lost"][i], before)
		if lost == 0:
			cyl.set_souls(after)
			continue
		var origin := cyl.global_position - global_position
		for n in lost:
			fx.wisp(origin + cyl.chamber_point(before - 1 - n), n * 0.14)
		fx.popup("-%d" % lost, origin + cyl.size / 2, HIT_COLOR)
		Sfx.play("soul")
		cyl.set_souls(0 if before == lost else after)
		var flash := portraits[i]
		flash.modulate = Color(2.0, 0.45, 0.5)
		flash.create_tween().tween_property(flash, "modulate", Color.WHITE, 0.7)
		if before == lost and after > 0:
			refill = [i, after]
	vignette.visible = duel.fighters[PLAYER].souls <= 2
	return refill


func _finish() -> void:
	var won := duel.fighters[RIVAL].souls <= 0
	Sfx.play("bell")
	_say("Tambor vazio", UIKit.SOUL if won else HIT_COLOR)
	detail.text = "%s caiu." % duel.fighters[RIVAL if won else PLAYER].name
	var dead := portraits[RIVAL if won else PLAYER]
	dead.create_tween().tween_property(dead, "modulate", Color(0.18, 0.12, 0.12), 0.8)
	create_tween().tween_property(self, "modulate", Color(0.35, 0.25, 0.25), 1.5)
	await _pause(1.6)


func _shake(strength: float) -> void:
	if not Settings.shake:
		return
	if shake_tween:
		shake_tween.kill()
	shake_tween = create_tween()
	for i in 9:
		var amount := strength * (1.0 - i / 9.0)
		shake_tween.tween_property(self, "position",
			Vector2.from_angle(randf() * TAU) * amount, 0.035)
	shake_tween.tween_property(self, "position", Vector2.ZERO, 0.04)


## Espera que para junto com o jogo quando o menu de pausa abre.
func _pause(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


func _unhandled_key_input(event: InputEvent) -> void:
	if busy or not event.is_pressed() or event.is_echo():
		return
	var n := (event as InputEventKey).keycode - KEY_1
	if n >= 0 and n < cards.size():
		_select(n)
		draw_button.grab_focus()


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()



func _deal_hand() -> void:
	_clear(hand_box)
	cards.clear()
	var me := duel.fighters[PLAYER]
	for i in me.hand.size():
		var id := me.hand[i]
		var view := CardView.new(id, me.calibre(id, CardDB.suit(id)) - CardDB.val(id, "cal"))
		view.pressed.connect(_select.bind(i))
		view.peeked.connect(func(_id: String) -> void: _peek(i))
		view.mouse_exited.connect(_peek.bind(-1))
		hand_box.add_child(view)
		cards.append(view)
		_deal_in(view.face, i)


## Itens do bolso, em pé entre a mão e os comandos.
func _fill_pockets() -> void:
	_clear(pockets)
	for id in duel.fighters[PLAYER].items:
		var b := Button.new()
		b.custom_minimum_size = Vector2(58, 58)
		for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			b.add_theme_stylebox_override(state, UIKit.frame("tarja", Vector2(20, 20), Vector2(4, 4)))
		var pic := UIKit.icon(id, 44)
		pic.position = Vector2(7, 7)
		pic.size = Vector2(44, 44)
		pic.pivot_offset = Vector2(22, 22)
		b.add_child(pic)
		var able := duel.can_use(PLAYER, id)
		pic.modulate = Color.WHITE if able else Color(0.42, 0.38, 0.46)
		var read := func() -> void:
			if busy:
				return
			pic.scale = Vector2(1.15, 1.15)
			_say(str(CharacterDB.ITEMS[id]["name"]), UIKit.BRASS)
			detail.text = str(CharacterDB.ITEMS[id]["text"]) + ("" if duel.can_use(PLAYER, id) else "\nAgora não faria efeito.")
		var rest := func() -> void:
			pic.scale = Vector2.ONE
			if not busy:
				_say("Escolha sua carta")
				_update_hint()
		b.mouse_entered.connect(read)
		b.focus_entered.connect(read)
		b.mouse_exited.connect(rest)
		b.focus_exited.connect(rest)
		b.pressed.connect(_use_item.bind(id))
		pockets.add_child(b)


func _use_item(id: String) -> void:
	if busy or not duel.can_use(PLAYER, id):
		return
	var seen := duel.use_item(PLAYER, id, enemy_choice)
	Sfx.play({"uisque": "power", "agua": "soul", "polvora": "reload", "sal": "shroud", "espelho": "power", "manga": "card"}[id])
	if seen >= 0:
		seen_suit = seen
	if id == "agua":
		cylinders[PLAYER].set_souls(duel.fighters[PLAYER].souls)
		vignette.visible = duel.fighters[PLAYER].souls <= 2
	if id == "manga":
		selected = -1
		peek = -1
		_deal_hand()
	_refresh_status()
	_fill_pockets()
	_say("Escolha sua carta")
	_update_hint()
	cards[maxi(selected, 0)].grab_focus(true)
	changed.emit()
