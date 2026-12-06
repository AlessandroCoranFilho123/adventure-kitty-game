class_name PlayerVisual3D
extends Node3D

## Rig placeholder articulado de Neko com animação 100% procedural
## (ART_BIBLE.md 6 — placeholders legíveis; substituído por Skeleton3D +
## AnimationPlayer quando o pipeline de modelos 3D entrar, O26).
## A lógica de combate permanece no Player3D: este script apenas APRESENTA
## o estado — nunca o contradiz (PROJECT_RULES.md 6).
##
## Poses: guarda alta de parry, guarda de bloqueio com agachamento, golpe
## em três fases (antecipação → corte com rastro → follow-through), reação
## de deflexão (flick da lâmina), rolamento da esquiva, cambalheota de
## postura quebrada e queda de morte. Ciclos: idle (respiração + cauda),
## corrida (pernas/braços/bob).

const BLEND_RATE: float = 14.0
const BLEND_FAST: float = 26.0
const WALK_FREQ: float = 8.5
const ARM_SWING_WALK: float = 0.3
const LEG_SWING: float = 0.55
const BOB_RUN: float = 0.05
const SWING_START: float = -2.5   # antecipação: lâmina acima da cabeça
const SWING_END: float = 0.95     # follow-through do corte
const DEFLECT_TIME: float = 0.26
## Flash de dano (06/12/2026): vermelho a ~90%, flicker e fade em 0,3 s.
const HIT_FLASH_SECONDS: float = 0.3
const HIT_FLASH_RED := Color(0.9, 0.06, 0.06)
const BASE_ACCENT := Color(0.93, 0.9, 0.84)

@onready var root: Node3D = $Root
@onready var torso: MeshInstance3D = $Root/Torso
@onready var head: Node3D = $Root/Head
@onready var tail_a: Node3D = $Root/TailA
@onready var tail_b: Node3D = $Root/TailA/TailB
@onready var arm_l: Node3D = $Root/ArmL
@onready var arm_r: Node3D = $Root/ArmR
@onready var weapon_pivot: Node3D = $Root/ArmR/WeaponPivot
@onready var swoosh: MeshInstance3D = $Root/ArmR/WeaponPivot/Swoosh
@onready var leg_l: Node3D = $Root/LegL
@onready var leg_r: Node3D = $Root/LegR

var _clock: float = 0.0
var _deflect_left: float = 0.0
var _deflect_perfect: bool = false
var _mat_body: StandardMaterial3D
var _mat_accent: StandardMaterial3D
var _base_orange := Color(0.85, 0.52, 0.16)
var _flash_tween: Tween


func _ready() -> void:
	_mat_body = StandardMaterial3D.new()
	_mat_body.albedo_color = _base_orange
	torso.material_override = _mat_body
	_mat_accent = StandardMaterial3D.new()
	_mat_accent.albedo_color = BASE_ACCENT
	for mesh in [$Root/Head/Snout, $Root/TailA/TailB/Tip]:
		(mesh as MeshInstance3D).material_override = _mat_accent
	# Pinta as demais partes com tons coerentes (placeholder paleta fixa).
	for mesh in [$Root/Head/Skull, $Root/Head/EarL, $Root/Head/EarR,
			$Root/TailA/Seg1, $Root/TailA/TailB/Seg2,
			$Root/ArmL/Upper, $Root/ArmR/Upper,
			$Root/LegL/Shin, $Root/LegR/Shin]:
		(mesh as MeshInstance3D).material_override = _mat_body
	# Olhos e espada com materiais próprios.
	var eye_mat := StandardMaterial3D.new()
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.albedo_color = Color(0.12, 0.1, 0.12)
	for mesh in [$Root/Head/EyeL, $Root/Head/EyeR]:
		(mesh as MeshInstance3D).material_override = eye_mat
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.76, 0.79, 0.84)
	steel.metallic = 0.6
	steel.roughness = 0.35
	($Root/ArmR/WeaponPivot/SwordBlade as MeshInstance3D).material_override = steel
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.8, 0.64, 0.24)
	($Root/ArmR/WeaponPivot/SwordGuard as MeshInstance3D).material_override = gold
	var grip := StandardMaterial3D.new()
	grip.albedo_color = Color(0.28, 0.22, 0.18)
	($Root/ArmR/WeaponPivot/SwordGrip as MeshInstance3D).material_override = grip
	var swoosh_mat := StandardMaterial3D.new()
	swoosh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	swoosh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	swoosh_mat.albedo_color = Color(1.0, 0.97, 0.85, 0.0)
	swoosh.material_override = swoosh_mat
	swoosh.visible = false


