extends Control

@onready var quit_button: Button = $Center/Menu/QuitButton


func _ready() -> void:
	quit_button.pressed.connect(_on_quit_pressed)
	quit_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()
