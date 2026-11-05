class_name Player
extends CharacterBody2D

## Neko — personagem controlável (GDD.md seção 3, protótipo técnico).
## FSM explícita (ADR-006). Regras de resolução delegadas ao CombatResolver.

signal combat_message(message: String)
signal player_died

enum State { IDLE, MOVING, ATTACKING, BLOCKING, PARRY_WINDOW, DODGING, HIT, STAGGERED, DEAD }

const SFX := {
	"swing": preload("res://assets/audio/sfx/swing.wav"),
	"block": preload("res://assets/audio/sfx/block.wav"),
	"parry": preload("res://assets/audio/sfx/parry.wav"),
	"perfect_parry": preload("res://assets/audio/sfx/perfect_parry.wav"),
	"posture_break": preload("res://assets/audio/sfx/posture_break.wav"),
	"dodge": preload("res://assets/audio/sfx/dodge.wav"),
	"hurt": preload("res://assets/audio/sfx/enemy_hit.wav"),
}

const ACTIONABLE_STATES: Array[State] = [State.IDLE, State.MOVING, State.BLOCKING]

const CELL: int = 24
# Linhas da spritesheet (gerada por tools/asset_generation/generate_sprites.py):
const ROW_IDLE: int = 0      # 2 frames
const ROW_WALK: int = 2      # 4 frames
const ROW_ATTACK: int = 6    # 3 frames
const ROW_BLOCK: int = 9     # 1 frame
const ROW_DODGE: int = 10    # 1 frame
const ROW_HIT: int = 11      # 1 frame (usado também em stagger)
const ROW_DEATH: int = 12    # 1 frame

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox = $Hitbox
@onready var visual: Sprite2D = $Visual
@onready var camera: Camera2D = $Camera2D

var state: State = State.IDLE
var facing: Vector2 = Vector2.DOWN

var _anim_clock: float = 0.0
var _state_time: float = 0.0
var _parry_window_elapsed: float = 0.0
var _dodge_direction: Vector2 = Vector2.DOWN
var _dodge_cooldown_left: float = 0.0
var _attack_buffer_left: float = 0.0
var _dodge_buffer_left: float = 0.0
var _block_buffer_left: float = 0.0
var _current_attack: AttackData


func _ready() -> void:
	health.max_health = CombatDefaults.PLAYER_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.PLAYER_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.PLAYER_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	health.died.connect(_on_died)
	posture.posture_broken.connect(_on_posture_broken)

	_current_attack = _build_basic_attack()
	hitbox.attack = _current_attack
	hitbox.end_attack()
	_update_sprite()


