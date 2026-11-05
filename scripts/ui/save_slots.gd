class_name SaveSlots
extends Control

## Seleção de slots de save (UI_UX.md seção 3). Modos: SAVE (menu de pausa)
## e LOAD (menu principal). Emite slot_selected(slot) quando o jogador
## confirma um slot.

signal slot_selected(slot: int)
signal canceled

enum Mode { SAVE, LOAD }

const VILLAGE_SCENE: String = "res://scenes/world/village.tscn"

var mode: Mode = Mode.SAVE

@onready var buttons: Array[Button] = [$Panel/Slot0, $Panel/Slot1, $Panel/Slot2]
@onready var status_label: Label = $Panel/Status


func _ready() -> void:
	for i in buttons.size():
		buttons[i].pressed.connect(_on_slot_pressed.bind(i))


func open(new_mode: Mode) -> void:
	mode = new_mode
	$Panel/Title.text = "SALVAR JOGO" if mode == Mode.SAVE else "CARREGAR JOGO"
	set_status("")
	_refresh_buttons()
	visible = true
	buttons[0].grab_focus()


func close() -> void:
	visible = false


func set_status(message: String) -> void:
	status_label.text = message


func _refresh_buttons() -> void:
	for i in buttons.size():
		var info := SaveManager.slot_info(i)
		if info.get("exists", false):
			buttons[i].text = "Slot %d — %s · %s" % [i + 1, info["location"], info["saved_at"]]
			buttons[i].disabled = false
		else:
			buttons[i].text = "Slot %d — Vazio" % (i + 1)
			buttons[i].disabled = mode == Mode.LOAD


func _on_slot_pressed(slot: int) -> void:
	if mode == Mode.SAVE:
		slot_selected.emit(slot)
		return
	# Modo LOAD
	var data := SaveManager.load_slot(slot)
	if data.is_empty():
		set_status("Slot vazio ou incompatível")
		return
	SaveManager.pending_load = data
	get_tree().paused = false
	get_tree().change_scene_to_file(VILLAGE_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		canceled.emit()
		get_viewport().set_input_as_handled()
