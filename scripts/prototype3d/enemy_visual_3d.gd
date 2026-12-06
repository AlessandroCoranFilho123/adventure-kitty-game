class_name EnemyVisual3D
extends Node3D

## Rig placeholder articulado do inimigo de teste (ART_BIBLE.md 6).
## Animação procedural: windup ergue a garra com pulso emissivo (telegraph
## reforçado), golpe em arco, flinch, cambalheota de postura quebrada e
## desmoronamento na morte. Substituído por esqueleto quando o pipeline 3D
## entrar (O26).

const BLEND_RATE: float = 12.0
const WALK_FREQ: float = 6.0
const WINDUP_ARM: float = -2.3
const SWING_ARM: float = 0.85
const BAR_MIN: float = 0.001

@onready var root: Node3D = $Root
@onready var torso: MeshInstance3D = $Root/Torso
@onready var head: Node3D = $Root/Head
@onready var arm_l: Node3D = $Root/ArmL
@onready var arm_r: Node3D = $Root/ArmR
@onready var claw_pivot: Node3D = $Root/ArmR/ClawPivot
@onready var claw: MeshInstance3D = $Root/ArmR/ClawPivot/Claw
@onready var leg_l: Node3D = $Root/LegL
@onready var leg_r: Node3D = $Root/LegR
@onready var lock_marker: Label3D = $Root/LockMarker

var _clock: float = 0.0
var _mat_body: StandardMaterial3D
var _base_color := Color(0.55, 0.2, 0.2)
var _flash_tween: Tween

## Entidade dona — referências para polling das barras de vida/postura.
var _entity: Node3D
var _health_bar: MeshInstance3D
var _posture_bar: MeshInstance3D


func _ready() -> void:
	_mat_body = StandardMaterial3D.new()
	_mat_body.albedo_color = _base_color
	torso.material_override = _mat_body
	for mesh in [$Root/Head/Skull, $Root/ArmL/Upper, $Root/ArmR/Upper,
			$Root/LegL/Shin, $Root/LegR/Shin]:
		(mesh as MeshInstance3D).material_override = _mat_body
	# Olhos emissivos sempre acesos (leitura do inimigo à distância).
	var eye_mat := StandardMaterial3D.new()
	eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye_mat.albedo_color = Color(1.0, 0.85, 0.3)
	for mesh in [$Root/Head/EyeL, $Root/Head/EyeR]:
		(mesh as MeshInstance3D).material_override = eye_mat
	# Garra com material próprio (o brilho do telegraph precisa dele).
	var claw_mat := StandardMaterial3D.new()
	claw_mat.albedo_color = Color(0.45, 0.2, 0.18)
	claw.material_override = claw_mat
	lock_marker.visible = false


func setup(entity: Node3D) -> void:
	_entity = entity
	_health_bar = entity.get_node("Bars/HealthBar")
	_posture_bar = entity.get_node("Bars/PostureBar")


func tick(delta: float, state: int, state_time: float) -> void:
	_clock += delta
	_update_bars()
	match state:
		Enemy3D.State.IDLE:
			_pose_idle()
		Enemy3D.State.CHASE:
			_pose_chase()
		Enemy3D.State.WINDUP:
			_pose_windup(state_time)
		Enemy3D.State.ATTACK:
			_pose_attack(state_time)
		Enemy3D.State.RECOVER:
			_pose_recover()
		Enemy3D.State.FLINCHED:
			_pose_flinch(state_time)
		Enemy3D.State.STAGGERED:
			_pose_stagger(state_time)
		Enemy3D.State.DEAD:
			_pose_dead(state_time)


## Flash de acerto (06/12/2026): branco puro por ~3 frames (0,05 s) e fade
## de volta à cor base — complementa o hit-stop de 0,12 s no Enemy3D.
func flash_white() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_mat_body.albedo_color = Color.WHITE
	_flash_tween = create_tween()
	_flash_tween.tween_interval(CombatDefaults.HIT_WHITE_FLASH_HOLD)
	_flash_tween.tween_property(_mat_body, "albedo_color", _base_color, 0.16)


func flash(color: Color) -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_mat_body.albedo_color = color
	_flash_tween = create_tween()
	_flash_tween.tween_property(_mat_body, "albedo_color", _base_color, 0.18)


func set_lock_marker(on: bool) -> void:
	lock_marker.visible = on


func set_dead() -> void:
	_base_color = Color(0.35, 0.35, 0.35)
	_mat_body.albedo_color = _base_color


# --- Poses ----------------------------------------------------------------

## AK-008: cabeça e pernas só são definidas em algumas poses — zerar antes
## das poses comuns evita "cabeça torta" e "pernas congeladas" persistentes
## após um flinch/stagger.
func _reset_limbs() -> void:
	head.rotation = Vector3.ZERO
	leg_l.rotation = Vector3.ZERO
	leg_r.rotation = Vector3.ZERO
	arm_l.rotation = Vector3.ZERO


func _pose_idle() -> void:
	_reset_limbs()
	root.rotation = Vector3(0.0, 0.0, 0.02 * sin(_clock * 1.8))
	root.position.y = 0.02 * sin(_clock * 2.0)
	arm_r.rotation = Vector3(0.15, 0.0, -0.14)
	arm_l.rotation = Vector3(0.15, 0.0, 0.14)
	claw_pivot.rotation = Vector3(0.2, 0.0, 0.0)
	_set_claw_glow(0.0)


