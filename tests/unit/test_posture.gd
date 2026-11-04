extends RefCounted

## Testes unitários de PostureComponent e HealthComponent (TEST_PLAN.md 3.2).
## Semântica da postura: current_posture é PRESSÃO ACUMULADA
## (0 = intacta; quebra ao atingir max; recuperação reduz em direção a 0).

static func run() -> Array[String]:
	var failures: Array[String] = []
	_test_accumulates_and_breaks(failures)
	_test_no_double_break(failures)
	_test_recovery_after_delay(failures)
	_test_no_recovery_while_broken(failures)
	_test_reset_fraction(failures)
	_test_health_dies_once(failures)
	return failures


static func _check(failures: Array[String], test_name: String, condition: bool) -> void:
	if not condition:
		failures.append("test_posture: %s" % test_name)


static func _make_posture(maximum: float) -> PostureComponent:
	var comp := PostureComponent.new()
	comp.max_posture = maximum
	return comp


static func _test_accumulates_and_breaks(failures: Array[String]) -> void:
	var comp := _make_posture(80.0)
	var counter := {"breaks": 0}
	comp.posture_broken.connect(func() -> void: counter["breaks"] += 1)
	comp.add_damage(30.0)
	_check(failures, "postura acumula pressão (30/80)", is_equal_approx(comp.current_posture, 30.0))
	_check(failures, "postura não quebra antes do máximo", not comp.is_broken)
	comp.add_damage(50.0)
	_check(failures, "postura quebra ao atingir o máximo", comp.is_broken)
	_check(failures, "posture_broken emitido exatamente uma vez", counter["breaks"] == 1)
	comp.free()


static func _test_no_double_break(failures: Array[String]) -> void:
	var comp := _make_posture(80.0)
	var counter := {"breaks": 0}
	comp.posture_broken.connect(func() -> void: counter["breaks"] += 1)
	comp.add_damage(80.0)
	comp.add_damage(10.0)
	_check(failures, "sem quebra dupla", counter["breaks"] == 1)
	_check(failures, "pressão permanece no máximo", is_equal_approx(comp.current_posture, 80.0))
	comp.free()


static func _test_recovery_after_delay(failures: Array[String]) -> void:
	var comp := _make_posture(100.0)
	comp.recovery_rate = 25.0
	comp.recovery_delay = 1.0
	comp.add_damage(40.0)
	comp.tick(0.5)
	_check(failures, "não recupera antes do atraso", is_equal_approx(comp.current_posture, 40.0))
	comp.tick(0.6)
	_check(failures, "recupera após o atraso (40 - 15 = 25)", is_equal_approx(comp.current_posture, 25.0))
	comp.tick(1.0)
	_check(failures, "recuperação reduz até zero (25 - 25)", is_equal_approx(comp.current_posture, 0.0))
	comp.tick(10.0)
	_check(failures, "pressão nunca fica negativa", is_equal_approx(comp.current_posture, 0.0))
	comp.free()


static func _test_no_recovery_while_broken(failures: Array[String]) -> void:
	var comp := _make_posture(80.0)
	comp.recovery_rate = 25.0
	comp.add_damage(80.0)
	_check(failures, "postura quebrada para o teste", comp.is_broken)
	comp.tick(5.0)
	_check(failures, "postura quebrada não recupera sozinha", is_equal_approx(comp.current_posture, 80.0))
	comp.free()


static func _test_reset_fraction(failures: Array[String]) -> void:
	var comp := _make_posture(80.0)
	comp.add_damage(80.0)
	_check(failures, "quebrado antes do reset", comp.is_broken)
	comp.reset(0.5)
	_check(failures, "reset restaura fração (50% de 80 de pressão)", is_equal_approx(comp.current_posture, 40.0))
	_check(failures, "reset limpa a quebra", not comp.is_broken)
	comp.add_damage(45.0)
	_check(failures, "pode quebrar novamente após reset", comp.is_broken)
	comp.free()


static func _test_health_dies_once(failures: Array[String]) -> void:
	var comp := HealthComponent.new()
	comp.max_health = 40.0
	comp.current_health = 40.0
	var counter := {"deaths": 0}
	comp.died.connect(func() -> void: counter["deaths"] += 1)
	comp.take_damage(10.0)
	_check(failures, "vida reduz corretamente", is_equal_approx(comp.current_health, 30.0))
	_check(failures, "vivo após dano parcial", not comp.is_dead)
	comp.take_damage(100.0)
	_check(failures, "morte em dano letal", comp.is_dead)
	comp.take_damage(20.0)
	_check(failures, "dano após morte é ignorado", is_equal_approx(comp.current_health, 0.0))
	_check(failures, "died emitido exatamente uma vez", counter["deaths"] == 1)
	comp.free()
