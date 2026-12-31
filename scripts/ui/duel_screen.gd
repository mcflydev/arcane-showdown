class_name DuelScreen
extends Control
## Mostra um duelo e recolhe a escolha do jogador. As regras ficam em Duel.

signal finished(won: bool, souls: int)

const PLAYER := 0
const RIVAL := 1

var duel: Duel
var hero_id := ""
var enemy_id := ""
var enemy_choice := {}
var ai_rng := RandomNumberGenerator.new()
var selected := -1
var not_suit := -1
var sight_used := false
var busy := false

var cylinders: Array[SoulCylinder] = []
var ash_labels: Array[Label] = []
var portraits: Array[Control] = []
var hand_box: HBoxContainer
var rival_box: HBoxContainer
var slots: Array[CenterContainer] = []
var headline: Label
var detail: Label
var round_label: Label
var stake_button: Button
var power_button: Button
var draw_button: Button
var cards: Array[CardView] = []
var fx: FxLayer
var vignette: ColorRect
var shake_tween: Tween


func setup(d: Duel, hero: String, enemy: String, seed_value: int) -> void:
	duel = d
	hero_id = hero
	enemy_id = enemy
	ai_rng.seed = seed_value


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.015, 0.015, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_build()
	vignette = _make_vignette()
	add_child(vignette)
	fx = FxLayer.new()
	add_child(fx)
	for i in 2:
		cylinders[i].set_souls(duel.fighters[i].souls, false)
	_begin_round()
	headline.text = "“%s”" % CharacterDB.ENEMIES[enemy_id]["line"]


## Bordas vermelhas pulsando quando restam 2 almas ou menos.
func _make_vignette() -> ColorRect:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5)) * 1.41;
	float pulse = 0.75 + 0.25 * sin(TIME * 3.0);
	COLOR = vec4(0.55, 0.03, 0.02, smoothstep(0.55, 1.05, d) * 0.6 * pulse);
}"
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var rect := ColorRect.new()
	rect.material = mat
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = duel.fighters[PLAYER].souls <= 2
	return rect


func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	add_child(margin)
	var rows := VBoxContainer.new()
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_theme_constant_override("separation", 14)
	margin.add_child(rows)

	# Rival
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	rows.add_child(top)
	var enemy: Dictionary = CharacterDB.ENEMIES[enemy_id]
	rival_box = HBoxContainer.new()
	rival_box.alignment = BoxContainer.ALIGNMENT_CENTER
	rival_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rival_box.add_theme_constant_override("separation", 12)
	round_label = UIKit.label("", 24, UIKit.MUTED, 380)

	# Mesa
	var mid := HBoxContainer.new()
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.add_theme_constant_override("separation", 36)
	for i in 2:
		var slot := CenterContainer.new()
		slot.custom_minimum_size = CardView.CARD_SIZE + Vector2(16, 10)
		slots.append(slot)
	var middle := VBoxContainer.new()
	middle.alignment = BoxContainer.ALIGNMENT_CENTER
	middle.custom_minimum_size.x = 780
	middle.add_theme_constant_override("separation", 14)
	headline = UIKit.label("", 38, UIKit.BONE, 780)
	detail = UIKit.label("", 26, UIKit.BONE.darkened(0.12), 780)
	middle.add_child(headline)
	middle.add_child(detail)
	mid.add_child(slots[PLAYER])
	mid.add_child(middle)
	mid.add_child(slots[RIVAL])
	rows.add_child(mid)

	# Jogador
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 24)
	rows.add_child(bottom)
	var hero: Dictionary = CharacterDB.HEROES[hero_id]
	_add_identity(bottom, hero_id, str(hero["name"]))
	_add_identity(top, enemy_id, str(enemy["name"]))
	top.add_child(rival_box)
	top.add_child(round_label)

	hand_box = HBoxContainer.new()
	hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_box.add_theme_constant_override("separation", 12)
	bottom.add_child(hand_box)

	var actions := VBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	bottom.add_child(actions)
	var power: Dictionary = CharacterDB.POWERS[hero["power"]]
	power_button = UIKit.button("%s  (%d)" % [power["name"], power["cost"]], _on_power, 380)
	power_button.toggle_mode = hero["power"] != "olho"
	power_button.add_theme_font_size_override("font_size", 23)
	actions.add_child(power_button)
	actions.add_child(UIKit.label(str(power["text"]), 18, UIKit.MUTED, 380))
	stake_button = UIKit.button("Subir a Aposta  (%d)" % Duel.STAKE_COST, _update_hint, 380)
	stake_button.toggle_mode = true
	stake_button.add_theme_font_size_override("font_size", 23)
	actions.add_child(stake_button)
	actions.add_child(UIKit.label("+1 alma em jogo para quem perder.", 18, UIKit.MUTED, 380))
	draw_button = UIKit.button("SACAR!", _on_draw, 380)
	draw_button.add_theme_font_size_override("font_size", 34)
	actions.add_child(draw_button)


