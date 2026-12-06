class_name Player3D
extends CharacterBody3D

## Neko — protótipo 3D third-person (migração 2D→3D, ADR-012).
## FSM explícita preservada do protótipo 2D; as regras de resolução
## permanecem delegadas ao CombatResolver (invariante da seção 3.2 intacto).
## Movimento relativo à câmera com aceleração; facing = -Z local (padrão Godot).

signal combat_message(message: String)
signal player_died
signal xp_gained(amount: float)
signal crunchies_changed(amount: float)
signal cure_changed(charges: int)
signal level_gained(level: int, points: int)

enum State { IDLE, MOVING, ATTACKING, BLOCKING, PARRY_WINDOW, DODGING, HIT, STAGGERED, DEAD }

const ACTIONABLE_STATES: Array[State] = [State.IDLE, State.MOVING, State.BLOCKING]

@onready var health: HealthComponent = $Health
@onready var posture: PostureComponent = $Posture
@onready var hitbox: Hitbox3D = $Hitbox
@onready var camera_rig: CameraRig3D = $CameraRig
@onready var lock_on: LockOnComponent = $LockOn
@onready var visual: PlayerVisual3D = $Visual
@onready var sfx: SfxPlayer = $Sfx

## Inventário do jogador (G9) — interface em InventoryUi, persistido nos saves.
var inventory: Inventory

var state: State = State.IDLE

## Experiência acumulada desde o início (N24) — a árvore de habilidades
## permanece bloqueada até o arco de As Terras de Ourobor.
var xp_total: float = 0.0
## Progressão (FASE 3 3.6 — G22/Q8): nível e pontos (1 por nível).
var level: int = 1
var skill_points: int = 0
## Pílula Curativa (FASE 3 3.2 — G18/Q5): cargas restauradas nos descansos.
var cure_charges: int = CombatDefaults.CURE_CHARGES_MAX
var cure_use_left: float = 0.0
## Ponto de descanso ativo (FASE 3 3.1 — Q6): respawn da morte.
var last_rest_position: Vector3 = Vector3.ZERO
var has_last_rest: bool = false
## FASE 3 3.4: ataque carregado (Q10) e arco (recarga).
var _attack_hold: float = 0.0
var _charged_fired: bool = false
var _bow_reload_left: float = 0.0
## FASE 3 3.5: queda (G32 — dano só em quedas muito altas).
var _fall_peak_y: float = 0.0
var _was_on_floor: bool = true

## Crunchies acumulado (G23): toda fonte de XP concede Crunchies = XP × 2,
## creditado automaticamente; na morte, perde exatamente 5% do carregado.
var crunchies_total: float = 0.0

## Espada equipada (criador, 15/11/2026): Neko começa SEM espada na fase de
## abertura (casa → Kirigakure) e o ataque fica bloqueado até o baú da mata.
## O default true mantém o protótipo e as suítes com a espada equipada.
var has_sword: bool = true:
	set(value):
		has_sword = value
		if visual != null:
			visual.weapon_pivot.visible = value


## Concede a espada (baú da mata) — habilita o ataque e o visual.
func gain_sword() -> void:
	has_sword = true


## Sentado no banco de descanso (G36, criador 16/11/2026): movimento e
## ações bloqueados; o RestMenu controla sentar/levantar.
## Corrida (G37 — criador, 16/11/2026): segurar Shift >= limiar (após o
## dash do toque) ou analógico esquerdo totalmente inclinado.
var running: bool = false

## Sentado no banco de descanso (G36, criador 16/11/2026): movimento e
## ações bloqueados; o RestMenu controla sentar/levantar.
var sitting: bool = false
var _sit_base_y: float = 0.0
## Tween ativo de sentar/levantar — matado ao trocar de estado ou ao
## reposicionar Neko (teleporte/respawn), evitando que ele "puxe" o
## jogador de volta ao banco depois de movido.
var _seat_tween: Tween


