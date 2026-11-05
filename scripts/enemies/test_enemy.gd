class_name TestEnemy
extends CharacterBody2D

## Inimigo de teste do protótipo (ENEMIES.md seção 8).
## Ciclo legível: detectar → perseguir → windup com telegraph → ataque →
## recuperação punível. Interrupção apenas por parry perfeito (flinch) e
## quebra de postura (stagger) — hits comuns não interrompem (poise simples).

signal enemy_died
signal combat_message(message: String)

enum State { IDLE, CHASE, WINDUP, ATTACK, RECOVER, FLINCHED, STAGGERED, DEAD }

const SFX := {
	"telegraph": preload("res://assets/audio/sfx/enemy_telegraph.wav"),
	"posture_break": preload("res://assets/audio/sfx/posture_break.wav"),
	"death": preload("res://assets/audio/sfx/hit.wav"),
}

const BAR_WIDTH: float = 28.0

const CELL: int = 24
# Linhas da spritesheet (tools/asset_generation/generate_sprites.py):
const ROW_IDLE: int = 0      # 2 frames
const ROW_WINDUP: int = 2    # 2 frames (preparação → iminente)
const ROW_ATTACK: int = 4    # 1 frame
const ROW_HIT: int = 5       # 1 frame (flinch/stagger)
const ROW_DEATH: int = 6     # 1 frame

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox = $Hitbox
@onready var visual: Sprite2D = $Visual

var state: State = State.IDLE
var facing: Vector2 = Vector2.LEFT

var _anim_clock: float = 0.0
var _state_time: float = 0.0
var _attack_cooldown_left: float = 0.0
var _player: Node2D
var _attack: AttackData


func _ready() -> void:
	health.max_health = CombatDefaults.ENEMY_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.ENEMY_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.ENEMY_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	health.died.connect(_on_died)
	health.health_changed.connect(func(_c: float, _m: float) -> void: queue_redraw())
	posture.posture_broken.connect(_on_posture_broken)
	posture.posture_changed.connect(func(_c: float, _m: float) -> void: queue_redraw())

	_attack = _build_attack()
	hitbox.attack = _attack
	hitbox.end_attack()


func set_player(player: Node2D) -> void:
	_player = player


func _build_attack() -> AttackData:
	var attack := AttackData.new()
	attack.attack_id = &"enemy_test_slash"
	attack.damage = CombatDefaults.ENEMY_ATTACK_DAMAGE
	attack.posture_damage = CombatDefaults.ENEMY_ATTACK_POSTURE_DAMAGE
	attack.knockback_strength = CombatDefaults.KNOCKBACK_STRENGTH
	return attack


func _physics_process(delta: float) -> void:
	_anim_clock += delta
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity = Vector2.ZERO
		return

	var to_player := Vector2.ZERO
	if _player != null and is_instance_valid(_player):
		to_player = _player.global_position - global_position

	match state:
		State.IDLE:
			_process_idle(to_player)
		State.CHASE:
			_process_chase(to_player)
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
	_update_sprite()
	queue_redraw()


func _update_sprite() -> void:
	var row := ROW_IDLE
	var frame := int(_anim_clock * 4.0) % 2
	match state:
		State.WINDUP:
			row = ROW_WINDUP
			# Fase 1: preparação; fase 2: golpe iminente (sinal para o parry).
			frame = 0 if _state_time < CombatDefaults.ENEMY_WINDUP \
					* CombatDefaults.ENEMY_WINDUP_DEEP_FRACTION else 1
		State.ATTACK:
			row = ROW_ATTACK
			frame = 0
		State.FLINCHED, State.STAGGERED:
			row = ROW_HIT
			frame = 0
		State.DEAD:
			row = ROW_DEATH
			frame = 0
	visual.region_rect = Rect2(_dir_col(facing) * CELL, (row + frame) * CELL, CELL, CELL)


func _dir_col(dir: Vector2) -> int:
	var angle := wrapf(dir.angle(), 0.0, TAU)
	return int(round(angle / (PI / 4.0))) % 8


func _process_idle(to_player: Vector2) -> void:
	velocity = Vector2.ZERO
	if to_player != Vector2.ZERO and to_player.length() <= CombatDefaults.ENEMY_DETECT_RADIUS:
		_set_state(State.CHASE)


func _process_chase(to_player: Vector2) -> void:
	if to_player == Vector2.ZERO:
		velocity = Vector2.ZERO
		_set_state(State.IDLE)
		return
	facing = _snap_eight_directions(to_player)
	velocity = to_player.normalized() * CombatDefaults.ENEMY_SPEED
	if to_player.length() <= CombatDefaults.ENEMY_ATTACK_RANGE and _attack_cooldown_left <= 0.0:
		_play_sfx("telegraph")
		_set_state(State.WINDUP)


