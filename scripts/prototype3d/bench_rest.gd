class_name BenchRest
extends StaticBody3D

## Banco de descanso (G36 — criador, 16/11/2026): "a ideia de ídolo do
## escultor será um banco de madeira" — primeiro ponto de descanso da
## campanha. Interação com E: Neko senta e o RestMenu abre. A primeira
## interação desbloqueia o mapa no minimapa (arena/hud cuidam disso).

signal interacted(player: Player3D)

const BENCH_SCENE := "res://assets/environment/furniture/Bench.gltf"

@onready var prompt: Label3D = $Prompt

var _nearby_player: Player3D
var _used: bool = false


func _ready() -> void:
	var model: Node3D = (load(BENCH_SCENE) as PackedScene).instantiate()
	model.name = "Model"
	add_child(model)
	# G48 item 5: o texto do prompt é a ligação ATUAL (o tscn trazia "E"
	# fixo — remapear em Configurações precisa trocar a dica também).
	prompt.text = GameSettings.binding_text(&"interact")
	prompt.visible = false
	$InteractArea.body_entered.connect(_on_body_entered)
	$InteractArea.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player3D:
		_nearby_player = body
		prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body == _nearby_player:
		_nearby_player = null
		prompt.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _nearby_player == null:
		return
	if event.is_action_pressed("interact"):
		var player := _nearby_player
		_used = true
		prompt.visible = false
		interacted.emit(player)
		get_viewport().set_input_as_handled()


func was_used() -> bool:
	return _used
