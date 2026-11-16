class_name Chest
extends StaticBody3D

## Baú interativo (spec 10/11/2026 — 3.3): interagir com E abre a tampa
## com animação, toca o áudio e concede o item ao inventário de Neko com
## a animação de obtenção (ícone do item subindo sobre Neko).
## Sem janela/interface de baú — fluxo inspirado em Zelda.

signal opened(reward_name: String)

## Recompensa configurável por cena (criador, 15/11/2026): o baú da mata de
## Kirigakure guarda a Espada Comum; os defaults preservam o comportamento
## anterior ("chest_reward") usado pelas suítes.
@export var reward_id: String = "chest_reward"
@export var reward_name: String = "Recompensa do Baú"
@export var reward_desc: String = "Item obtido de um baú antigo."
@export var reward_color: Color = Color(0.8, 0.65, 0.2)

## Tampa do modelo GLB (treasure_chest.glb): o nó ChestLid tem origem no
## eixo da dobradiça (traseira do baú), então a rotação em X abre a tampa
## como na versão procedural.
@onready var lid: Node3D = $Model/ChestLid
@onready var prompt: Label3D = $Prompt
@onready var event_sfx: EventSfx = $EventSfx

var _opened: bool = false
var _nearby_player: Player3D


func _ready() -> void:
	prompt.visible = false
	$InteractArea.body_entered.connect(_on_body_entered)
	$InteractArea.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player3D and not _opened:
		_nearby_player = body
		prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _nearby_player:
		_nearby_player = null
		prompt.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _opened or _nearby_player == null:
		return
	if event.is_action_pressed("interact"):
		_open()
		get_viewport().set_input_as_handled()


func _open() -> void:
	_opened = true
	prompt.visible = false
	event_sfx.play(load("res://assets/audio/sfx/events/chest_open.mp3"))
	var tween := create_tween()
	tween.tween_property(lid, "rotation:x", -1.9, 0.7) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _nearby_player != null and is_instance_valid(_nearby_player):
		_nearby_player.inventory.add_item(reward_id, reward_name,
				reward_desc, 1, reward_color)
		_spawn_item_get(_nearby_player)
	opened.emit(reward_name)


## Animação de obtenção: o ícone do item sobe e some sobre Neko — a
## recompensa entra direto no inventário, sem janela de baú.
func _spawn_item_get(player: Node3D) -> void:
	var icon := Sprite3D.new()
	icon.texture = load(UiTheme.TEX_ITEM_SWORD)
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.pixel_size = 0.01
	icon.no_depth_test = true
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(icon)
	icon.global_position = player.global_position + Vector3(0, 2.1, 0)
	var tween := icon.create_tween().set_parallel(true)
	tween.tween_property(icon, "position:y", icon.position.y + 0.5, 1.1)
	tween.tween_property(icon, "modulate:a", 0.0, 1.1).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(icon.queue_free)
