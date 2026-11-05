extends Control

## Tela inicial provisória do protótipo (UI_UX.md seção 3 — layout não definitivo).

@onready var save_slots: SaveSlots = $SaveSlots


func _ready() -> void:
	$MenuButtons/StartButton.pressed.connect(_on_start_pressed)
	$MenuButtons/ContinueButton.pressed.connect(_on_continue_pressed)
	$MenuButtons/QuitButton.pressed.connect(_on_quit_pressed)
	$MenuButtons/StartButton.grab_focus()


func _on_start_pressed() -> void:
	SaveManager.pending_load = {}
	get_tree().change_scene_to_file("res://scenes/cinematics/intro_cutscene.tscn")


func _on_continue_pressed() -> void:
	save_slots.open(SaveSlots.Mode.LOAD)


func _on_quit_pressed() -> void:
	get_tree().quit()
