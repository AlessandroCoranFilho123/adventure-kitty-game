class_name HealthComponent
extends Node

## Vida reutilizável de qualquer entidade combatente.
## Emite died exatamente uma vez (ENEMIES_AND_BOSSES.md, Parte I §4).

signal health_changed(current: float, maximum: float)
signal died

@export var max_health: float = 100.0

var current_health: float = 0.0
var is_dead: bool = false


func _ready() -> void:
	if current_health <= 0.0:
		current_health = max_health


func take_damage(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		is_dead = true
		died.emit()


func heal(amount: float) -> void:
	if is_dead or amount <= 0.0:
		return
	current_health = minf(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


func reset() -> void:
	is_dead = false
	current_health = max_health
	health_changed.emit(current_health, max_health)


## Aumenta a vida máxima (ex.: coração de miniboss — O5) e cura o acréscimo.
func increase_max(amount: float) -> void:
	if amount <= 0.0 or is_dead:
		return
	max_health += amount
	current_health = minf(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


## Aplica um estado vindo do save (ponto único de carga — L4) e emite
## health_changed, para a HUD reconstruir imediatamente (AK-032).
func apply_state(current: float, maximum: float) -> void:
	is_dead = false
	max_health = maximum
	current_health = clampf(current, 0.0, max_health)
	health_changed.emit(current_health, max_health)
