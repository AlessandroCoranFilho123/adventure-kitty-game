class_name Hitbox
extends Area2D

## Área de ataque reutilizável. O dono controla via begin_attack()/end_attack()
## e orienta o nó (posição/rotação) conforme a direção do ataque.
## Detecta hurtboxes (Area2D) cujo pai implementa receive_hit(attack, hitbox).
## Cada ativação atinge cada alvo uma única vez (ENEMIES.md seção 4).

signal hit_landed(target: Node, attack: AttackData)

@export var attack: AttackData

var _active: bool = false
var _already_hit: Array[Node] = []


func _ready() -> void:
	monitoring = false


func begin_attack() -> void:
	_already_hit.clear()
	_active = true
	monitoring = true


func end_attack() -> void:
	_active = false
	monitoring = false


func is_active() -> bool:
	return _active


func _physics_process(_delta: float) -> void:
	if not _active:
		return
	for area in get_overlapping_areas():
		_try_hit(area)


func _try_hit(area: Area2D) -> void:
	var entity := area.get_parent() as Node
	if entity == null or entity in _already_hit:
		return
	if not entity.has_method("receive_hit"):
		return
	_already_hit.append(entity)
	hit_landed.emit(entity, attack)
	entity.receive_hit(attack, self)
