class_name CameraRig3D
extends Node3D

## Câmera third-person do protótipo 3D (ADR-012). Pivote segue Neko com
## suavização; SpringArm3D resolve colisão com geometria (capacidade nativa
## da Godot); controle livre por mouse e enquadramento automático de lock-on.
## Inspirado no enquadramento de combate de Sekiro, com identidade própria.

@onready var spring: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

## Referência atribuída pelo Player3D após criar o LockOnComponent.
var lock_on: LockOnComponent

var _pitch: float = -0.3


func _ready() -> void:
	var player := get_parent() as Node3D
	if player != null:
		global_position = player.global_position + Vector3(0.0, CombatDefaults.CAMERA_PIVOT_HEIGHT, 0.0)
		# A câmera nunca colide com o próprio Neko (evita render dentro do corpo).
		spring.add_excluded_object(player.get_rid())
	spring.rotation.x = _pitch


## Sessões com janela (Movie Maker, captura inicial do SO) podem entregar
## um delta gigante de mouse — ignorar para não girar/enquadrar errado.
const MAX_TRUSTED_DELTA: float = 500.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if lock_on != null and lock_on.has_target():
			return # Enquadrado no alvo: mouse não orbita (ajuste fino futuro).
		var motion := event as InputEventMouseMotion
		if motion.relative.length() > MAX_TRUSTED_DELTA:
			return
		var invert := -1.0 if GameSettings.get_invert_y() else 1.0
		rotation.y -= motion.relative.x * CombatDefaults.CAMERA_SENSITIVITY * GameSettings.get_sensitivity()
		_pitch = clampf(
			_pitch - motion.relative.y * CombatDefaults.CAMERA_SENSITIVITY * GameSettings.get_sensitivity() * invert,
			CombatDefaults.CAMERA_PITCH_MIN, CombatDefaults.CAMERA_PITCH_MAX)
		spring.rotation.x = _pitch


func _physics_process(delta: float) -> void:
	var player := get_parent() as Node3D
	if player == null:
		return
	var desired := player.global_position + Vector3(0.0, CombatDefaults.CAMERA_PIVOT_HEIGHT, 0.0)
	var weight := 1.0 - exp(-CombatDefaults.CAMERA_FOLLOW_SPEED * delta)
	global_position = global_position.lerp(desired, weight)

	_apply_right_stick(delta)

	if lock_on != null and lock_on.has_target():
		_frame_target(player, delta)


## D6/AK-022: analógico direito gira a câmera (eixos 2/3), com zona morta
## e velocidade provisórias (CombatDefaults). Sob lock-on o enquadramento
## automático prevalece, como com o mouse.
func _apply_right_stick(delta: float) -> void:
	if lock_on != null and lock_on.has_target():
		return
	var x := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var y := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var deadzone := CombatDefaults.GAMEPAD_STICK_DEADZONE
	if absf(x) <= deadzone and absf(y) <= deadzone:
		return
	var speed := CombatDefaults.GAMEPAD_CAMERA_SPEED
	var invert := -1.0 if GameSettings.get_invert_y() else 1.0
	rotation.y -= _stick_response(x, deadzone) * speed * delta
	_pitch = clampf(
		_pitch - _stick_response(y, deadzone) * speed * delta * invert,
		CombatDefaults.CAMERA_PITCH_MIN, CombatDefaults.CAMERA_PITCH_MAX)
	spring.rotation.x = _pitch


## Reescala o eixo para 0–1 após a zona morta (resposta linear).
func _stick_response(value: float, deadzone: float) -> float:
	var magnitude := absf(value)
	if magnitude <= deadzone:
		return 0.0
	return signf(value) * minf((magnitude - deadzone) / (1.0 - deadzone), 1.0)


## Direção de visão plana da câmera (yaw apenas) — base do movimento
## relativo à câmera.
func get_flat_forward() -> Vector3:
	var forward := -global_transform.basis.z
	forward.y = 0.0
	return forward.normalized()


func get_flat_right() -> Vector3:
	var right := global_transform.basis.x
	right.y = 0.0
	return right.normalized()


func _frame_target(player: Node3D, delta: float) -> void:
	var target := lock_on.target
	if target == null:
		return
	var to_target := target.global_position - player.global_position
	to_target.y = 0.0
	if to_target.length_squared() < 0.0001:
		return
	var desired_yaw := atan2(-to_target.x, -to_target.z)
	var weight := 1.0 - exp(-CombatDefaults.CAMERA_LOCKON_LERP * delta)
	rotation.y = lerp_angle(rotation.y, desired_yaw, weight)
	# Câmera elevada olhando levemente para baixo: alvo e player legíveis.
	_pitch = lerpf(_pitch, -0.25, weight)
	spring.rotation.x = _pitch
