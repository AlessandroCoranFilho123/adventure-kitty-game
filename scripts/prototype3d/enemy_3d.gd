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

const CORPSE_LIFETIME: float = 6.0

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox3D = $Hitbox
@onready var telegraph_label: Label3D = $TelegraphLabel
@onready var visual: EnemyVisual3D = $Visual
@onready var sfx: SfxPlayer = $Sfx

var state: State = State.IDLE

var _state_time: float = 0.0
var _attack_cooldown_left: float = 0.0
var _player: Node3D
var _attack: AttackData
## Hit-stop (06/12/2026): congela o inimigo por 0,12 s ao ser atingido.
var _hit_freeze: float = 0.0
## AK-009: empurrão acumulado, decai exponencialmente e é somado à
## velocidade do estado — sobrevive em CHASE/WINDUP/etc.
var _knockback: Vector3 = Vector3.ZERO


## Fumaça de spawn deferida (posição global já resolvida quando roda).
func _spawn_smoke() -> void:
	if not is_inside_tree():
		return
	CombatFx3D.smoke_burst(get_parent(), global_position)


func _ready() -> void:
	health.max_health = CombatDefaults.ENEMY_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.ENEMY_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.ENEMY_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	health.died.connect(_on_died)
	posture.posture_broken.connect(_on_posture_broken)
	# Tipografia dos rótulos 3D (AK-043); marcador de mira sem ▼ (AK-111) —
	# o glifo não existe na Nunito/Cinzel e dependia do fallback do sistema.
	telegraph_label.font = UiTheme.get_body_font()
	visual.lock_marker.font = UiTheme.get_body_font()

	_attack = _build_attack()
	hitbox.attack = _attack
	hitbox.end_attack()

	telegraph_label.visible = false
	visual.setup(self)
	# Fumaça de spawn (06/12/2026): nuvem-núcleo + 8 puffs radiais.
	_spawn_smoke.call_deferred()


## Configuração de MINIBOSS (Q18/G38 — criador 16/11/2026): mais vida,
## maior e com golpes mais fortes. Valores PROVISÓRIOS (PR10) até o
## re-playtest do gate — a spec de ataques próprios (2-3 por Q18) é
## proposta do agente para aprovação do criador.
func set_miniboss() -> void:
	health.max_health = CombatDefaults.MINIBOSS_HEALTH
	health.current_health = health.max_health
	scale = Vector3.ONE * CombatDefaults.MINIBOSS_SCALE
	_attack.damage = CombatDefaults.ENEMY_ATTACK_DAMAGE 			* CombatDefaults.MINIBOSS_DAMAGE_MULTIPLIER


func set_player(player: Node3D) -> void:
	_player = player


func _build_attack() -> AttackData:
	var attack := AttackData.new()
	attack.attack_id = &"enemy_test_slash"
	attack.damage = CombatDefaults.ENEMY_ATTACK_DAMAGE
	# D1: golpes diretos recebidos por Neko causam exclusivamente dano de
	# vida — o ataque inimigo não carrega pressão de postura.
	attack.posture_damage = 0.0
	attack.knockback_strength = CombatDefaults.KNOCKBACK_STRENGTH
	return attack


## Contrato do LockOnComponent.
func is_lockable() -> bool:
	return state != State.DEAD


## Marcador de mira travada (controlado pelo Player3D via LockOnComponent).
func set_lock_marker(on: bool) -> void:
	visual.set_lock_marker(on)


func _physics_process(delta: float) -> void:
	# Hit-stop: IA, timers e animação param por 0,12 s após levar um golpe;
	# o empurrão (knockback) continua integrando — a inércia do impacto não
	# congela, só o inimigo.
	if _hit_freeze > 0.0:
		_hit_freeze = maxf(0.0, _hit_freeze - delta)
		velocity.x = _knockback.x
		velocity.z = _knockback.z
		if is_on_floor():
			velocity.y = 0.0
		else:
			velocity.y -= CombatDefaults.GRAVITY_3D * delta
		_knockback = _knockback.lerp(Vector3.ZERO, 1.0 - exp(-CombatDefaults.KNOCKBACK_DAMP * delta))
		move_and_slide()
		return
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity.x = 0.0
		velocity.z = 0.0
		# AK-004: o cadáver continua animando (queda/desmoronamento).
		visual.tick(delta, state, _state_time)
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

	# AK-009: o knockback sobrevive aos estados de IA — componente próprio
	# com decaimento exponencial, somado à velocidade decidida pelo estado
	# ANTES do movimento (senão o estado a descarta no tick seguinte).
	velocity.x += _knockback.x
	velocity.z += _knockback.z
	_knockback = _knockback.lerp(Vector3.ZERO, 1.0 - exp(-CombatDefaults.KNOCKBACK_DAMP * delta))
	move_and_slide()
	visual.tick(delta, state, _state_time)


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
	# Pulso emissivo do telegraph é responsabilidade da camada visual.
	if _state_time >= CombatDefaults.ENEMY_WINDUP:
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
		# AK-002: STAGGERED tem prioridade sobre FLINCHED — a quebra de
		# postura não pode ser rebaixada por um parry na mesma Troca.
		if posture.is_broken or state == State.STAGGERED:
			return
		# Parry perfeito interrompe o ataque e deixa o inimigo vulnerável.
		hitbox.end_attack()
		velocity.x = 0.0
		velocity.z = 0.0
		_set_state(State.FLINCHED)
		visual.flash(Color(1.0, 0.9, 0.4))