func _physics_process(delta: float) -> void:
	_anim_clock += delta
	_dodge_cooldown_left = maxf(_dodge_cooldown_left - delta, 0.0)
	_attack_buffer_left = maxf(_attack_buffer_left - delta, 0.0)
	_dodge_buffer_left = maxf(_dodge_buffer_left - delta, 0.0)
	_block_buffer_left = maxf(_block_buffer_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity = Vector2.ZERO
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Buffers de entrada (prompt mestre 5.4): ataque, esquiva e parry
	if Input.is_action_just_pressed("attack"):
		_attack_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	if Input.is_action_just_pressed("dodge"):
		_dodge_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	if Input.is_action_just_pressed("block"):
		if state in ACTIONABLE_STATES:
			_start_parry_window()
		else:
			_block_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW

	match state:
		State.IDLE, State.MOVING:
			_process_free(delta, input_vec)
		State.PARRY_WINDOW:
			_process_parry_window()
		State.BLOCKING:
			_process_blocking()
		State.ATTACKING:
			_process_attacking()
		State.DODGING:
			_process_dodging()
		State.HIT:
			_process_hit(delta)
		State.STAGGERED:
			_process_staggered(delta)

	move_and_slide()
	_update_sprite()


# --- Estados livres -------------------------------------------------------

func _process_free(_delta: float, input_vec: Vector2) -> void:
	if _block_buffer_left > 0.0:
		_block_buffer_left = 0.0
		_start_parry_window()
		velocity = Vector2.ZERO
		return
	if _attack_buffer_left > 0.0:
		_attack_buffer_left = 0.0
		_start_attack()
		return
	if _dodge_buffer_left > 0.0:
		_dodge_buffer_left = 0.0
		_start_dodge(input_vec)
		return
	if input_vec != Vector2.ZERO:
		facing = _snap_eight_directions(input_vec)
		velocity = input_vec * CombatDefaults.PLAYER_SPEED
		state = State.MOVING
	else:
		velocity = Vector2.ZERO
		state = State.IDLE


# --- Defesa ---------------------------------------------------------------

func _start_parry_window() -> void:
	_parry_window_elapsed = 0.0
	_set_state(State.PARRY_WINDOW)
	velocity = Vector2.ZERO


func _process_parry_window() -> void:
	velocity = Vector2.ZERO
	_parry_window_elapsed += get_physics_process_delta_time()
	if not Input.is_action_pressed("block"):
		_set_state(State.IDLE)
	elif _parry_window_elapsed >= CombatDefaults.PARRY_WINDOW:
		_set_state(State.BLOCKING)


func _process_blocking() -> void:
	velocity = Vector2.ZERO
	if _dodge_buffer_left > 0.0:
		_dodge_buffer_left = 0.0
		_start_dodge(Vector2.ZERO)
		return
	if _attack_buffer_left > 0.0:
		_attack_buffer_left = 0.0
		_start_attack()
		return
	if not Input.is_action_pressed("block"):
		_set_state(State.IDLE)


## Estado defensivo consultado pelo CombatResolver.
func get_defense_state() -> int:
	match state:
		State.PARRY_WINDOW:
			return CombatResolver.DefenseState.PARRY_WINDOW
		State.BLOCKING:
			return CombatResolver.DefenseState.BLOCKING
		_:
			return CombatResolver.DefenseState.NONE


func get_parry_window_elapsed() -> float:
	return _parry_window_elapsed


func is_invulnerable() -> bool:
	return state == State.DODGING and _state_time <= CombatDefaults.DODGE_IFRAMES


# --- Ataque ---------------------------------------------------------------

func _build_basic_attack() -> AttackData:
	var attack := AttackData.new()
	attack.attack_id = &"neko_basic_sword"
	attack.damage = CombatDefaults.ATTACK_DAMAGE
	attack.posture_damage = CombatDefaults.ATTACK_POSTURE_DAMAGE
	attack.knockback_strength = CombatDefaults.KNOCKBACK_STRENGTH
	return attack


func _start_attack() -> void:
	hitbox.end_attack()
	_set_state(State.ATTACKING)
	velocity = Vector2.ZERO


func _process_attacking() -> void:
	velocity = Vector2.ZERO
	var total := CombatDefaults.ATTACK_STARTUP + CombatDefaults.ATTACK_ACTIVE + CombatDefaults.ATTACK_RECOVERY
	if _state_time < CombatDefaults.ATTACK_STARTUP:
		pass
	elif _state_time < CombatDefaults.ATTACK_STARTUP + CombatDefaults.ATTACK_ACTIVE:
		if not hitbox.is_active():
			_play_sfx("swing")
			hitbox.begin_attack()
		hitbox.position = facing * CombatDefaults.ATTACK_HITBOX_OFFSET
		hitbox.rotation = facing.angle()
	else:
		if hitbox.is_active():
			hitbox.end_attack()
		if _state_time >= total:
			hitbox.end_attack()
			if _attack_buffer_left > 0.0:
				_attack_buffer_left = 0.0
				_start_attack()
			else:
				_set_state(State.IDLE)


# --- Esquiva --------------------------------------------------------------

func _start_dodge(input_vec: Vector2) -> void:
	if _dodge_cooldown_left > 0.0:
		return
	_dodge_direction = input_vec.normalized() if input_vec != Vector2.ZERO else facing
	if input_vec != Vector2.ZERO:
		facing = _snap_eight_directions(input_vec)
	_dodge_cooldown_left = CombatDefaults.DODGE_COOLDOWN
	_play_sfx("dodge")
	_set_state(State.DODGING)


func _process_dodging() -> void:
	velocity = _dodge_direction * CombatDefaults.DODGE_SPEED
	if _state_time >= CombatDefaults.DODGE_DURATION:
		velocity = Vector2.ZERO
		if Input.is_action_pressed("block"):
			_set_state(State.BLOCKING)
		else:
			_set_state(State.IDLE)


# --- Reações a dano -------------------------------------------------------

func on_hit_taken(attack: AttackData, attacker: Node) -> void:
	if state == State.DEAD:
		return
	_play_sfx("hurt")
	var knockback := Vector2.ZERO
	if attacker is Node2D:
		var away := global_position - (attacker as Node2D).global_position
		if away.length_squared() > 0.01:
			knockback = away.normalized() * attack.knockback_strength
	velocity = knockback
	_set_state(State.HIT)
	_flash_visual(Color(1.0, 0.35, 0.35))


func _process_hit(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 800.0 * delta)
	if _state_time >= CombatDefaults.HIT_REACTION_DURATION:
		velocity = Vector2.ZERO
		_set_state(State.IDLE)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	hitbox.end_attack()
	_play_sfx("posture_break")
	velocity = Vector2.ZERO
	combat_message.emit("POSTURA QUEBRADA!")
	_set_state(State.STAGGERED)


func _process_staggered(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 800.0 * delta)
	# Pisca enquanto vulnerável (postura quebrada).
	visual.modulate.a = 0.55 + 0.45 * absf(sin(_state_time * 18.0))
	if _state_time >= CombatDefaults.STAGGER_DURATION_PLAYER:
		visual.modulate.a = 1.0
		posture.reset(CombatDefaults.POSTURE_RESET_FRACTION_PLAYER)
		combat_message.emit("Postura recuperada")
		_set_state(State.IDLE)


func _on_died() -> void:
	if state == State.DEAD:
		return
	_set_state(State.DEAD)
	velocity = Vector2.ZERO
	hitbox.end_attack()
	visual.modulate = Color(0.4, 0.4, 0.4)
	combat_message.emit("Neko caiu...")
	player_died.emit()


## Retorno após morte: restaura vida/postura e reposiciona no ponto de respawn.
func respawn(pos: Vector2) -> void:
	health.reset()
	posture.reset(0.0)
	visual.modulate = Color.WHITE
	facing = Vector2.DOWN
	global_position = pos
	velocity = Vector2.ZERO
	_set_state(State.IDLE)
	combat_message.emit("De volta à vila")


# --- Resolução de acerto --------------------------------------------------

func receive_hit(attack: AttackData, source_hitbox: Node) -> void:
	if state == State.DEAD:
		return
	var outcome := CombatResolver.resolve_attack(
		attack, is_invulnerable(), get_defense_state(), _parry_window_elapsed)
	var attacker := source_hitbox.get_parent() as Node
	var result := CombatResolver.apply_outcome(self, attacker, attack, outcome)
	_present_combat_result(result)


func _present_combat_result(result: Dictionary) -> void:
	match int(result["outcome"]):
		CombatResolver.Outcome.EVADED:
			combat_message.emit("Esquiva!")
		CombatResolver.Outcome.PERFECT_PARRY:
			combat_message.emit("PARRY PERFEITO!")
			_play_sfx("perfect_parry")
			_flash_visual(Color(1.0, 0.85, 0.3))
		CombatResolver.Outcome.PARRY:
			combat_message.emit("Parry!")
			_play_sfx("parry")
			_flash_visual(Color(0.7, 0.8, 1.0))
		CombatResolver.Outcome.BLOCK:
			_play_sfx("block")
			_flash_visual(Color(0.75, 0.75, 0.85))
		_:
			pass


# --- Utilitários ----------------------------------------------------------

func _set_state(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


func _snap_eight_directions(v: Vector2) -> Vector2:
	var angle := wrapf(v.angle(), 0.0, TAU)
	var sector := roundi(angle / (PI / 4.0))
	return Vector2.RIGHT.rotated(sector * (PI / 4.0))


func _update_sprite() -> void:
	var row := ROW_IDLE
	var frame := 0
	match state:
		State.IDLE:
			row = ROW_IDLE
			frame = int(_anim_clock * 3.0) % 2
		State.MOVING:
			row = ROW_WALK
			frame = int(_anim_clock * 8.0) % 4
		State.ATTACKING:
			row = ROW_ATTACK
			if _state_time < CombatDefaults.ATTACK_STARTUP:
				frame = 0
			elif _state_time < CombatDefaults.ATTACK_STARTUP + CombatDefaults.ATTACK_ACTIVE:
				frame = 1
			else:
				frame = 2
		State.BLOCKING, State.PARRY_WINDOW:
			row = ROW_BLOCK
		State.DODGING:
			row = ROW_DODGE
		State.HIT, State.STAGGERED:
			row = ROW_HIT
		State.DEAD:
			row = ROW_DEATH
	visual.region_rect = Rect2(_dir_col(facing) * CELL, (row + frame) * CELL, CELL, CELL)


## Coluna da spritesheet para a direção atual (E, SE, S, SW, W, NW, N, NE).
func _dir_col(dir: Vector2) -> int:
	var angle := wrapf(dir.angle(), 0.0, TAU)
	return int(round(angle / (PI / 4.0))) % 8


func _flash_visual(color: Color) -> void:
	visual.modulate = color
	var tween := create_tween()
	tween.tween_property(visual, "modulate", Color.WHITE, 0.18)


func _play_sfx(sfx_name: String) -> void:
	if not SFX.has(sfx_name):
		return
	var player := AudioStreamPlayer.new()
	player.stream = SFX[sfx_name]
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
