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
	for i in 2:
		cylinders[i].set_souls(duel.fighters[i].souls, false)
	_begin_round()
	headline.text = "“%s”" % CharacterDB.ENEMIES[enemy_id]["line"]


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
	for n in cards.size():
		cards[n].chosen = n == i
	headline.text = CardDB.title(cards[i].id)
	_update_hint()


func _on_power() -> void:
	if busy:
		return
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
	cards[selected].modulate.a = 0.0
	for i in 2:
		_clear(slots[i])
		slots[i].add_child(CardBack.new(-1, CardView.CARD_SIZE))
	headline.text = "..."
	detail.text = ""
	await get_tree().create_timer(0.55).timeout

	for i in 2:
		_clear(slots[i])
		var view := CardView.new(r["cards"][i])
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.focus_mode = Control.FOCUS_NONE
		slots[i].add_child(view)
		view.pivot_offset = CardView.CARD_SIZE / 2
		view.scale.x = 0.05
		create_tween().tween_property(view, "scale:x", 1.0, 0.18)
	await get_tree().create_timer(0.45).timeout

	var winner: int = r["winner"]
	var suits: Array[int] = r["suits"]
	if winner < 0:
		headline.text = "As balas se encontram no ar"
	elif winner == PLAYER:
		headline.text = "Você venceu a rodada"
		headline.add_theme_color_override("font_color", Color("9be0c8"))
	else:
		headline.text = "O rival venceu a rodada"
		headline.add_theme_color_override("font_color", UIKit.BLOOD.lightened(0.2))
	var lines: Array[String] = []
	if winner < 0:
		lines.append("Mesmo naipe e mesmo calibre. Ninguém perde almas.")
	else:
		var why := "%s vence %s." % [CardDB.SUIT_NAMES[suits[winner]], CardDB.SUIT_NAMES[suits[1 - winner]]]
		if r["by"] == "calibre":
			why = "Mesmo naipe: o calibre decidiu."
		lines.append("%s  Almas perdidas: %d" % [why, r["damage"]])
		slots[1 - winner].modulate = Color(0.5, 0.45, 0.45)
	lines.append_array(r["notes"])
	detail.text = "\n".join(lines)

	for i in 2:
		cylinders[i].set_souls(duel.fighters[i].souls)
	_refresh_status()
	if r["damage"] > 0:
		_hit(1 - winner)
	await get_tree().create_timer(1.9).timeout
	for slot in slots:
		slot.modulate = Color.WHITE

	if duel.is_over():
		finished.emit(duel.fighters[RIVAL].souls <= 0, duel.fighters[PLAYER].souls)
	else:
		_begin_round()


func _hit(side: int) -> void:
	var flash := portraits[side]
	flash.modulate = Color(3.0, 0.5, 0.4)
	create_tween().tween_property(flash, "modulate", Color.WHITE, 0.7)
	var tw := create_tween()
	for i in 6:
		tw.tween_property(self, "position", Vector2(randf_range(-9, 9), randf_range(-7, 7)), 0.04)
	tw.tween_property(self, "position", Vector2.ZERO, 0.05)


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