## Chamado pelo Player3D todo frame físico.
func tick(delta: float, state: int, state_time: float, moving: bool, look_point: Vector3) -> void:
	_clock += delta
	_deflect_left = maxf(_deflect_left - delta, 0.0)
	_reset_targets()
	match state:
		Player3D.State.IDLE:
			_pose_idle(moving)
		Player3D.State.MOVING:
			_pose_run()
		Player3D.State.ATTACKING:
			_pose_attack(state_time)
		Player3D.State.PARRY_WINDOW:
			_pose_guard_parry()
		Player3D.State.BLOCKING:
			_pose_block()
		Player3D.State.DODGING:
			_pose_dodge(state_time)
		Player3D.State.HIT:
			_pose_hit()
		Player3D.State.STAGGERED:
			_pose_stagger(state_time)
		Player3D.State.DEAD:
			_pose_dead(state_time)
	_apply_deflect(delta)
	_track_head(look_point, delta)
	_blend_all(delta)


## Reação de deflexão: flick rápido da lâmina (parry/perfeito).
func deflect(perfect: bool) -> void:
	_deflect_left = DEFLECT_TIME
	_deflect_perfect = perfect


## Recebimento de dano (06/12/2026): o corpo inteiro preenche de vermelho
## (~90%), com flicker, esmaecendo até a cor base em 0,3 s.
func flash_hit() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_method(_apply_hit_flash, 0.0, 1.0, HIT_FLASH_SECONDS)
	_flash_tween.tween_callback(_reset_hit_flash)


func _apply_hit_flash(t: float) -> void:
	var fade := 1.0 - t
	var flicker := 0.85 + 0.15 * sin(t * TAU * 3.0)
	var k := clampf(fade * flicker, 0.0, 1.0)
	_mat_body.albedo_color = _base_orange.lerp(HIT_FLASH_RED, k)
	_mat_accent.albedo_color = BASE_ACCENT.lerp(HIT_FLASH_RED, k)


func _reset_hit_flash() -> void:
	_mat_body.albedo_color = _base_orange
	_mat_accent.albedo_color = BASE_ACCENT


func set_dead() -> void:
	_base_orange = Color(0.42, 0.4, 0.38)
	_mat_body.albedo_color = _base_orange


func reset() -> void:
	_base_orange = Color(0.85, 0.52, 0.16)
	_mat_body.albedo_color = _base_orange
	root.rotation = Vector3.ZERO
	root.position = Vector3.ZERO


# --- Poses ----------------------------------------------------------------

func _pose_idle(moving: bool) -> void:
	if moving:
		_pose_run()
		return
	root.position.y = 0.02 * sin(_clock * 2.2)
	root.rotation = Vector3(0.0, 0.0, 0.0)
	arm_r.rotation = Vector3(0.12, 0.0, -0.1)
	arm_l.rotation = Vector3(0.12, 0.0, 0.1)
	weapon_pivot.rotation = Vector3(0.2, 0.0, 0.0)
	tail_a.rotation = Vector3(0.25, 0.35 * sin(_clock * 1.6), 0.0)
	tail_b.rotation = Vector3(0.1, 0.3 * sin(_clock * 1.6 + 0.8), 0.0)


func _pose_run() -> void:
	var t := _clock * WALK_FREQ
	var swing := sin(t)
	root.position.y = BOB_RUN * absf(cos(t))
	root.rotation = Vector3(0.12, 0.0, 0.0)
	leg_l.rotation = Vector3(LEG_SWING * swing, 0.0, 0.0)
	leg_r.rotation = Vector3(-LEG_SWING * swing, 0.0, 0.0)
	arm_r.rotation = Vector3(-0.18 * swing, 0.0, -0.12)
	arm_l.rotation = Vector3(ARM_SWING_WALK * swing, 0.0, 0.14)
	tail_a.rotation = Vector3(0.4, 0.25 * sin(t * 0.5), 0.0)