func _add_identity(row: HBoxContainer, portrait_id: String, title: String) -> void:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var pic := UIKit.portrait(portrait_id, 170)
	portraits.append(pic)
	box.add_child(pic)
	box.add_child(UIKit.label(title, 22, UIKit.BONE, 230))
	var ash := UIKit.label("", 21, Color("e08a4a"))
	ash_labels.append(ash)
	box.add_child(ash)
	row.add_child(box)
	var cyl := SoulCylinder.new(212)
	cylinders.append(cyl)
	row.add_child(cyl)


func _begin_round() -> void:
	selected = -1
	not_suit = -1
	sight_used = false
	busy = false
	stake_button.set_pressed_no_signal(false)
	power_button.set_pressed_no_signal(false)
	var skill: float = CharacterDB.ENEMIES[enemy_id]["skill"]
	# O rival trava a carta antes do jogador e não vê nada do que ele fizer.
	enemy_choice = DuelAI.choose(duel, RIVAL, skill, ai_rng)

	_clear(hand_box)
	cards.clear()
	var me := duel.fighters[PLAYER]
	for i in me.hand.size():
		var id := me.hand[i]
		var view := CardView.new(id, me.calibre(id, CardDB.suit(id)) - CardDB.val(id, "cal"))
		view.pressed.connect(_select.bind(i))
		hand_box.add_child(view)
		cards.append(view)
	_clear(rival_box)
	var suits: Array[int] = []
	for id in duel.fighters[RIVAL].hand:
		suits.append(CardDB.suit(id))
	suits.sort()
	for s in suits:
		rival_box.add_child(CardBack.new(s))
	for slot in slots:
		_clear(slot)
	slots[RIVAL].add_child(CardBack.new(-1, CardView.CARD_SIZE))
	headline.text = "Escolha sua carta"
	headline.add_theme_color_override("font_color", UIKit.BONE)
	if duel.round_n == Duel.MIDNIGHT:
		headline.text = "Meia-noite"
		headline.add_theme_color_override("font_color", UIKit.BLOOD.lightened(0.2))
		Sfx.play("bell")
	if me.souls <= 2:
		Sfx.play("heart")
	_refresh_status()
	_update_hint()


func _refresh_status() -> void:
	for i in 2:
		ash_labels[i].text = "Cinzas  %d/%d" % [duel.fighters[i].ash, Duel.MAX_ASH]
	var left := Duel.MIDNIGHT - duel.round_n
	var clock := "Meia-noite: +1 alma em todo golpe!" if left <= 0 else "Meia-noite em %d rodada%s" % [left, "" if left == 1 else "s"]
	round_label.text = "Rodada %d\n%s\n\n%s" % [duel.round_n, clock, CharacterDB.ENEMIES[enemy_id]["hint"]]


