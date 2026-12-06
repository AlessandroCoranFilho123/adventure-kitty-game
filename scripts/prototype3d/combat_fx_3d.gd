class_name CombatFx3D
extends RefCounted

## Efeitos one-shot do protótipo 3D (ADR-008 — placeholders legíveis):
## bursts de faísca (parry/bloqueio/impacto), anel de choque do parry
## perfeito, LINHAS DE VELOCIDADE radiais (acerto/morte — spec do criador,
## 06/12/2026) e FUMAÇA de spawn (06/12/2026). Nós efêmeros criados em
## código, animados por tween e liberados.

const LIFETIME: float = 0.3
## Linhas de velocidade radiais (06/12/2026): 6 no acerto, 18 na morte,
## 0,25 s de vida.
const SPEED_LINES_HIT: int = 6
const SPEED_LINES_DEATH: int = 18
const SPEED_LINES_LIFETIME: float = 0.25
const SPEED_LINES_INNER_RADIUS: float = 0.32
const SPEED_LINES_OUTER_RADIUS: float = 0.85
## Fumaça de spawn (06/12/2026): nuvem-núcleo (~0,6 u ≈ 60 px) e 8 puffs
## arremessados a ~0,78 u (≈ 78 px), fade em 0,45 s.
const SMOKE_CORE_RADIUS: float = 0.6
const SMOKE_BURST_RADIUS: float = 0.78
const SMOKE_PUFFS: int = 8
const SMOKE_LIFETIME: float = 0.45
const SOFT_CIRCLE_SIZE: int = 64

static var _soft_circle: ImageTexture
static var _rng := RandomNumberGenerator.new()


## Burst de partículas esféricas emissivas irradiando de `pos`.
static func burst(parent: Node, pos: Vector3, color: Color, count: int = 8,
		speed: float = 2.6, size: float = 0.05) -> void:
	for i in count:
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = size
		sphere.height = size * 2.0
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = color
		mesh.mesh = sphere
		mesh.material_override = mat
		parent.add_child(mesh)
		mesh.global_position = pos
		var dir := Vector3(randf_range(-1.0, 1.0), randf_range(0.1, 1.0),
				randf_range(-1.0, 1.0)).normalized()
		var tween := mesh.create_tween()
		tween.set_parallel(true)
		tween.tween_property(mesh, "global_position", pos + dir * speed, LIFETIME) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(mat, "albedo_color:a", 0.0, LIFETIME)
		tween.chain().tween_callback(mesh.queue_free)


## Anel de choque horizontal que expande e some (parry perfeito).
static func ring(parent: Node, pos: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.3
	torus.outer_radius = 0.36
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mesh.mesh = torus
	mesh.material_override = mat
	parent.add_child(mesh)
	mesh.global_position = pos
	mesh.scale = Vector3(0.3, 0.25, 0.3)
	var tween := mesh.create_tween()
	tween.set_parallel(true)
	tween.tween_property(mesh, "scale", Vector3(1.8, 0.4, 1.8), 0.32) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.32)
	tween.chain().tween_callback(mesh.queue_free)


## Linhas de velocidade radiais (06/12/2026): `count` traços finos e
## alongados irradiando do ponto de impacto no plano da câmera, expandindo
## e desvanecendo em `lifetime` segundos. Usado no acerto (6) e na morte
## (18) de inimigos.
static func speed_lines(parent: Node, pos: Vector3, color: Color, count: int,
		lifetime: float = SPEED_LINES_LIFETIME) -> void:
	var root := Node3D.new()
	root.name = "SpeedLines"
	parent.add_child(root)
	root.global_position = pos
	_face_camera(root, parent, pos)
	var tween := root.create_tween().set_parallel(true)
	for i in count:
		var angle := TAU * float(i) / float(count) + _rng.randf_range(-0.22, 0.22)
		var dir := Vector2(cos(angle), sin(angle))
		var line_length := _rng.randf_range(0.42, 0.66)
		var line := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(line_length, 0.055)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(color.r, color.g, color.b, 1.0)
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		line.mesh = quad
		line.material_override = mat
		line.rotation = Vector3(0.0, 0.0, angle)
		var start := dir * SPEED_LINES_INNER_RADIUS
		var end := dir * (SPEED_LINES_OUTER_RADIUS + _rng.randf_range(0.0, 0.15))
		line.position = Vector3(start.x, start.y, 0.0)
		root.add_child(line)
		tween.tween_property(line, "position",
				Vector3(end.x, end.y, 0.0), lifetime
				).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(mat, "albedo_color:a", 0.0, lifetime) \
				.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_callback(root.queue_free)