func _pose_attack(t: float) -> void:
	var startup := CombatDefaults.ATTACK_STARTUP
	var active_end := startup + CombatDefaults.ATTACK_ACTIVE
	if t < startup:
		# Antecipação: lâmina ergue atrás da cabeça, tronco torce.
		var k := t / maxf(startup, 0.001)
		arm_r.rotation = Vector3(lerpf(0.0, -1.7, k), 0.0, lerpf(-0.1, -0.5, k))
		weapon_pivot.rotation = Vector3(lerpf(0.2, SWING_START, k), 0.0, 0.0)
		root.rotation = Vector3(0.0, lerpf(0.0, 0.55, k), 0.0)
		root.position.y = 0.03 * k
		swoosh.visible = false
	elif t < active_end:
		# Corte: varredura rápida diagonal com rastro.
		var k := (t - startup) / CombatDefaults.ATTACK_ACTIVE
		arm_r.rotation = Vector3(lerpf(-1.7, 0.75, k), 0.0, lerpf(-0.5, 0.3, k))
		weapon_pivot.rotation = Vector3(lerpf(SWING_START, SWING_END, k), 0.0, lerpf(0.0, -0.55, k))
		root.rotation = Vector3(0.1, lerpf(0.55, -0.4, k), 0.0)
		swoosh.visible = true
		_swoosh_drive(k)
	else:
		swoosh.visible = false
		# Follow-through: retorno suave à guarda neutra.
		var k := clampf((t - active_end) / CombatDefaults.ATTACK_RECOVERY, 0.0, 1.0)
		arm_r.rotation = Vector3(lerpf(0.75, 0.12, k), 0.0, lerpf(0.3, -0.1, k))
		weapon_pivot.rotation = Vector3(lerpf(SWING_END, 0.2, k), 0.0, lerpf(-0.55, 0.0, k))
		root.rotation = Vector3(0.0, lerpf(-0.4, 0.0, k), 0.0)
	# Perna de apoio firma durante o golpe.
	leg_l.rotation = Vector3(-0.18, 0.0, 0.0)
	leg_r.rotation = Vector3(0.22, 0.0, 0.0)


func _pose_guard_parry() -> void:
	# Guarda ALTA: lâmina pronta para deflect — postura da janela de parry.
	root.rotation = Vector3(0.1, 0.15, 0.0)
	root.position.y = -0.03
	arm_r.rotation = Vector3(-1.15, 0.0, -0.4)
	weapon_pivot.rotation = Vector3(-0.55, 0.0, -0.25)
	arm_l.rotation = Vector3(-0.5, 0.0, 0.55)
	leg_l.rotation = Vector3(-0.2, 0.0, 0.0)
	leg_r.rotation = Vector3(0.3, 0.0, 0.0)
	tail_a.rotation = Vector3(0.5, 0.0, 0.0)


func _pose_block() -> void:
	# Guarda firme: lâmina à frente do corpo, agachado.
	root.rotation = Vector3(0.14, -0.2, 0.0)
	root.position.y = -0.1
	arm_r.rotation = Vector3(-0.75, 0.45, 0.15)
	weapon_pivot.rotation = Vector3(0.35, -0.55, 0.75)
	arm_l.rotation = Vector3(-0.35, 0.0, 0.5)
	leg_l.rotation = Vector3(-0.4, 0.0, 0.0)
	leg_r.rotation = Vector3(0.42, 0.0, 0.0)
	tail_a.rotation = Vector3(0.55, 0.0, 0.0)


func _pose_dodge(t: float) -> void:
	# Dash = sprint pra frente (spec do criador): inclinação acentuada,
	# passada rápida com braços bombeando — substitui o rolamento que
	# parecia queda.
	var swing := sin(_clock * WALK_FREQ * 2.6)
	root.position.y = -0.06
	root.rotation = Vector3(-0.34, 0.0, 0.0)
	leg_l.rotation = Vector3(LEG_SWING * 1.35 * swing, 0.0, 0.0)
	leg_r.rotation = Vector3(-LEG_SWING * 1.35 * swing, 0.0, 0.0)
	arm_r.rotation = Vector3(-0.85 * swing, 0.0, -0.28)
	arm_l.rotation = Vector3(0.85 * swing, 0.0, 0.28)
	tail_a.rotation = Vector3(0.55, 0.0, 0.0)
	tail_b.rotation = Vector3(0.3, 0.0, 0.0)
	weapon_pivot.rotation = Vector3(0.5, 0.0, 0.0)