## Animação rápida de sentar no banco (G36): Neko se assenta no assento e
## trava ações; o RestMenu cuida do menu e do levantar.
func sit(seat_position: Vector3) -> void:
	if sitting:
		return
	sitting = true
	_sit_base_y = global_position.y
	velocity = Vector3.ZERO
	if lock_on.has_target():
		lock_on.toggle()
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	_seat_tween = create_tween()
	# PROCESS: o RestMenu pausa a árvore — sem isso o tween congela no
	# meio do caminho e o levantar briga com ele pela posição.
	_seat_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_seat_tween.tween_property(self, "global_position", seat_position, 0.25) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	visual.set_seated(true)


## Levanta do banco — volta ao chão com a postura normal.
func stand() -> void:
	if not sitting:
		return
	var ground := Vector3(global_position.x, _sit_base_y, global_position.z)
	sitting = false
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	_seat_tween = create_tween()
	_seat_tween.tween_property(self, "global_position", ground, 0.25) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	visual.set_seated(false)


## Levanta direto em uma posição (viagem rápida — G36): sem tween, o
## jogador aparece de pé no destino.
func stand_at(stand_position: Vector3) -> void:
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	sitting = false
	visual.set_seated(false)
	global_position = stand_position


## Cancela tween de assento pendente — chamado antes de teleportes
## programáticos (suíte de teste) para a posição não ser sobrescrita.
func cancel_seat_tween() -> void:
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	_seat_tween = null

var _state_time: float = 0.0
var _parry_window_elapsed: float = 0.0
## D3: cooldown de reabertura da janela de parry perfeito.
var _parry_cooldown_left: float = 0.0
## Q11: debounce da roda do mouse para troca de alvos.
var _target_switch_debounce: float = 0.0
var _dodge_direction: Vector3 = Vector3.FORWARD
var _dodge_cooldown_left: float = 0.0
var _attack_buffer_left: float = 0.0
var _dodge_buffer_left: float = 0.0
var _block_buffer_left: float = 0.0
var _current_attack: AttackData
var _marked_target: Node3D
var _event_sfx: EventSfx
var _level_up_stream: AudioStream

const SFX_CHEST_OPEN := "res://assets/audio/sfx/events/chest_open.mp3"


func _ready() -> void:
	health.max_health = CombatDefaults.PLAYER_MAX_HEALTH
	health.current_health = health.max_health
	posture.max_posture = CombatDefaults.PLAYER_MAX_POSTURE
	posture.recovery_rate = CombatDefaults.PLAYER_POSTURE_RECOVERY_RATE
	posture.recovery_delay = CombatDefaults.POSTURE_RECOVERY_DELAY

	# SFX de evento (level-up usa o mesmo som de abrir baú — criador, 06/12/2026).
	_event_sfx = EventSfx.new()
	_event_sfx.name = "EventSfx"
	add_child(_event_sfx)

	health.died.connect(_on_died)
	posture.posture_broken.connect(_on_posture_broken)
	inventory = Inventory.new()
	inventory.name = "Inventory"
	add_child(inventory)

	_current_attack = _build_basic_attack()
	hitbox.attack = _current_attack
	hitbox.end_attack()

	camera_rig.lock_on = lock_on
	lock_on.target_changed.connect(_on_lock_target_changed)


