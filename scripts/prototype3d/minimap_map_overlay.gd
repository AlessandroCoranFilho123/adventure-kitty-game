class_name MinimapMapOverlay
extends Control

## Vista 2D de topo sobre o pergaminho do minimapa (G36 — criador,
## 16/11/2026): desbloqueada pela primeira interação com o banco de
## descanso. Ponto LARANJA = Neko; pontos fixos = marcos do mundo
## (casa de Sabu, baú da espada, banco). O pergaminho (ui_map_locked)
## permanece como base — o conteúdo descoberto completo segue G28.

const WORLD_HALF_EXTENT: float = 110.0
## Marcos: [posição mundo, cor]
const LANDMARKS: Array = [
	[Vector2(0.0, 30.0), Color(0.95, 0.88, 0.6)],   # casa de Sabu
	[Vector2(55.0, -35.0), Color(0.85, 0.65, 0.2)], # baú da espada
	[Vector2(57.0, -33.0), Color(0.55, 0.4, 0.25)], # banco de descanso
]
const NEKO_COLOR := Color(1.0, 0.45, 0.1)

var tracked_player: Player3D


func _process(_delta: float) -> void:
	visible = true  # overlay só entra na árvore quando desbloqueado
	queue_redraw()


func _map_point(world_pos: Vector3) -> Vector2:
	var map_size := size
	return Vector2(
		(world_pos.x + WORLD_HALF_EXTENT) / (WORLD_HALF_EXTENT * 2.0) * map_size.x,
		(world_pos.z + WORLD_HALF_EXTENT) / (WORLD_HALF_EXTENT * 2.0) * map_size.y)


func _draw() -> void:
	for landmark: Array in LANDMARKS:
		draw_circle(_map_point(Vector3(landmark[0].x, 0.0, landmark[0].y)), 3.0, landmark[1])
	if tracked_player != null and is_instance_valid(tracked_player):
		draw_circle(_map_point(tracked_player.global_position), 5.0, NEKO_COLOR)
		draw_circle(_map_point(tracked_player.global_position), 2.0, Color(1, 1, 1))