func _select(i: int) -> void:
	if busy:
		return
	selected = i
	Sfx.play("card", -3.0)
	for n in cards.size():
		cards[n].chosen = n == i
	headline.text = CardDB.title(cards[i].id)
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
	_update_hint()


func _update_hint() -> void:
	var me := duel.fighters[PLAYER]
	var is_sight := me.power == "olho"
	var ash := me.ash
	if power_button.button_pressed and not is_sight:
		ash -= me.power_cost
	if stake_button.button_pressed:
		ash -= Duel.STAKE_COST
	power_button.disabled = busy or (sight_used if is_sight else false) \
		or (not power_button.button_pressed and ash < me.power_cost)
	stake_button.disabled = busy or (not stake_button.button_pressed and ash < Duel.STAKE_COST)
	draw_button.disabled = busy or selected < 0

	var lines: Array[String] = []
	if not_suit >= 0:
		lines.append("As raízes sussurram: o rival NÃO vai jogar %s." % CardDB.SUIT_NAMES[not_suit])
	if selected >= 0:
		var s := CardDB.suit(cards[selected].id)
		if me.power == "pacto" and power_button.button_pressed:
			s = CardDB.counter_of(s)
			lines.append("Pacto Torto: sua carta vira %s." % CardDB.SUIT_NAMES[s])
		lines.append("%s vence %s e perde para %s." % [CardDB.SUIT_NAMES[s],
			CardDB.SUIT_NAMES[(s + 1) % 3], CardDB.SUIT_NAMES[CardDB.counter_of(s)]])
	else:
		lines.append("Chumbo vence Praga. Praga vence Sudário. Sudário vence Chumbo.")
		lines.append("Os naipes na mão do rival estão à vista. Os seus também.")
	detail.text = "\n".join(lines)


func _on_draw() -> void:
	if busy or selected < 0:
		return
	busy = true
	_update_hint()
	for c in cards:
		c.disabled = true
	var choice := {
		"index": selected, "stake": stake_button.button_pressed,
		"power": power_button.button_pressed and duel.fighters[PLAYER].power != "olho",
	}
	var result := duel.resolve(choice, enemy_choice)
	_play_result(result)


