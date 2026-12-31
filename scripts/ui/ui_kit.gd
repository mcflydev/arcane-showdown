class_name UIKit
## Cores, estilos e desenhos compartilhados pelas telas.

const BONE := Color("dcc9a0")
const MUTED := Color("a8987c")
const BLOOD := Color("c9362b")
const PANEL := Color("1a1110")
const SUIT_ICONS: Array[Texture2D] = [
	preload("res://assets/suits/chumbo.svg"),
	preload("res://assets/suits/praga.svg"),
	preload("res://assets/suits/sudario.svg"),
]


static func make_theme() -> Theme:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Rockwell", "Georgia", "Noto Serif", "serif"])
	var t := Theme.new()
	t.default_font = font
	t.default_font_size = 26
	t.set_color("font_color", "Label", BONE)
	t.set_stylebox("normal", "Button", box(Color("2b1a16"), Color("8a6a3a"), 2))
	t.set_stylebox("hover", "Button", box(Color("45241c"), BONE, 3))
	t.set_stylebox("pressed", "Button", box(Color("7a1f18"), BONE, 3))
	t.set_stylebox("hover_pressed", "Button", box(Color("8a271e"), BONE, 3))
	t.set_stylebox("disabled", "Button", box(Color("171110"), Color("40342a"), 2))
	var focus := box(Color.TRANSPARENT, Color("ffd98a"), 3)
	focus.draw_center = false
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", BONE)
	t.set_color("font_disabled_color", "Button", Color("77695a"))
	return t


static func box(bg: Color, border: Color, width: int, margin := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(6)
	s.set_content_margin_all(margin)
	return s


static func label(text: String, size := 26, color := BONE, wrap_width := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap_width > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wrap_width
	return l


static func button(text: String, on_press: Callable, width := 320) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 68)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: Sfx.play("click"))
	b.pressed.connect(on_press)
	return b


static func portrait(id: String, size: float) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", box(PANEL, Color("8a6a3a"), 4, 4))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := TextureRect.new()
	tex.texture = load("res://assets/portraits/%s.svg" % id)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.custom_minimum_size = Vector2(size, size)
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tex)
	return frame


static func draw_skull(ci: CanvasItem, c: Vector2, r: float, bone: Color, hollow: Color) -> void:
	ci.draw_circle(c + Vector2(0, -r * 0.15), r * 0.78, bone)
	ci.draw_rect(Rect2(c + Vector2(-r * 0.45, r * 0.3), Vector2(r * 0.9, r * 0.6)), bone)
	ci.draw_circle(c + Vector2(-r * 0.32, -r * 0.1), r * 0.23, hollow)
	ci.draw_circle(c + Vector2(r * 0.32, -r * 0.1), r * 0.23, hollow)
	ci.draw_colored_polygon(PackedVector2Array([
		c + Vector2(0, r * 0.12), c + Vector2(-r * 0.12, r * 0.36), c + Vector2(r * 0.12, r * 0.36)]), hollow)
	for x: float in [-0.18, 0.0, 0.18]:
		ci.draw_line(c + Vector2(x * r, r * 0.58), c + Vector2(x * r, r * 0.9), hollow, maxf(1.0, r * 0.07))
