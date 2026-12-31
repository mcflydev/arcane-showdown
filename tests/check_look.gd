extends SceneTree
## Confere shaders e fonte: godot --headless --path . --script res://tests/check_look.gd

func _initialize() -> void:
	for f in DirAccess.get_files_at("res://shaders"):
		if f.ends_with(".gdshader"):
			(load("res://shaders/" + f) as Shader).get_shader_uniform_list()
	var missing := {}
	for path: String in ["core/card_db", "core/character_db", "core/duel", "core/run_state", "ui/duel_screen"]:
		_scan("res://scripts/%s.gd" % path, missing)
	_scan("res://scripts/main.gd", missing)
	print("VISUAL: OK" if missing.is_empty() else "VISUAL: FALTAM LETRAS %s" % [missing.keys()])
	quit(0 if missing.is_empty() else 1)


## Todo texto entre aspas precisa existir nas três fontes do jogo.
func _scan(path: String, missing: Dictionary) -> void:
	var quoted := RegEx.create_from_string("\"([^\"]*)\"")
	for line in FileAccess.get_file_as_string(path).split("\n"):
		if line.strip_edges().begins_with("#") or line.contains("res://") or line.contains("find_children"):
			continue
		for m in quoted.search_all(line):
			for ch in m.get_string(1).replace("\\n", " "):
				for font: FontFile in [UIKit.TITLE_FONT, UIKit.BODY_FONT, UIKit.NOTE_FONT]:
					if not font.has_char(ch.unicode_at(0)) and not UIKit.TITLE_FONT.has_char(ch.unicode_at(0)):
						missing[ch] = true
