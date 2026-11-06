class_name CombatFx3D
extends RefCounted

## Efeitos one-shot do protótipo 3D (ADR-008 — placeholders legíveis):
## bursts de faísca (parry/bloqueio/impacto) e anel de choque do parry
## perfeito. Nós efêmeros criados em código, animados por tween e liberados.

const LIFETIME: float = 0.3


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
