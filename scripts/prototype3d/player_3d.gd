class_name Player3D
extends CharacterBody3D

## Neko — protótipo 3D third-person (migração 2D→3D, ADR-012).
## FSM explícita preservada do protótipo 2D; as regras de resolução
## permanecem delegadas ao CombatResolver (invariante da seção 3.2 intacto).
## Movimento relativo à câmera com aceleração; facing = -Z local (padrão Godot).

signal combat_message(message: String)
signal player_died

enum State { IDLE, MOVING, ATTACKING, BLOCKING, PARRY_WINDOW, DODGING, HIT, STAGGERED, DEAD }

const ACTIONABLE_STATES: Array[State] = [State.IDLE, State.MOVING, State.BLOCKING]

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox3D = $Hitbox
@onready var camera_rig: CameraRig3D = $CameraRig
@onready var lock_on: LockOnComponent = $LockOn
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var weapon_pivot: Node3D = $Visual/WeaponPivot
@onready var sfx: SfxPlayer = $Sfx

var state: State = State.IDLE

var _state_time: float = 0.0
var _parry_window_elapsed: float = 0.0
var _dodge_direction: Vector3 = Vector3.FORWARD
var _dodge_cooldown_left: float = 0.0
var _attack_buffer_left: float = 0.0
var _dodge_buffer_left: float = 0.0
var _block_buffer_left: float = 0.0
var _current_attack: AttackData
var _body_material: StandardMaterial3D
var _base_albedo := Color(0.85, 0.5, 0.15)


func _ready() -> void:
	health.max_health = CombatDefaults.PLAYER_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.PLAYER_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.PLAYER_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	health.died.connect(_on_died)
	posture.posture_broken.connect(_on_posture_broken)

	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = _base_albedo
	body_mesh.material_override = _body_material

	_current_attack = _build_basic_attack()
	hitbox.attack = _current_attack
	hitbox.end_attack()

	camera_rig.lock_on = lock_on