func _process_windup(to_player: Vector2) -> void:
	# Telegraph em duas fases: acompanha o alvo no início e trava a direção
	# cedo (ENEMY_WINDUP_TRACK_FRACTION), para que o golpe seja antecipável.
	velocity = Vector2.ZERO
	if _state_time < CombatDefaults.ENEMY_WINDUP * CombatDefaults.ENEMY_WINDUP_TRACK_FRACTION \
			and to_player != Vector2.ZERO:
		facing = _snap_eight_directions(to_player)
	var pulse := 0.5 + 0.5 * sin(_state_time * 25.0)
	visual.modulate = Color(1.0, 1.0 - pulse * 0.7, 1.0 - pulse * 0.7)
	if _state_time >= CombatDefaults.ENEMY_WINDUP:
		visual.modulate = Color.WHITE
		hitbox.position = facing * (CombatDefaults.ENEMY_ATTACK_RANGE * 0.6)
		hitbox.rotation = facing.angle()
		hitbox.begin_attack()
		_set_state(State.ATTACK)


func _process_attack() -> void:
	velocity = Vector2.ZERO
	if _state_time >= CombatDefaults.ENEMY_ATTACK_ACTIVE:
		hitbox.end_attack()
		_set_state(State.RECOVER)


func _process_recover() -> void:
	# Recuperação punível: janela em que Neko pode atacar sem reação.
	velocity = Vector2.ZERO
	if _state_time >= CombatDefaults.ENEMY_RECOVER:
		_attack_cooldown_left = CombatDefaults.ENEMY_ATTACK_COOLDOWN
		_set_state(State.CHASE)


func on_attack_parried(perfect: bool) -> void:
	if state == State.DEAD:
		return
	if perfect:
		# Parry perfeito interrompe o ataque e deixa o inimigo vulnerável.
		hitbox.end_attack()
		velocity = Vector2.ZERO
		_set_state(State.FLINCHED)
		_flash_visual(Color(1.0, 0.9, 0.4))


func on_hit_taken(attack: AttackData, attacker: Node) -> void:
	if state == State.DEAD:
		return
	_flash_visual(Color(1.0, 0.5, 0.5))
	if attacker is Node2D:
		var away := global_position - (attacker as Node2D).global_position
		if away.length_squared() > 0.01:
			velocity = away.normalized() * attack.knockback_strength * 0.5


func _process_flinched(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 800.0 * delta)
	if _state_time >= CombatDefaults.ENEMY_FLINCH_DURATION:
		_attack_cooldown_left = CombatDefaults.ENEMY_ATTACK_COOLDOWN
		_set_state(State.CHASE)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	hitbox.end_attack()
	_play_sfx("posture_break")
	combat_message.emit("Inimigo: POSTURA QUEBRADA!")
	_set_state(State.STAGGERED)
	_flash_visual(Color(0.9, 0.9, 1.0))


func _process_staggered(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, 800.0 * delta)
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
	_play_sfx("death")
	state = State.DEAD
	velocity = Vector2.ZERO
	hitbox.end_attack()
	visual.modulate = Color(0.35, 0.35, 0.35)
	# Recompensa única de morte será concedida pelo sistema de economia futura;
	# o sinal existe para esse propósito e deve disparar uma única vez.
	enemy_died.emit()
	queue_redraw()


func _set_state(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
	visual.modulate = Color.WHITE if new_state != State.WINDUP else visual.modulate


func _snap_eight_directions(v: Vector2) -> Vector2:
	var angle := wrapf(v.angle(), 0.0, TAU)
	var sector := roundi(angle / (PI / 4.0))
	return Vector2.RIGHT.rotated(sector * (PI / 4.0))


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


func _draw() -> void:
	if state == State.DEAD:
		return
	var y := -22.0
	var health_ratio := health.current_health / maxf(health.max_health, 0.001)
	var posture_ratio := posture.current_posture / maxf(posture.max_posture, 0.001)
	draw_rect(Rect2(-BAR_WIDTH * 0.5 - 1.0, y - 1.0, BAR_WIDTH + 2.0, 8.0), Color(0.0, 0.0, 0.0, 0.6))
	draw_rect(Rect2(-BAR_WIDTH * 0.5, y, BAR_WIDTH * health_ratio, 2.0), Color(0.85, 0.25, 0.25))
	# Barra de postura pulsa quando perto da quebra.
	var posture_color := Color(0.35, 0.55, 0.95)
	if posture_ratio > 0.7:
		var blink := 0.6 + 0.4 * absf(sin(_anim_clock * 10.0))
		posture_color = Color(0.95, 0.35, 0.2, blink)
	draw_rect(Rect2(-BAR_WIDTH * 0.5, y + 4.0, BAR_WIDTH * posture_ratio, 2.0), posture_color)
	# Telegraph "!" acima da cabeça durante o windup.
	if state == State.WINDUP:
		var warn := Color(1.0, 0.84, 0.3)
		draw_rect(Rect2(-5.0, -34.0, 10.0, 12.0), Color(0.0, 0.0, 0.0, 0.55))
		draw_rect(Rect2(-1.5, -32.0, 3.0, 6.0), warn)
		draw_rect(Rect2(-1.5, -25.0, 3.0, 2.0), warn)
