class_name Enemy3D
extends CharacterBody3D

## Inimigo de teste do protótipo 3D (port de test_enemy.gd, ADR-012).
## Ciclo legível preservado: detectar → perseguir → windup com telegraph →
## ataque → recuperação punível. Interrupção apenas por parry perfeito
## (flinch) e quebra de postura (stagger) — hits comuns não interrompem.
## Movimento direto no plano (arena plana); NavigationAgent3D entra quando
## houver geometria de navegação real.

signal enemy_died
signal combat_message(message: String)

enum State { IDLE, CHASE, WINDUP, ATTACK, RECOVER, FLINCHED, STAGGERED, DEAD }

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox3D = $Hitbox
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var telegraph_label: Label3D = $TelegraphLabel
@onready var health_bar: MeshInstance3D = $Bars/HealthBar
@onready var posture_bar: MeshInstance3D = $Bars/PostureBar
@onready var sfx: SfxPlayer = $Sfx

var state: State = State.IDLE

var _state_time: float = 0.0
var _attack_cooldown_left: float = 0.0
var _player: Node3D
var _attack: AttackData
var _body_material: StandardMaterial3D
var _base_albedo := Color(0.6, 0.2, 0.2)


func _ready() -> void:
	health.max_health = CombatDefaults.ENEMY_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.ENEMY_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.ENEMY_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	health.died.connect(_on_died)
	health.health_changed.connect(_update_bars)
	posture.posture_broken.connect(_on_posture_broken)
	posture.posture_changed.connect(_update_bars)

	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = _base_albedo
	body_mesh.material_override = _body_material

	_attack = _build_attack()
	hitbox.attack = _attack
	hitbox.end_attack()

	telegraph_label.visible = false
	_update_bars()


func set_player(player: Node3D) -> void:
	_player = player


func _build_attack() -> AttackData:
	var attack := AttackData.new()
	attack.attack_id = &"enemy_test_slash"
	attack.damage = CombatDefaults.ENEMY_ATTACK_DAMAGE
	attack.posture_damage = CombatDefaults.ENEMY_ATTACK_POSTURE_DAMAGE
	attack.knockback_strength = CombatDefaults.KNOCKBACK_STRENGTH
	return attack


## Contrato do LockOnComponent.
func is_lockable() -> bool:
	return state != State.DEAD


func _physics_process(delta: float) -> void:
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity.x = 0.0
		velocity.z = 0.0
		return

	if not is_on_floor():
		velocity.y -= CombatDefaults.GRAVITY_3D * delta

	var to_player := Vector3.ZERO
	if _player != null and is_instance_valid(_player):
		to_player = _player.global_position - global_position
		to_player.y = 0.0

	match state:
		State.IDLE:
			_process_idle(to_player)
		State.CHASE:
			_process_chase(to_player, delta)
		State.WINDUP:
			_process_windup(to_player)
		State.ATTACK:
			_process_attack()
		State.RECOVER:
			_process_recover()
		State.FLINCHED:
			_process_flinched(delta)
		State.STAGGERED:
			_process_staggered(delta)

	move_and_slide()


# --- Estados --------------------------------------------------------------

func _process_idle(to_player: Vector3) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if to_player.length() <= CombatDefaults.ENEMY_DETECT_RADIUS_3D:
		_set_state(State.CHASE)


func _process_chase(to_player: Vector3, delta: float) -> void:
	if to_player.length() < 0.001:
		velocity.x = 0.0
		velocity.z = 0.0
		_set_state(State.IDLE)
		return
	_face_direction(to_player, delta)
	if to_player.length() <= CombatDefaults.ENEMY_ATTACK_RANGE_3D:
		velocity.x = 0.0
		velocity.z = 0.0
		if _attack_cooldown_left <= 0.0:
			sfx.play(&"telegraph")
			_set_state(State.WINDUP)
	else:
		var planar := to_player.normalized() * CombatDefaults.ENEMY_SPEED_3D
		velocity.x = planar.x
		velocity.z = planar.z


func _process_windup(to_player: Vector3) -> void:
	# Telegraph em duas fases: acompanha o alvo no início e trava a direção
	# cedo, para que o golpe seja antecipável (mesma regra do protótipo 2D).
	velocity.x = 0.0
	velocity.z = 0.0
	if _state_time < CombatDefaults.ENEMY_WINDUP * CombatDefaults.ENEMY_WINDUP_TRACK_FRACTION \
			and to_player.length() > 0.001:
		_face_direction(to_player, 1.0)
	var pulse := 0.5 + 0.5 * sin(_state_time * 25.0)
	_body_material.albedo_color = Color(_base_albedo.r, _base_albedo.g * (1.0 - pulse * 0.7), _base_albedo.b * (1.0 - pulse * 0.7))
	if _state_time >= CombatDefaults.ENEMY_WINDUP:
		_body_material.albedo_color = _base_albedo
		hitbox.begin_attack()
		_set_state(State.ATTACK)