func _physics_process(delta: float) -> void:
	_dodge_cooldown_left = maxf(_dodge_cooldown_left - delta, 0.0)
	_attack_buffer_left = maxf(_attack_buffer_left - delta, 0.0)
	_dodge_buffer_left = maxf(_dodge_buffer_left - delta, 0.0)
	_block_buffer_left = maxf(_block_buffer_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity.x = 0.0
		velocity.z = 0.0
		return

	if not is_on_floor():
		velocity.y -= CombatDefaults.GRAVITY_3D * delta

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Buffers de entrada (mesmo padrão do protótipo 2D).
	if Input.is_action_just_pressed("attack"):
		_attack_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	if Input.is_action_just_pressed("dodge"):
		_dodge_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	if Input.is_action_just_pressed("lock_on"):
		lock_on.toggle()
		combat_message.emit("Mira: %s" % ("travada" if lock_on.has_target() else "livre"))
	if Input.is_action_just_pressed("switch_target"):
		lock_on.switch_target()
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
	_update_weapon()


# --- Movimento ------------------------------------------------------------

func _camera_relative_direction(input_vec: Vector2) -> Vector3:
	var direction := camera_rig.get_flat_right() * input_vec.x \
			+ camera_rig.get_flat_forward() * -input_vec.y
	return direction.normalized() if direction.length_squared() > 1.0 else direction


func _accelerate(direction: Vector3, delta: float) -> void:
	var desired := direction * CombatDefaults.PLAYER_SPEED_3D
	var planar := Vector3(velocity.x, 0.0, velocity.z)
	planar = planar.move_toward(desired, CombatDefaults.PLAYER_ACCEL_3D * delta)
	velocity.x = planar.x
	velocity.z = planar.z


## Gira o corpo de modo que o -Z local (frente) aponte para direction.
func _face_direction(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.0001:
		return
	var target_yaw := atan2(-direction.x, -direction.z)
	var weight := minf(1.0, CombatDefaults.PLAYER_TURN_SPEED_3D * delta)
	rotation.y += angle_difference(rotation.y, target_yaw) * weight


func _locked_target() -> Node3D:
	return lock_on.target if lock_on.has_target() else null


func _target_direction() -> Vector3:
	var target := _locked_target()
	if target == null:
		return Vector3.ZERO
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	return to_target.normalized()


# --- Estados livres -------------------------------------------------------

func _process_free(delta: float, input_vec: Vector2) -> void:
	if _block_buffer_left > 0.0:
		_block_buffer_left = 0.0
		_start_parry_window()
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if _attack_buffer_left > 0.0:
		_attack_buffer_left = 0.0
		_start_attack()
		return
	if _dodge_buffer_left > 0.0:
		_dodge_buffer_left = 0.0
		_start_dodge(input_vec)
		return
	var direction := _camera_relative_direction(input_vec)
	if direction.length_squared() > 0.001:
		# Com lock-on: strafe — o corpo encara o alvo, não a direção.
		var face := _target_direction()
		if face == Vector3.ZERO:
			face = direction
		_face_direction(face, delta)
		_accelerate(direction, delta)
		state = State.MOVING
	else:
		_accelerate(Vector3.ZERO, delta)
		if _locked_target() != null:
			_face_direction(_target_direction(), delta)
		state = State.IDLE


# --- Defesa ---------------------------------------------------------------

func _start_parry_window() -> void:
	_parry_window_elapsed = 0.0
	_set_state(State.PARRY_WINDOW)
	velocity.x = 0.0
	velocity.z = 0.0


func _process_parry_window() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_parry_window_elapsed += get_physics_process_delta_time()
	if not Input.is_action_pressed("block"):
		_set_state(State.IDLE)
	elif _parry_window_elapsed >= CombatDefaults.PARRY_WINDOW:
		_set_state(State.BLOCKING)


func _process_blocking() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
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


## Estado defensivo consultado pelo CombatResolver (contrato preservado).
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
	velocity.x = 0.0
	velocity.z = 0.0
	if _locked_target() != null:
		_face_direction(_target_direction(), 1.0)


func _process_attacking() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	var total := CombatDefaults.ATTACK_STARTUP + CombatDefaults.ATTACK_ACTIVE + CombatDefaults.ATTACK_RECOVERY
	if _state_time < CombatDefaults.ATTACK_STARTUP:
		pass
	elif _state_time < CombatDefaults.ATTACK_STARTUP + CombatDefaults.ATTACK_ACTIVE:
		if not hitbox.is_active():
			sfx.play(&"swing")
			hitbox.begin_attack()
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


## Arco de golpe da arma placeholder (feedback visual procedural).
func _update_weapon() -> void:
	var swing := 0.0
	if state == State.ATTACKING:
		var active_start := CombatDefaults.ATTACK_STARTUP
		var active_end := active_start + CombatDefaults.ATTACK_ACTIVE
		if _state_time < active_start:
			swing = -1.2 * (_state_time / maxf(active_start, 0.001))
		elif _state_time < active_end:
			var t := (_state_time - active_start) / CombatDefaults.ATTACK_ACTIVE
			swing = lerpf(-1.2, 0.7, t)
		else:
			swing = 0.7 * maxf(0.0, 1.0 - (_state_time - active_end) / maxf(total_swing_recovery(), active_end))
	weapon_pivot.rotation.x = swing


func total_swing_recovery() -> float:
	return CombatDefaults.ATTACK_RECOVERY


# --- Esquiva --------------------------------------------------------------

func _start_dodge(input_vec: Vector2) -> void:
	if _dodge_cooldown_left > 0.0:
		return
	var direction := _camera_relative_direction(input_vec)
	if direction.length_squared() < 0.001:
		direction = facing()
	_dodge_direction = direction.normalized()
	_face_direction(_dodge_direction, 1.0)
	_dodge_cooldown_left = CombatDefaults.DODGE_COOLDOWN
	sfx.play(&"dodge")
	_set_state(State.DODGING)


func _process_dodging() -> void:
	var planar := _dodge_direction * CombatDefaults.DODGE_SPEED_3D
	velocity.x = planar.x
	velocity.z = planar.z
	if _state_time >= CombatDefaults.DODGE_DURATION:
		velocity.x = 0.0
		velocity.z = 0.0
		if Input.is_action_pressed("block"):
			_set_state(State.BLOCKING)
		else:
			_set_state(State.IDLE)


# --- Reações a dano -------------------------------------------------------

func on_hit_taken(attack: AttackData, attacker: Node) -> void:
	if state == State.DEAD:
		return
	sfx.play(&"hurt")
	var knockback := Vector3.ZERO
	if attacker is Node3D:
		var away := global_position - (attacker as Node3D).global_position
		away.y = 0.0
		if away.length_squared() > 0.001:
			knockback = away.normalized() * attack.knockback_strength * 0.02
	velocity.x = knockback.x
	velocity.z = knockback.z
	_set_state(State.HIT)
	_flash_visual(Color(1.0, 0.35, 0.35))


func _process_hit(delta: float) -> void:
	_dampen_planar(delta)
	if _state_time >= CombatDefaults.HIT_REACTION_DURATION:
		_set_state(State.IDLE)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	hitbox.end_attack()
	sfx.play(&"posture_break")
	velocity.x = 0.0
	velocity.z = 0.0
	combat_message.emit("POSTURA QUEBRADA!")
	_set_state(State.STAGGERED)


func _process_staggered(delta: float) -> void:
	_dampen_planar(delta)
	if _state_time >= CombatDefaults.STAGGER_DURATION_PLAYER:
		posture.reset(CombatDefaults.POSTURE_RESET_FRACTION_PLAYER)
		combat_message.emit("Postura recuperada")
		_set_state(State.IDLE)


func _on_died() -> void:
	if state == State.DEAD:
		return
	_set_state(State.DEAD)
	velocity.x = 0.0
	velocity.z = 0.0
	hitbox.end_attack()
	lock_on.clear()
	_body_material.albedo_color = Color(0.4, 0.4, 0.4)
	combat_message.emit("Neko caiu...")
	player_died.emit()


## Retorno após morte: restaura vida/postura e reposiciona no ponto inicial.
func respawn(pos: Vector3) -> void:
	health.reset()
	posture.reset(0.0)
	_body_material.albedo_color = _base_albedo
	global_position = pos
	velocity = Vector3.ZERO
	_set_state(State.IDLE)
	combat_message.emit("De volta à arena")


# --- Resolução de acerto (contrato CombatResolver preservado) -------------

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
			sfx.play(&"perfect_parry")
			_flash_visual(Color(1.0, 0.85, 0.3))
		CombatResolver.Outcome.PARRY:
			combat_message.emit("Parry!")
			sfx.play(&"parry")
			_flash_visual(Color(0.7, 0.8, 1.0))
		CombatResolver.Outcome.BLOCK:
			sfx.play(&"block")
			_flash_visual(Color(0.75, 0.75, 0.85))
		_:
			pass


# --- Utilitários ----------------------------------------------------------

func facing() -> Vector3:
	var forward := -global_transform.basis.z
	forward.y = 0.0
	return forward.normalized()


func _dampen_planar(delta: float) -> void:
	var planar := Vector3(velocity.x, 0.0, velocity.z)
	planar = planar.move_toward(Vector3.ZERO, 8.0 * delta)
	velocity.x = planar.x
	velocity.z = planar.z


func _set_state(new_state: State) -> void:
	state = new_state
	_state_time = 0.0


func _flash_visual(color: Color) -> void:
	_body_material.albedo_color = color
	var tween := create_tween()
	tween.tween_property(_body_material, "albedo_color", _base_albedo, 0.18)
