class_name PostureComponent
extends Node

## Postura reutilizável (GDD.md seção 5).
## Semântica: current_posture é a PRESSÃO ACUMULADA (0 = postura intacta).
## add_damage acumula pressão; ao atingir max_posture a postura quebra
## (posture_broken, uma vez por ciclo) e só volta após reset().
## tick() recupera, reduzindo a pressão em direção a zero.

signal posture_changed(current: float, maximum: float)
signal posture_broken

@export var max_posture: float = 100.0
@export var recovery_rate: float = 25.0
@export var recovery_delay: float = 1.0

var current_posture: float = 0.0
var is_broken: bool = false
var _time_since_damage: float = INF
## G16: SEGURANDO a defesa recupera postura mesmo dentro do atraso —
## definido pelo dono do componente a cada frame.
var recover_early: bool = false


func _physics_process(delta: float) -> void:
	tick(delta)


## Recuperação temporal. Chamado por _physics_process quando na árvore;
## exposto publicamente para testes determinísticos.
func tick(delta: float) -> void:
	_time_since_damage += delta
	if is_broken or current_posture <= 0.0:
		return
	if recover_early or _time_since_damage >= recovery_delay:
		var before := current_posture
		current_posture = maxf(current_posture - recovery_rate * delta, 0.0)
		if current_posture != before:
			posture_changed.emit(current_posture, max_posture)


func add_damage(amount: float) -> void:
	if amount <= 0.0:
		return
	_time_since_damage = 0.0
	if is_broken:
		return
	current_posture = minf(current_posture + amount, max_posture)
	posture_changed.emit(current_posture, max_posture)
	if current_posture >= max_posture:
		is_broken = true
		posture_broken.emit()


## G16: abate reduz em 50% a pressão acumulada (60 máx, 40 → 20).
func reduce_half() -> void:
	if is_broken:
		return
	current_posture = maxf(current_posture * 0.5, 0.0)
	_time_since_damage = 0.0
	posture_changed.emit(current_posture, max_posture)


## Reestabelece a postura após a quebra (ex.: fim do stagger).
func reset(fraction: float) -> void:
	is_broken = false
	current_posture = clampf(max_posture * fraction, 0.0, max_posture)
	_time_since_damage = 0.0
	posture_changed.emit(current_posture, max_posture)