func _process_attack() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if _state_time >= CombatDefaults.ENEMY_ATTACK_ACTIVE:
		hitbox.end_attack()
		_set_state(State.RECOVER)


func _process_recover() -> void:
	# Recuperação punível: janela em que Neko pode atacar sem reação.
	velocity.x = 0.0
	velocity.z = 0.0
	if _state_time >= CombatDefaults.ENEMY_RECOVER:
		_attack_cooldown_left = CombatDefaults.ENEMY_ATTACK_COOLDOWN
		_set_state(State.CHASE)


func on_attack_parried(perfect: bool) -> void:
	if state == State.DEAD:
		return
	if perfect:
		# Parry perfeito interrompe o ataque e deixa o inimigo vulnerável.
		hitbox.end_attack()
		velocity.x = 0.0
		velocity.z = 0.0
		_set_state(State.FLINCHED)
		_flash_visual(Color(1.0, 0.9, 0.4))


func on_hit_taken(attack: AttackData, attacker: Node) -> void:
	if state == State.DEAD:
		return
	_flash_visual(Color(1.0, 0.5, 0.5))
	if attacker is Node3D:
		var away := global_position - (attacker as Node3D).global_position
		away.y = 0.0
		if away.length_squared() > 0.001:
			var planar := away.normalized() * attack.knockback_strength * 0.01
			velocity.x = planar.x
			velocity.z = planar.z


func _process_flinched(delta: float) -> void:
	_dampen_planar(delta)
	if _state_time >= CombatDefaults.ENEMY_FLINCH_DURATION:
		_attack_cooldown_left = CombatDefaults.ENEMY_ATTACK_COOLDOWN
		_set_state(State.CHASE)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	hitbox.end_attack()
	telegraph_label.visible = false
	sfx.play(&"posture_break")
	combat_message.emit("Inimigo: POSTURA QUEBRADA!")
	_set_state(State.STAGGERED)
	_flash_visual(Color(0.9, 0.9, 1.0))


func _process_staggered(delta: float) -> void:
	_dampen_planar(delta)
	if _state_time >= CombatDefaults.STAGGER_DURATION_ENEMY:
		posture.reset(CombatDefaults.POSTURE_RESET_FRACTION_ENEMY)
		_set_state(State.CHASE)


func receive_hit(attack: AttackData, source_hitbox: Node) -> void:
	if state == State.DEAD:
		return
	var effective := attack
	if state == State.STAGGERED:
		# Postura quebrada: janela de punição — dano ampliado, postura reduzida.
		effective = attack.duplicate() as AttackData
		effective.damage = attack.damage * CombatDefaults.STAGGER_DAMAGE_MULT
		effective.posture_damage = attack.posture_damage * 0.5
	var outcome := CombatResolver.resolve_attack(effective, false, CombatResolver.DefenseState.NONE, 0.0)
	var attacker := source_hitbox.get_parent() as Node
	CombatResolver.apply_outcome(self, attacker, effective, outcome)


func _on_died() -> void:
	if state == State.DEAD:
		return
	sfx.play(&"death")
	state = State.DEAD
	telegraph_label.visible = false
	hitbox.end_attack()
	velocity.x = 0.0
	velocity.z = 0.0
	_body_material.albedo_color = Color(0.35, 0.35, 0.35)
	# Recompensa única de morte será concedida pelo sistema de economia futuro;
	# o sinal existe para esse propósito e deve disparar uma única vez.
	enemy_died.emit()
	_update_bars(0.0, health.max_health)


# --- Utilitários ----------------------------------------------------------

func _face_direction(direction: Vector3, delta: float) -> void:
	var target_yaw := atan2(-direction.x, -direction.z)
	var weight := minf(1.0, 10.0 * delta)
	rotation.y += angle_difference(rotation.y, target_yaw) * weight


func _dampen_planar(delta: float) -> void:
	var planar := Vector3(velocity.x, 0.0, velocity.z)
	planar = planar.move_toward(Vector3.ZERO, 8.0 * delta)
	velocity.x = planar.x
	velocity.z = planar.z


func _set_state(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
	# Telegraph "!" apenas no windup (mesma leitura do protótipo 2D).
	telegraph_label.visible = new_state == State.WINDUP


func _flash_visual(color: Color) -> void:
	_body_material.albedo_color = color
	var tween := create_tween()
	tween.tween_property(_body_material, "albedo_color", _base_albedo, 0.18)


func _update_bars(_current: float = -1.0, _maximum: float = -1.0) -> void:
	if state == State.DEAD:
		health_bar.scale.x = 0.001
		posture_bar.scale.x = 0.001
		return
	var health_ratio := health.current_health / maxf(health.max_health, 0.001)
	var posture_ratio := posture.current_posture / maxf(posture.max_posture, 0.001)
	health_bar.scale.x = maxf(health_ratio, 0.001)
	posture_bar.scale.x = maxf(posture_ratio, 0.001)
