extends Control

## Tela inicial provisória do protótipo (UI_UX.md seção 3 — layout não definitivo).

func _ready() -> void:
	$MenuButtons/StartButton.pressed.connect(_on_start_pressed)
	$MenuButtons/QuitButton.pressed.connect(_on_quit_pressed)
	$MenuButtons/StartButton.grab_focus()


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/cinematics/intro_cutscene.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
