class_name Villager
extends CharacterBody2D

## Aldeão NPC do protótipo — caminha aleatoriamente perto de casa.
## Sem interação/dialogo por ora (missões/diálogos entram na Vertical Slice).

enum State { IDLE, WANDER }

const CELL: int = 24
const ROW_IDLE: int = 0
const ROW_WALK: int = 2
const WANDER_SPEED: float = 40.0

@export var wander_radius: float = 48.0
@export var sheet: Texture2D

@onready var visual: Sprite2D = $Visual

var _home: Vector2
var _state: State = State.IDLE
var _dir: Vector2 = Vector2.DOWN
var _clock: float = 0.0
var _timer: float = 0.0


func _ready() -> void:
	_home = global_position
	_timer = randf_range(1.0, 3.0)
	if sheet != null:
		visual.texture = sheet


func _physics_process(delta: float) -> void:
	_clock += delta
	_timer -= delta
	if _timer <= 0.0:
		if _state == State.IDLE:
			_state = State.WANDER
			_dir = Vector2.RIGHT.rotated(randf() * TAU)
			_timer = randf_range(1.0, 2.5)
		else:
			_state = State.IDLE
			_timer = randf_range(1.5, 4.0)

	match _state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.WANDER:
			if global_position.distance_to(_home) > wander_radius:
				_dir = (_home - global_position).normalized()
			velocity = _dir * WANDER_SPEED

	move_and_slide()
	_update_sprite()


func _update_sprite() -> void:
	var row := ROW_IDLE
	var frame := int(_clock * 3.0) % 2
	if _state == State.WANDER:
		row = ROW_WALK
		frame = int(_clock * 7.0) % 4
	var angle := wrapf(_dir.angle(), 0.0, TAU)
	var col := int(round(angle / (PI / 4.0))) % 8
	visual.region_rect = Rect2(col * CELL, (row + frame) * CELL, CELL, CELL)
