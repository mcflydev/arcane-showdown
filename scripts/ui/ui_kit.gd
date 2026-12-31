class_name UIKit
## Cores, molduras e peças compartilhadas. A tela tem 640x360 pixels de arte.

const BONE := Color("f0dfb4")
const MUTED := Color("bfa98a")
const BLOOD := Color("e2503a")
const EMBER := Color("f0a04a")
const WIN := Color("8df0d2")
const ART := "res://assets/art/"
const SUIT_ICONS: Array[Texture2D] = [
	preload("res://assets/art/icons/chumbo.png"),
	preload("res://assets/art/icons/praga.png"),
	preload("res://assets/art/icons/sudario.png"),
]


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = PixelFont.font()
	t.default_font_size = PixelFont.SIZE
	t.set_color("font_color", "Label", BONE)
	t.set_color("font_shadow_color", "Label", Color("0b070c"))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_constant("line_spacing", "Label", 0)
	t.set_stylebox("normal", "Button", frame("button", 7, 4))
	t.set_stylebox("hover", "Button", frame("button_hover", 7, 4))
	t.set_stylebox("pressed", "Button", frame("button_pressed", 7, 4))
	t.set_stylebox("hover_pressed", "Button", frame("button_pressed", 7, 4))
	t.set_stylebox("disabled", "Button", frame("button_disabled", 7, 4))
	var focus := frame("focus", 7, 4)
	focus.set_expand_margin_all(2)
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", BONE)
	t.set_color("font_hover_color", "Button", Color("fff6d8"))
	t.set_color("font_focus_color", "Button", BONE)
	t.set_color("font_pressed_color", "Button", Color("fff6d8"))
	t.set_color("font_hover_pressed_color", "Button", Color("fff6d8"))
	t.set_color("font_disabled_color", "Button", Color("85747a"))
	t.set_stylebox("panel", "TooltipPanel", frame("panel", 6, 4))
	return t


static func frame(id: String, margin_x: int, margin_y: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load(ART + "ui/%s.png" % id)
	s.set_texture_margin_all(7)
	s.content_margin_left = margin_x
	s.content_margin_right = margin_x
	s.content_margin_top = margin_y
	s.content_margin_bottom = margin_y
	return s


## big: 1 = texto comum, 2 = título, 3 = destaque. Sempre múltiplos inteiros da fonte.
static func label(text: String, big := 1, color := BONE, wrap_width := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", PixelFont.SIZE * big)
	l.add_theme_color_override("font_color", color)
	if big > 1:
		l.add_theme_constant_override("shadow_offset_x", big)
		l.add_theme_constant_override("shadow_offset_y", big)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap_width > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap_width
	return l


static func button(text: String, on_press: Callable, width := 120) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 22)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(on_press)
	return b


static func image(path: String, zoom := 1) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(ART + path + ".png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = t.texture.get_size() * zoom
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func portrait(id: String, zoom := 1) -> Control:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", frame("frame", 3, 3))
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := image("portraits/" + id + ("_big" if zoom == 2 else ""))
	box.add_child(pic)
	return box


static func panel(width := 0, id := "panel") -> PanelContainer:
	var box := PanelContainer.new()
	box.custom_minimum_size.x = width
	box.add_theme_stylebox_override("panel", frame(id, 9, 7))
	return box