func _pose_hit() -> void:
	root.rotation = Vector3(-0.32, 0.0, 0.05)
	root.position.y = 0.0
	arm_r.rotation = Vector3(-0.7, 0.0, -0.5)
	arm_l.rotation = Vector3(-0.7, 0.0, 0.5)
	head.rotation = Vector3(-0.35, 0.0, 0.0)


func _pose_stagger(t: float) -> void:
	# Postura quebrada: cambalheota vulnerável.
	root.rotation = Vector3(-0.12, 0.0, 0.28 * sin(t * 11.0))
	root.position.y = -0.06
	head.rotation = Vector3(0.3, 0.25 * sin(t * 9.0), 0.2 * sin(t * 11.0 + 1.0))
	arm_r.rotation = Vector3(0.4, 0.0, -0.7)
	arm_l.rotation = Vector3(0.4, 0.0, 0.7)
	leg_l.rotation = Vector3(0.15, 0.0, 0.0)
	leg_r.rotation = Vector3(-0.15, 0.0, 0.0)


func _pose_dead(t: float) -> void:
	# Queda de frente com pivot nos pés.
	var k := clampf(t / 0.45, 0.0, 1.0)
	root.rotation.x = lerpf(0.0, -1.52, sqrt(k))
	root.position.y = lerpf(0.0, -0.08, k)
	arm_r.rotation = Vector3(-0.4, 0.0, -0.3)
	arm_l.rotation = Vector3(-0.4, 0.0, 0.3)


func _reset_targets() -> void:
	head.rotation = head.rotation.lerp(Vector3.ZERO, 0.2)


# --- Camadas procedurais ---------------------------------------------------

func _apply_deflect(delta: float) -> void:
	# Flick da lâmina sobreposto à pose atual (reação de parry).
	if _deflect_left <= 0.0:
		return
	var k := 1.0 - _deflect_left / DEFLECT_TIME
	var flick := sin(k * PI)
	var magnitude := 0.95 if _deflect_perfect else 0.6
	weapon_pivot.rotation.z += magnitude * flick
	arm_r.rotation.x -= 0.45 * flick


func _track_head(look_point: Vector3, delta: float) -> void:
	# Cabeça acompanha o alvo travado (charme + leitura de lock-on).
	if look_point == Vector3.ZERO:
		head.rotation.y = lerpf(head.rotation.y, 0.0, 1.0 - exp(-8.0 * delta))
		return
	var local := head.global_transform.affine_inverse() * look_point
	var yaw := clampf(atan2(-local.x, -local.z), -1.1, 1.1)
	head.rotation.y = lerpf(head.rotation.y, yaw, 1.0 - exp(-10.0 * delta))


func _swoosh_drive(k: float) -> void:
	# Rastro do corte: aparece, estica na direção do golpe e some.
	var mat := swoosh.material_override as StandardMaterial3D
	mat.albedo_color.a = 0.6 * (1.0 - k * 0.7)
	swoosh.scale = Vector3(1.0, 1.0, lerpf(0.5, 1.5, k))


func _blend_all(delta: float) -> void:
	# Estabiliza juntas não dirigidas diretamente (ataque/esquiva setam direto).
	var rate := 1.0 - exp(-BLEND_RATE * delta)
	for joint: Node3D in [tail_b]:
		joint.rotation = joint.rotation.lerp(Vector3(0.1, 0.2 * sin(_clock * 1.6), 0.0), rate)


## Pose sentada (G36 — banco de descanso): abaixa o corpo levemente sobre o
## assento; reversível ao levantar.
func set_seated(value: bool) -> void:
	var tween := create_tween()
	tween.tween_property(root, "position:y", -0.3 if value else 0.0, 0.25) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