func _pose_chase() -> void:
	var t := _clock * WALK_FREQ
	var swing := sin(t)
	root.rotation = Vector3(0.14, 0.0, 0.0)
	root.position.y = 0.05 * absf(cos(t))
	leg_l.rotation = Vector3(0.5 * swing, 0.0, 0.0)
	leg_r.rotation = Vector3(-0.5 * swing, 0.0, 0.0)
	arm_r.rotation = Vector3(-0.25 * swing, 0.0, -0.16)
	arm_l.rotation = Vector3(0.25 * swing, 0.0, 0.16)
	_set_claw_glow(0.0)


func _pose_windup(t: float) -> void:
	# Garra ergue acima da cabeça com pulso emissivo — telegraph reforçado.
	var k := clampf(t / CombatDefaults.ENEMY_WINDUP, 0.0, 1.0)
	arm_r.rotation = Vector3(lerpf(0.15, WINDUP_ARM, k), 0.0, -0.35)
	claw_pivot.rotation = Vector3(lerpf(0.2, -0.4, k), 0.0, 0.0)
	root.rotation = Vector3(lerpf(0.0, -0.18, k), 0.0, 0.0)
	arm_l.rotation = Vector3(-0.3 * k, 0.0, 0.4)
	leg_l.rotation = Vector3(-0.15, 0.0, 0.0)
	leg_r.rotation = Vector3(0.2, 0.0, 0.0)
	_set_claw_glow(k * (0.6 + 0.4 * sin(t * 25.0)))


func _pose_attack(t: float) -> void:
	# Golpe: arco descendente rápido durante a janela ativa.
	_reset_limbs()
	var k := clampf(t / CombatDefaults.ENEMY_ATTACK_ACTIVE, 0.0, 1.0)
	arm_r.rotation = Vector3(lerpf(WINDUP_ARM, SWING_ARM, k), 0.0, 0.1)
	claw_pivot.rotation = Vector3(lerpf(-0.4, 0.5, k), 0.0, 0.0)
	root.rotation = Vector3(lerpf(-0.18, 0.22, k), 0.0, 0.0)
	_set_claw_glow(1.0 - k)


func _pose_recover() -> void:
	# Recuperação punível: garra baixa, corpo exposto.
	_reset_limbs()
	arm_r.rotation = Vector3(0.55, 0.0, 0.1)
	claw_pivot.rotation = Vector3(0.6, 0.0, 0.0)
	root.rotation = Vector3(0.24, 0.0, 0.0)
	_set_claw_glow(0.0)


func _pose_flinch(t: float) -> void:
	var k := clampf(t / CombatDefaults.ENEMY_FLINCH_DURATION, 0.0, 1.0)
	root.rotation = Vector3(lerpf(-0.4, 0.0, k), 0.0, 0.0)
	head.rotation = Vector3(lerpf(-0.5, 0.0, k), 0.0, 0.0)
	arm_r.rotation = Vector3(-0.4, 0.0, -0.4)
	_set_claw_glow(0.0)


func _pose_stagger(t: float) -> void:
	# Postura quebrada: cambalheota ampla e vulnerável.
	root.rotation = Vector3(-0.16, 0.0, 0.34 * sin(t * 9.0))
	root.position.y = -0.08
	head.rotation = Vector3(0.35, 0.3 * sin(t * 7.0), 0.0)
	arm_r.rotation = Vector3(0.5, 0.0, -0.8)
	arm_l.rotation = Vector3(0.5, 0.0, 0.8)
	leg_l.rotation = Vector3(0.2, 0.0, 0.0)
	leg_r.rotation = Vector3(-0.2, 0.0, 0.0)
	_set_claw_glow(0.0)


func _pose_dead(t: float) -> void:
	var k := clampf(t / 0.5, 0.0, 1.0)
	root.rotation.x = lerpf(0.0, -1.45, sqrt(k))
	root.position.y = lerpf(-0.08, -0.12, k)
	_set_claw_glow(0.0)


# --- Utilitários ----------------------------------------------------------

func _set_claw_glow(strength: float) -> void:
	var mat := claw.material_override as StandardMaterial3D
	if mat == null:
		return
	mat.emission_enabled = strength > 0.01
	mat.emission = Color(1.0, 0.35, 0.2)
	mat.emission_energy_multiplier = strength * 2.2


func _update_bars() -> void:
	# Polling direto dos componentes — barras sempre coerentes com o estado.
	if _entity == null or _health_bar == null:
		return
	var health: HealthComponent = _entity.get("health")
	var posture: PostureComponent = _entity.get("posture")
	if health == null or posture == null:
		return
	if _entity.get("state") == Enemy3D.State.DEAD:
		_health_bar.scale.x = BAR_MIN
		_posture_bar.scale.x = BAR_MIN
		return
	var health_ratio: float = health.current_health / maxf(health.max_health, 0.001)
	var posture_ratio: float = posture.current_posture / maxf(posture.max_posture, 0.001)
	_health_bar.scale.x = maxf(health_ratio, BAR_MIN)
	_posture_bar.scale.x = maxf(posture_ratio, BAR_MIN)