func _play_result(r: Dictionary) -> void:
	headline.text = "..."
	detail.text = ""

	# A carta escolhida voa da mão para a mesa.
	var start := cards[selected].global_position
	cards[selected].modulate.a = 0.0
	_clear(slots[PLAYER])
	var back := CardBack.new(-1, CardView.CARD_SIZE)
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

	# As duas viram juntas.
	Sfx.play("card", 3.0)
	var views: Array[CardView] = []
	for i in 2:
		_clear(slots[i])
		var view := CardView.new(r["cards"][i])
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.focus_mode = Control.FOCUS_NONE
		view.scale.x = 0.05
		slots[i].add_child(view)
		view.create_tween().tween_property(view, "scale:x", 1.0, 0.16)
		views.append(view)
	await _pause(0.5)

	# Recuam e avançam uma contra a outra.
	for i in 2:
		var dir := 1.0 if i == PLAYER else -1.0
		var x := views[i].position.x
		var tw := views[i].create_tween()
		tw.tween_property(views[i], "position:x", x - dir * 38, 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(views[i], "position:x", x + dir * 85, 0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await _pause(0.25)
	_impact(r, views, home)
	await _pause(0.12)
	_show_verdict(r)
	var refill := _take_souls(r)
	_refresh_status()
	if refill >= 0:
		await _pause(1.0)
		Sfx.play("reload")
		cylinders[RIVAL].set_souls(refill)
		_shake(10.0)
	await _pause(1.8)

	if duel.is_over():
		await _finish()
		finished.emit(duel.fighters[RIVAL].souls <= 0, duel.fighters[PLAYER].souls)
	else:
		_begin_round()


func _impact(r: Dictionary, views: Array[CardView], home: Vector2) -> void:
	var winner: int = r["winner"]
	var damage: int = r["damage"]
	var center := func(i: int) -> Vector2:
		return views[i].global_position + CardView.CARD_SIZE / 2 - global_position
	if winner < 0:
		Sfx.play("clash")
		var a: Vector2 = center.call(0)
		var b: Vector2 = center.call(1)
		fx.clash((a + b) / 2)
		_shake(7.0)
		for v in views:
			v.create_tween().tween_property(v, "position", home, 0.35) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return

	var loser := 1 - winner
	var suit: int = r["suits"][winner]
	Sfx.play(Sfx.SUIT_HITS[suit], 1.5 * damage)
	var away := 1.0 if loser == RIVAL else -1.0
	var rest := home + Vector2(away * 46, 16)
	# Mira onde a carta atingida vai parar, para os furos ficarem nela.
	var target := slots[loser].global_position - global_position + rest + CardView.CARD_SIZE / 2
	fx.strike(suit, center.call(winner), target, damage)
	if damage == 0:
		Sfx.play("clash", -4.0)
	_shake(6.0 + 7.0 * damage)
	views[winner].create_tween().tween_property(views[winner], "position", home, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var hit := views[loser]
	hit.modulate = Color(2.4, 2.0, 1.8)
	var tw := hit.create_tween().set_parallel()
	tw.tween_property(hit, "position", rest, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(hit, "rotation", away * (0.08 + 0.05 * damage), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(hit, "modulate", Color(0.5, 0.44, 0.44), 0.45)


func _show_verdict(r: Dictionary) -> void:
	var winner: int = r["winner"]
	var suits: Array[int] = r["suits"]
	var lines: Array[String] = []
	if winner < 0:
		headline.text = "As balas se encontram no ar"
		lines.append("Mesmo naipe e mesmo calibre. Ninguém perde almas.")
	else:
		headline.text = "Você venceu a rodada" if winner == PLAYER else "O rival venceu a rodada"
		headline.add_theme_color_override("font_color",
			Color("9be0c8") if winner == PLAYER else UIKit.BLOOD.lightened(0.2))
		var why := "%s vence %s." % [CardDB.SUIT_NAMES[suits[winner]], CardDB.SUIT_NAMES[suits[1 - winner]]]
		if r["by"] == "calibre":
			why = "Mesmo naipe: o calibre decidiu."
		lines.append("%s  Almas perdidas: %d" % [why, r["damage"]])
	lines.append_array(r["notes"])
	detail.text = "\n".join(lines)
	headline.pivot_offset = headline.size / 2
	headline.scale = Vector2(1.35, 1.35)
	headline.create_tween().tween_property(headline, "scale", Vector2.ONE, 0.22) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Apaga as caveiras. Devolve as almas da recarga do chefe, ou -1 se não houve.
func _take_souls(r: Dictionary) -> int:
	var refill := -1
	for i in 2:
		var cyl := cylinders[i]
		var after := duel.fighters[i].souls
		if r["winner"] < 0 or i == r["winner"] or r["damage"] == 0:
			cyl.set_souls(after)
			continue
		var before := cyl.souls
		var lost := mini(r["damage"], before)
		var origin := cyl.global_position - global_position
		for n in lost:
			fx.wisp(origin + cyl.chamber_point(before - 1 - n), n * 0.14)
		fx.popup("-%d" % lost, origin + cyl.size / 2, Color("ff6a55"))
		Sfx.play("soul")
		cyl.set_souls(before - lost)
		var flash := portraits[i]
		flash.modulate = Color(3.0, 0.5, 0.4)
		flash.create_tween().tween_property(flash, "modulate", Color.WHITE, 0.7)
		if after > before - lost:
			refill = after
	vignette.visible = duel.fighters[PLAYER].souls <= 2
	return refill


func _finish() -> void:
	var won := duel.fighters[RIVAL].souls <= 0
	Sfx.play("bell")
	headline.text = "Tambor vazio"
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


func _pause(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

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