func on_hit_taken(attack: AttackData, attacker: Node) -> void:
	if state == State.DEAD:
		return
	# Feedback de acerto (06/12/2026): branco puro por ~3 frames, hit-stop de
	# 0,12 s e 6 linhas de velocidade radiais por 0,25 s.
	visual.flash_white()
	_hit_freeze = CombatDefaults.HIT_FREEZE_DURATION
	CombatFx3D.speed_lines(get_parent(), global_position + Vector3.UP * 0.9,
			Color.WHITE, CombatFx3D.SPEED_LINES_HIT)
	if attacker is Node3D:
		var away := global_position - (attacker as Node3D).global_position
		away.y = 0.0
		if away.length_squared() > 0.001:
			# AK-009: empurrão em componente próprio (decai e sobrevive ao
			# estado), não em velocity — que o estado sobrescreve no tick.
			_knockback = away.normalized() * attack.knockback_strength * 0.01


func _process_flinched(delta: float) -> void:
	_dampen_planar(delta)
	if _state_time >= CombatDefaults.ENEMY_FLINCH_DURATION:
		_attack_cooldown_left = CombatDefaults.ENEMY_ATTACK_COOLDOWN
		if posture.is_broken:
			# AK-002: quebrou durante o flinch — cai no stagger, nunca volta
			# a perseguir com a postura travada.
			_set_state(State.STAGGERED)
		else:
			_set_state(State.CHASE)


func _on_posture_broken() -> void:
	if state == State.DEAD:
		return
	hitbox.end_attack()
	telegraph_label.visible = false
	sfx.play(&"posture_break")
	combat_message.emit("Inimigo: POSTURA QUEBRADA!")
	_set_state(State.STAGGERED)
	visual.flash(Color(0.9, 0.9, 1.0))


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
		# D4: postura quebrada — janela de punição, dano ampliado (×1,5,
		# somente para inimigos).
		effective = attack.duplicate() as AttackData
		effective.damage = attack.damage * CombatDefaults.STAGGER_DAMAGE_MULT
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
	visual.set_dead()
	# Morte (06/12/2026): 18 linhas de velocidade radiais por 0,25 s.
	CombatFx3D.speed_lines(get_parent(), global_position + Vector3.UP * 0.9,
			Color.WHITE, CombatFx3D.SPEED_LINES_DEATH)
	# O corpo não interfere mais no mundo: sem colisão física e sem
	# detecção por hitboxes — o jogador atravessa a posição do corpo.
	collision_layer = 0
	collision_mask = 0
	$Hurtbox.monitorable = false
	# XP contabilizado diretamente no jogador no instante da morte (N24).
	if _player != null and is_instance_valid(_player) and _player.has_method("add_xp"):
		_player.add_xp(CombatDefaults.ENEMY_XP)
		_spawn_xp_label()
	# Recompensa única de morte será concedida pelo sistema de economia futuro;
	# o sinal existe para esse propósito e deve disparar uma única vez.
	enemy_died.emit()
	# Remoção controlada do corpo após um período apropriado.
	get_tree().create_timer(CORPSE_LIFETIME).timeout.connect(_fade_corpse)


## Desvanece o corpo e o remove sem erros nem vazamentos.
func _fade_corpse() -> void:
	if not is_instance_valid(self) or not is_inside_tree():
		return
	for mesh in _collect_meshes(visual):
		var mat := (mesh as MeshInstance3D).material_override as StandardMaterial3D
		if mat == null:
			continue
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var tween := create_tween()
		tween.tween_property(mat, "albedo_color:a", 0.0, 1.5)
	await get_tree().create_timer(1.6).timeout
	if is_instance_valid(self):
		queue_free()


func _collect_meshes(root: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			result.append(node as MeshInstance3D)
		for child in node.get_children():
			stack.append(child)
	return result


## Indicador flutuante "+N EXP" acima do monstro derrotado (N24).
func _spawn_xp_label() -> void:
	var label := Label3D.new()
	label.text = "+%d EXP" % int(CombatDefaults.ENEMY_XP)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.6, 0.9, 1.0)
	label.font_size = 40
	label.outline_size = 10
	label.pixel_size = 0.01
	add_child(label)
	label.position = Vector3(0, 1.6, 0)
	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", 2.6, 1.2)
	tween.tween_property(label, "modulate:a", 0.0, 1.2)
	tween.chain().tween_callback(label.queue_free)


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
