extends CanvasLayer

## Menu de pausa do protótipo (UI_UX.md seção 3). Suspende a árvore enquanto
## visível; nós aqui dentro usam PROCESS_MODE_ALWAYS para seguir funcionando.

const WORLD_SCENE: String = "res://scenes/world/village.tscn"
const MENU_SCENE: String = "res://scenes/main/main_menu.tscn"

@onready var buttons: VBoxContainer = $Panel/Buttons
@onready var save_slots: Control = $SaveSlots


func _ready() -> void:
	$Panel/Buttons/ResumeButton.pressed.connect(close)
	$Panel/Buttons/SaveButton.pressed.connect(_on_save_pressed)
	$Panel/Buttons/MenuButton.pressed.connect(_on_menu_pressed)
	save_slots.slot_selected.connect(_on_slot_selected)
	save_slots.canceled.connect(_show_buttons)


func open() -> void:
	visible = true
	get_tree().paused = true
	_show_buttons()


func close() -> void:
	visible = false
	save_slots.visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		if save_slots.visible:
			_show_buttons()
		else:
			close()
		get_viewport().set_input_as_handled()


func _show_buttons() -> void:
	save_slots.close()
	save_slots.visible = false
	buttons.get_parent().visible = true
	$Panel/Buttons/ResumeButton.grab_focus()


func _on_save_pressed() -> void:
	buttons.get_parent().visible = false
	save_slots.open(SaveSlots.Mode.SAVE)
	save_slots.visible = true


func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


func _on_slot_selected(slot: int) -> void:
	var world := get_tree().current_scene
	if world != null and world.has_method("collect_save_data"):
		if SaveManager.save_slot(slot, world.collect_save_data()):
			save_slots.set_status("Jogo salvo no slot %d" % (slot + 1))
			_show_buttons()
		else:
			save_slots.set_status("Falha ao salvar!")
	else:
		save_slots.set_status("Cena atual não suporta salvamento")
		_show_buttons()
