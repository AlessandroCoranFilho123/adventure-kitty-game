extends SceneTree

## Harness de testes nativo do projeto (ADR-007 / TEST_PLAN.md).
## Execução: godot --headless --path . --script res://tests/run_tests.gd
## Sem dependências externas — orçamento R$ 0,00.

const SUITES := [
	preload("res://tests/unit/test_posture.gd"),
	preload("res://tests/unit/test_combat_rules.gd"),
	preload("res://tests/unit/test_save_manager.gd"),
	preload("res://tests/unit/test_kingdom_objectives.gd"),
]


func _initialize() -> void:
	var failures: Array[String] = []
	print("=== Adventure Kitty — Testes Unitários (harness nativo) ===")
	for suite in SUITES:
		var suite_failures := (suite as Script).run() as Array[String]
		failures.append_array(suite_failures)

	if failures.is_empty():
		print("TODOS OS TESTES PASSARAM (%d suítes)" % SUITES.size())
		quit(0)
	else:
		printerr("%d FALHA(S):" % failures.size())
		for failure in failures:
			printerr("  FALHOU: %s" % failure)
		quit(1)