## Fumaça de spawn de inimigo (06/12/2026): nuvem-núcleo central + 8 puffs
## arremessados para fora, desvanecendo em ~0,45 s.
static func smoke_burst(parent: Node, pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "SmokeBurst"
	parent.add_child(root)
	root.global_position = pos + Vector3(0.0, 0.45, 0.0)
	var tex := _get_soft_circle()
	var tween := root.create_tween().set_parallel(true)
	# Núcleo da nuvem (~0,6 u ≈ 60 px).
	_add_puff(root, tween, tex, Vector3.ZERO, Vector3(0.0, 0.25, 0.0),
			SMOKE_CORE_RADIUS * 2.0, SMOKE_CORE_RADIUS * 3.1, 0.9, SMOKE_LIFETIME)
	# 8 puffs radiais (viés horizontal).
	for i in SMOKE_PUFFS:
		var angle := TAU * float(i) / float(SMOKE_PUFFS) + _rng.randf_range(-0.3, 0.3)
		var dir := Vector3(cos(angle), _rng.randf_range(-0.05, 0.35), sin(angle)).normalized()
		var offset := dir * SMOKE_BURST_RADIUS
		_add_puff(root, tween, tex, Vector3.ZERO, offset,
				0.42, _rng.randf_range(0.55, 0.72), 0.75, SMOKE_LIFETIME)
	tween.chain().tween_callback(root.queue_free)


static func _add_puff(root: Node3D, tween: Tween, tex: Texture2D,
		from_pos: Vector3, to_pos: Vector3, size_from: float, size_to: float,
		alpha: float, duration: float) -> void:
	var puff := Sprite3D.new()
	puff.texture = tex
	puff.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	puff.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	puff.modulate = Color(0.62, 0.60, 0.57, 0.0)
	puff.pixel_size = size_from / float(SOFT_CIRCLE_SIZE)
	puff.position = from_pos
	root.add_child(puff)
	tween.tween_property(puff, "position", to_pos, duration) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(puff, "pixel_size", size_to / float(SOFT_CIRCLE_SIZE),
			duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(puff, "modulate:a", alpha, duration * 0.25)
	tween.tween_property(puff, "modulate:a", 0.0, duration * 0.75) \
			.set_delay(duration * 0.25)


## Orienta `root` com o +Z voltado à câmera ativa (quads ficam de frente).
static func _face_camera(root: Node3D, context: Node, pos: Vector3) -> void:
	var camera: Camera3D = null
	if context != null and context.is_inside_tree():
		camera = context.get_viewport().get_camera_3d()
	if camera == null:
		return
	var z_axis := (camera.global_position - pos)
	if z_axis.length_squared() < 0.0001:
		return
	z_axis = z_axis.normalized()
	var x_axis := Vector3.UP.cross(z_axis)
	if x_axis.length_squared() < 0.0001:
		x_axis = Vector3.RIGHT
	x_axis = x_axis.normalized()
	var y_axis := z_axis.cross(x_axis).normalized()
	root.basis = Basis(x_axis, y_axis, z_axis)


## Textura radial suave (disco branco com bordas esmaecidas) para a fumaça.
static func _get_soft_circle() -> ImageTexture:
	if _soft_circle != null:
		return _soft_circle
	var img := Image.create(SOFT_CIRCLE_SIZE, SOFT_CIRCLE_SIZE, false,
			Image.FORMAT_RGBA8)
	var center := Vector2((SOFT_CIRCLE_SIZE - 1) / 2.0, (SOFT_CIRCLE_SIZE - 1) / 2.0)
	var max_dist := SOFT_CIRCLE_SIZE / 2.0
	for y in SOFT_CIRCLE_SIZE:
		for x in SOFT_CIRCLE_SIZE:
			var d := Vector2(x, y).distance_to(center) / max_dist
			# Núcleo denso + queda suave (smoothstep) nas bordas.
			var a := 1.0 - _smoothstep(0.55, 1.0, d)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_soft_circle = ImageTexture.create_from_image(img)
	return _soft_circle


static func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t := clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