func _physics_process(delta: float) -> void:
	if sitting:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_dodge_cooldown_left = maxf(_dodge_cooldown_left - delta, 0.0)
	_parry_cooldown_left = maxf(_parry_cooldown_left - delta, 0.0)
	_target_switch_debounce = maxf(_target_switch_debounce - delta, 0.0)
	_attack_buffer_left = maxf(_attack_buffer_left - delta, 0.0)
	_dodge_buffer_left = maxf(_dodge_buffer_left - delta, 0.0)
	_block_buffer_left = maxf(_block_buffer_left - delta, 0.0)
	_state_time += delta

	if state == State.DEAD:
		velocity.x = 0.0
		velocity.z = 0.0
		# AK-004: o corpo continua animando (queda/desmoronamento).
		visual.tick(delta, state, _state_time, false, Vector3.ZERO)
		return

	# FASE 3 3.2 (G18): o USO da Pílula trava ações e mantém Neko
	# VULNERÁVEL durante a animação (procedural, no visual).
	if cure_use_left > 0.0:
		cure_use_left = maxf(cure_use_left - delta, 0.0)
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= CombatDefaults.GRAVITY_3D * delta
		move_and_slide()
		visual.tick(delta, State.IDLE, _state_time, false, Vector3.ZERO)
		return

	if not is_on_floor():
		velocity.y -= CombatDefaults.GRAVITY_3D * delta

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Corrida (G46 — criador): Control segurado + movimento (Control sozinho
	# não faz nada; Shift segue só para a esquiva). Gamepad: analógico cheio.
	running = (Input.is_action_pressed("run_modifier") and input_vec.length() > 0.0) \
			or input_vec.length() >= CombatDefaults.RUN_STICK_THRESHOLD

	# Buffers de entrada (mesmo padrão do protótipo 2D). Sem espada
	# equipada, o ataque não é bufferizado nem executado.
	if has_sword and Input.is_action_just_pressed("attack"):
		_attack_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	# FASE 3 3.2 (G18): uso da Pílula (PD-21: ação SEM tecla padrão).
	if Input.is_action_just_pressed("use_cure"):
		use_cure()
	# FASE 3 3.4 (Q10): arco (PD-21: ação SEM tecla padrão); recarga 5 s.
	if Input.is_action_just_pressed("use_bow") and _bow_reload_left <= 0.0 \
			and state in ACTIONABLE_STATES:
		_fire_bow()
	if Input.is_action_just_pressed("dodge"):
		_dodge_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW
	if Input.is_action_just_pressed("lock_on"):
		lock_on.toggle()
		combat_message.emit("Mira: %s" % ("travada" if lock_on.has_target() else "livre"))
	# Q11/O34: roda para baixo = próximo, cima = anterior; um alvo por
	# "notch" com debounce de 150 ms para ignorar eventos repetidos.
	if _target_switch_debounce > 0.0:
		pass
	elif Input.is_action_just_pressed("target_next"):
		_target_switch_debounce = CombatDefaults.TARGET_SWITCH_DEBOUNCE
		lock_on.switch_target(1)
	elif Input.is_action_just_pressed("target_prev"):
		_target_switch_debounce = CombatDefaults.TARGET_SWITCH_DEBOUNCE
		lock_on.switch_target(-1)
	if Input.is_action_just_pressed("block"):
		if state in ACTIONABLE_STATES:
			if not _start_parry_window():
				# D3: cooldown da janela — o bloqueio normal permanece.
				if state != State.BLOCKING:
					_set_state(State.BLOCKING)
		else:
			_block_buffer_left = CombatDefaults.INPUT_BUFFER_WINDOW

	# FASE 3 3.5 (G32): rastreio da queda para o dano de queda.
	if is_on_floor() and not _was_on_floor:
		var fall_height := _fall_peak_y - global_position.y
		if fall_height > CombatDefaults.FALL_DAMAGE_MIN_HEIGHT:
			health.take_damage(
					(fall_height - CombatDefaults.FALL_DAMAGE_MIN_HEIGHT)
					* CombatDefaults.FALL_DAMAGE_PER_METER)
	if is_on_floor():
		_fall_peak_y = global_position.y
	elif global_position.y > _fall_peak_y:
		_fall_peak_y = global_position.y
	_was_on_floor = is_on_floor()

	# FASE 3 3.5 (G32): pulo (Espaço/A — ação já documentada).
	if Input.is_action_just_pressed("jump") and is_on_floor() \
			and state in ACTIONABLE_STATES:
		velocity.y = CombatDefaults.JUMP_SPEED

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
	visual.tick(delta, state, _state_time, _is_moving(), _look_point())

	# FASE 3 3.4 (Q10): ataque carregado — SEGURAR o botão por >=0,7 s
	# dispara a versão carregada (2x dano, 1.5x postura); durante a carga
	# Neko está vulnerável (sem estado especial). Startup vulnerável (Q10).
	if has_sword and Input.is_action_pressed("attack") and not sitting \
			and state not in [State.DEAD, State.DODGING]:
		_attack_hold += delta
		if _attack_hold >= CombatDefaults.CHARGE_THRESHOLD and not _charged_fired \
				and state in ACTIONABLE_STATES:
			_charged_fired = true
			_execute_charged_attack()
	else:
		_attack_hold = 0.0
		_charged_fired = false


## Estado para a camada visual (animação apenas apresenta, nunca decide).
func _is_moving() -> bool:
	if state == State.MOVING:
		return true
	return Vector3(velocity.x, 0.0, velocity.z).length() > 0.5


func _look_point() -> Vector3:
	var target := _locked_target()
	return target.global_position if target != null else Vector3.ZERO


## Marcador de lock-on: um único alvo marcado por vez.
func _on_lock_target_changed(target: Node3D) -> void:
	if _marked_target != null and is_instance_valid(_marked_target) \
			and _marked_target != target and _marked_target.has_method("set_lock_marker"):
		_marked_target.set_lock_marker(false)
	_marked_target = target
	if target != null and target.has_method("set_lock_marker"):
		target.set_lock_marker(true)


# --- Movimento ------------------------------------------------------------

func _camera_relative_direction(input_vec: Vector2) -> Vector3:
	var direction := camera_rig.get_flat_right() * input_vec.x \
			+ camera_rig.get_flat_forward() * -input_vec.y
	return direction.normalized() if direction.length_squared() > 1.0 else direction


func _accelerate(direction: Vector3, delta: float) -> void:
	var speed := CombatDefaults.PLAYER_SPEED_3D * (CombatDefaults.RUN_SPEED_MULTIPLIER if running else 1.0)
	var desired := direction * speed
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
		if not _start_parry_window():
			# D3: cooldown da janela de parry ativo — o bloqueio normal
			# permanece disponível.
			_set_state(State.BLOCKING)
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if _attack_buffer_left > 0.0:
		_attack_buffer_left = 0.0
		_start_attack()
		return
	if _dodge_buffer_left > 0.0:
		# AK-120: o buffer só é consumido quando a esquiva realmente começa
		# — um toque durante o cooldown é retido até a janela reabrir.
		if _start_dodge(input_vec):
			_dodge_buffer_left = 0.0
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

## D3: abre a janela de parry perfeito; retorna false se o cooldown de
## reabertura ainda estiver ativo (o bloqueio normal não é afetado).
## Q1: abre a janela de parry perfeito; o cooldown de 0,5 s é contado a
## partir do INÍCIO da tentativa (não do fim) — soltar antes de a janela
## acabar não reinicia; nova tentativa exige soltar e reapertar.
func _start_parry_window() -> bool:
	if _parry_cooldown_left > 0.0:
		return false
	_parry_window_elapsed = 0.0
	_parry_cooldown_left = CombatDefaults.PARRY_WINDOW_COOLDOWN
	_set_state(State.PARRY_WINDOW)
	velocity.x = 0.0
	velocity.z = 0.0
	return true


func _process_parry_window() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_parry_window_elapsed += get_physics_process_delta_time()
	if _parry_window_elapsed >= CombatDefaults.PARRY_WINDOW:
		# Parte E (caso 6 do gate): a janela cumpre sua duração completa
		# mesmo que o botão seja solto no meio — um toque segue defendendo
		# até o fim da janela em vez de expor Neko ao golpe. Q1 segue
		# valendo: o cooldown já corre desde o início da tentativa.
		_set_state(State.BLOCKING if Input.is_action_pressed("block") else State.IDLE)


func _process_blocking() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if _dodge_buffer_left > 0.0:
		# AK-120: buffer retido até o cooldown liberar (ver _start_dodge).
		if _start_dodge(Vector2.ZERO):
			_dodge_buffer_left = 0.0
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
	if not has_sword:
		return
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


# --- Esquiva --------------------------------------------------------------

## D3/AK-120: inicia a esquiva; retorna false se o cooldown ainda estiver
## ativo (o buffer de entrada só é consumido quando ela começa de fato).
func _start_dodge(input_vec: Vector2) -> bool:
	if _dodge_cooldown_left > 0.0:
		return false
	var direction := _camera_relative_direction(input_vec)
	if direction.length_squared() < 0.001:
		direction = facing()
	_dodge_direction = direction.normalized()
	_face_direction(_dodge_direction, 1.0)
	_dodge_cooldown_left = CombatDefaults.DODGE_COOLDOWN
	sfx.play(&"dodge")
	_set_state(State.DODGING)
	return true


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
	# AK-003: encerra a hitbox ativa em qualquer interrupção do ataque —
	# evita hitbox-fantasma durante a reação ao dano.
	hitbox.end_attack()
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
	visual.flash_hit()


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
	visual.set_dead()
	_apply_crunchies_death_penalty()
	player_died.emit()


## Retorno após morte: restaura vida/postura e reposiciona no ponto inicial.
func respawn(pos: Vector3) -> void:
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	_seat_tween = null
	health.reset()
	posture.reset(0.0)
	visual.reset()
	global_position = pos
	velocity = Vector3.ZERO
	_set_state(State.IDLE)
	combat_message.emit("De volta à arena")


## Concede um coração permanente (item de miniboss — O5): +2 meios-corações.
func grant_heart() -> void:
	health.increase_max(2.0)
	combat_message.emit("Coração extra!")


## Experiência é contabilizada diretamente no jogador no instante da morte
## do monstro (N24) — sem item físico e sem coleta.
## Progressão (G22, ligada em 06/12/2026 — G65): o XP aplica a tabela
## PROVISÓRIA PROGRESSION_XP_TABLE (níveis 2–10; acima disso não há
## progressão até a curva definitiva — O32/PD-40). Cada nível concede
## 1 ponto de habilidade e dispara o som de baú + pulso no indicador de
## nível (o HUD lê `level` diretamente — sem estado duplicado).
func add_xp(amount: float) -> void:
	xp_total += amount
	add_crunchies(amount * 2.0)
	_apply_level_ups()
	xp_gained.emit(amount)


## Nível derivado do XP acumulado pela tabela PROVISÓRIA (1 ponto/nível).
func _level_for_xp(xp: float) -> int:
	var level_derived := 1
	var remaining := xp
	for cost: Variant in CombatDefaults.PROGRESSION_XP_TABLE:
		var cost_f := float(cost)
		if remaining >= cost_f:
			remaining -= cost_f
			level_derived += 1
		else:
			break
	return level_derived


func _apply_level_ups() -> void:
	var target := _level_for_xp(xp_total)
	if target <= level:
		return
	var gained := target - level
	level = target
	skill_points += gained
	level_gained.emit(level, gained)
	_play_level_up_sfx()


func _play_level_up_sfx() -> void:
	if _level_up_stream == null:
		_level_up_stream = load(SFX_CHEST_OPEN)
	if _level_up_stream != null:
		_event_sfx.play(_level_up_stream)


## G23: Crunchies recebido = XP recebido × 2, creditado automaticamente.
func add_crunchies(amount: float) -> void:
	crunchies_total += amount
	crunchies_changed.emit(crunchies_total)


## Gasto de Crunchies (lojas futuras). Retorna false se o saldo for insuficiente.
func spend_crunchies(amount: float) -> bool:
	if crunchies_total < amount:
		return false
	crunchies_total -= amount
	crunchies_changed.emit(crunchies_total)
	return true


## FASE 3 3.2 (G18): usa a Pílula Curativa — 1 carga, cura ~40% da vida
## MÁXIMA, trava as ações pela duração do uso (vulnerável), animação
## procedural no visual.
func use_cure() -> void:
	if cure_charges <= 0 or sitting or state in [State.DEAD, State.ATTACKING,
			State.DODGING, State.STAGGERED]:
		return
	cure_charges -= 1
	health.heal(health.max_health * CombatDefaults.CURE_HEAL_FRACTION)
	cure_use_left = CombatDefaults.CURE_USE_DURATION
	cure_changed.emit(cure_charges)
	var tween := create_tween()
	tween.tween_property(visual, "rotation:x", 0.18,
			CombatDefaults.CURE_USE_DURATION * 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_property(visual, "rotation:x", 0.0,
			CombatDefaults.CURE_USE_DURATION * 0.6).set_trans(Tween.TRANS_SINE)
	combat_message.emit("Pílula Curativa usada (%d restantes)" % cure_charges)


## Restaura as cargas da cura (G25 — descanso).
func restore_cure_charges() -> void:
	cure_charges = CombatDefaults.CURE_CHARGES_MAX
	cure_changed.emit(cure_charges)


## FASE 3 3.4 (Q10): dispara a flecha — mira no alvo travado (auxílio) ou
## raio frontal; dano ~50% da espada, recarga de 5 s (PROVISÓRIO).
func _fire_bow() -> void:
	_bow_reload_left = CombatDefaults.BOW_RELOAD
	var target := _locked_target()
	var hit_point: Vector3
	var hit_target: Enemy3D = null
	if target is Enemy3D:
		hit_target = target
		hit_point = target.global_position + Vector3(0, 1.2, 0)
	else:
		var from := global_position + Vector3(0, 1.2, 0)
		var dir := -global_transform.basis.z
		var query := PhysicsRayQueryParameters3D.create(from, from + dir * 14.0)
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		hit_point = hit.get("position", from + dir * 14.0)
		if hit.has("collider") and hit["collider"] is Enemy3D:
			hit_target = hit["collider"]
	var tracer := MeshInstance3D.new()
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.015
	shaft.bottom_radius = 0.015
	shaft.height = 0.6
	tracer.mesh = shaft
	tracer.modulate = Color(0.8, 0.62, 0.3)
	get_tree().current_scene.add_child(tracer)
	var start := global_position + Vector3(0, 1.2, 0)
	tracer.look_at_from_position(start, hit_point, Vector3.UP)
	tracer.rotate_object_local(Vector3(1, 0, 0), 1.5707963)
	tracer.position = start.lerp(hit_point, 0.5)
	tracer.scale = Vector3(1, start.distance_to(hit_point), 1)
	var fade := tracer.create_tween()
	fade.tween_property(tracer, "modulate:a", 0.0, 0.25)
	fade.tween_callback(tracer.queue_free)
	if hit_target != null and is_instance_valid(hit_target):
		var bow_attack := _build_bow_attack()
		CombatResolver.apply_outcome(hit_target, self, bow_attack,
				CombatResolver.Outcome.HIT)
		combat_message.emit("Flecha acertou")


func _build_bow_attack() -> AttackData:
	var a := _build_basic_attack()
	a.attack_id = &"attack_bow"
	a.damage = CombatDefaults.ATTACK_DAMAGE * CombatDefaults.BOW_DAMAGE_RATIO
	a.posture_damage = (CombatDefaults.ATTACK_POSTURE_DAMAGE
			* CombatDefaults.BOW_POSTURE_RATIO)
	a.knockback_strength = 60.0
	return a


## FASE 3 3.4 (Q10): ataque carregado — 2x dano, 1.5x postura.
func _build_charged_attack() -> AttackData:
	var a := _build_basic_attack()
	a.attack_id = &"attack_charged"
	a.damage = CombatDefaults.ATTACK_DAMAGE * CombatDefaults.CHARGED_DAMAGE_MULT
	a.posture_damage = (CombatDefaults.ATTACK_POSTURE_DAMAGE
			* CombatDefaults.CHARGED_POSTURE_MULT)
	return a


## FASE 3 3.4 (Q10): executa o ataque carregado.
func _execute_charged_attack() -> void:
	if state not in ACTIONABLE_STATES:
		return
	_current_attack = _build_charged_attack()
	hitbox.attack = _current_attack
	_set_state(State.ATTACKING)
	combat_message.emit("Ataque carregado!")


## G23: na morte, perde exatamente 5% do Crunchies total carregado.
func _apply_crunchies_death_penalty() -> void:
	crunchies_total *= 1.0 - CombatDefaults.CRUNCHIES_LOSS_ON_DEATH
	crunchies_changed.emit(crunchies_total)


# --- Persistência (ponto único de serialização — L4/AK-031) ----------------

## Snapshot completo do estado do jogador para o save (AK-031).
func to_save_data() -> Dictionary:
	return {
		"pos": [global_position.x, global_position.y, global_position.z],
		"health": health.current_health,
		"max_health": health.max_health,
		"xp": xp_total,
		"crunchies": floorf(crunchies_total),  # v4: moeda em inteiros (fim da chave legada "kibble" — G38)
		"has_sword": has_sword,     # v3 (G36): posse da espada persistida
		"inventory": inventory.to_save_data(),
		# v5 (FASE 3 — 21/11/2026): cura/nível/pontos/último descanso.
		"cure_charges": cure_charges,
		"level": level,
		"skill_points": skill_points,
		"last_rest": [last_rest_position.x, last_rest_position.y,
				last_rest_position.z],
		"has_last_rest": has_last_rest,
	}


## Aplica os dados do save com validação na fronteira (AK-034) e por
## métodos que emitem sinais (AK-032) — a HUD reflete no mesmo quadro.
func load_save_data(data: Dictionary) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	var max_health := _finite_or(data.get("max_health"), CombatDefaults.PLAYER_MAX_HEALTH)
	max_health = clampf(max_health, 1.0, CombatDefaults.PLAYER_MAX_HEALTH_MAX)
	var current := _finite_or(data.get("health"), max_health)
	health.apply_state(clampf(current, 1.0, max_health), max_health)
	xp_total = maxf(_finite_or(data.get("xp"), 0.0), 0.0)
	crunchies_total = floorf(maxf(_finite_or(data.get("crunchies"), 0.0), 0.0))
	crunchies_changed.emit(crunchies_total)
	# v3 (G36): posse da espada persistida; saves antigos sem o campo
	# tinham a espada equipada (default true).
	has_sword = bool(data.get("has_sword", true))
	# v5 (FASE 3 — 21/11/2026): cura/nível/pontos/último descanso.
	cure_charges = clampi(int(data.get("cure_charges",
			CombatDefaults.CURE_CHARGES_MAX)), 0,
			CombatDefaults.CURE_CHARGES_MAX)
	level = maxi(int(data.get("level", 1)), 1)
	skill_points = maxi(int(data.get("skill_points", 0)), 0)
	# Saves gravados antes de a tabela de XP ser ligada (06/12/2026, G65):
	# promove o nível ao derivado do XP acumulado, concedendo os pontos devidos.
	var derived_level := _level_for_xp(xp_total)
	if derived_level > level:
		skill_points += derived_level - level
		level = derived_level
	var rest_v: Variant = data.get("last_rest", null)
	if typeof(rest_v) == TYPE_ARRAY and (rest_v as Array).size() >= 3 \
			and bool(data.get("has_last_rest", false)):
		last_rest_position = Vector3(
				_finite_or(rest_v[0], global_position.x),
				_finite_or(rest_v[1], global_position.y),
				_finite_or(rest_v[2], global_position.z))
		has_last_rest = true
	var inventory_data: Variant = data.get("inventory", {})
	if typeof(inventory_data) == TYPE_DICTIONARY:
		inventory.load_save_data(inventory_data)
	var pos: Variant = data.get("pos", null)
	if typeof(pos) == TYPE_ARRAY and (pos as Array).size() >= 3:
		global_position = Vector3(
			_finite_or(pos[0], global_position.x),
			maxf(_finite_or(pos[1], global_position.y), 0.4),
			_finite_or(pos[2], global_position.z))


## Valor não finito ou de tipo inesperado devolve o fallback (AK-034/137).
func _finite_or(value: Variant, fallback: float) -> float:
	if typeof(value) == TYPE_FLOAT and is_finite(value):
		return value
	if typeof(value) == TYPE_INT:
		return float(value)
	return fallback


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
			visual.deflect(true)
			var contact := _contact_point()
			CombatFx3D.burst(get_parent(), contact, Color(1.0, 0.85, 0.3), 12, 3.2)
			CombatFx3D.ring(get_parent(), contact, Color(1.0, 0.85, 0.3))
		CombatResolver.Outcome.PARRY:
			combat_message.emit("Parry!")
			sfx.play(&"parry")
			visual.deflect(false)
			CombatFx3D.burst(get_parent(), _contact_point(), Color(0.65, 0.8, 1.0), 7, 2.4)
		CombatResolver.Outcome.BLOCK:
			sfx.play(&"block")
			CombatFx3D.burst(get_parent(), _contact_point(), Color(0.8, 0.8, 0.85), 5, 1.8, 0.04)
		_:
			pass


## Ponto aproximado de contato (à frente da guarda de Neko).
func _contact_point() -> Vector3:
	return global_position + Vector3.UP * 1.0 + facing() * 0.55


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
