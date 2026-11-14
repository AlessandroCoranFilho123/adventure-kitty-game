extends SceneTree

## Instrumento de medição (E.0/E.2 — GRUPO 5, PROMPT v2). Não é suíte de
## aprovação: é o varredor que registra o desfecho de cada instante de
## golpe em relação ao início da defesa, em dois modos (segurando e
## soltando), usando o CombatResolver real. Os estados simulados espelham
## player_3d.gd: a janela cumpre a duração completa mesmo com o botão
## solto (Parte E, caso 6); segurado além da janela, vira bloqueio.
## Execução: godot --headless --path . --script res://tests/measure_defense_sweep.gd

const STEP := 0.02
const HORIZON := 0.60
const TAP_RELEASE_AT := 0.05  # modo TAP: botão solto nesse instante


func _initialize() -> void:
	var attack := AttackData.new()
	attack.damage = 4.0
	attack.posture_damage = 10.0
	attack.parryable = true

	var dist_hold := {}
	var dist_tap := {}
	print("=== VARREDURA DE DEFESA (PARRY_WINDOW=%.2f, PERFECT=%.2f, custos parry=%.1f/bloqueio=%.1f) ===" % [
		CombatDefaults.PARRY_WINDOW, CombatDefaults.PERFECT_PARRY_WINDOW,
		CombatDefaults.PARRY_POSTURE_COST, CombatDefaults.BLOCK_POSTURE_COST])
	print("%6s | %-14s | %-14s | desfecho" % ["t(golpe)", "modo", "estado na hora"])

	for i in int(HORIZON / STEP) + 1:
		var t := snappedf(i * STEP, 0.001)
		# MODO HOLD: botão segurado desde t=0; após a janela, BLOCKING.
		var state_hold: int = CombatResolver.DefenseState.PARRY_WINDOW \
				if t <= CombatDefaults.PARRY_WINDOW \
				else CombatResolver.DefenseState.BLOCKING
		# MODO TAP: solta em TAP_RELEASE_AT, mas a janela sobrevive até
		# expirar (Parte E) — depois dela, defesa nenhuma.
		var state_tap: int = CombatResolver.DefenseState.PARRY_WINDOW \
				if t <= CombatDefaults.PARRY_WINDOW \
				else CombatResolver.DefenseState.NONE
		var r_hold: int = CombatResolver.resolve_attack(attack, false, state_hold, t)
		var r_tap: int = CombatResolver.resolve_attack(attack, false, state_tap, t)
		var name_hold: String = CombatResolver.Outcome.keys()[r_hold]
		var name_tap: String = CombatResolver.Outcome.keys()[r_tap]
		dist_hold[name_hold] = int(dist_hold.get(name_hold, 0)) + 1
		dist_tap[name_tap] = int(dist_tap.get(name_tap, 0)) + 1
		print("%6.2f | HOLD %-13s | TAP %-13s" % [t, name_hold, name_tap])

	print("=== DISTRIBUIÇÃO (HOLD / TAP) ===")
	for k in ["PERFECT_PARRY", "PARRY", "BLOCK", "HIT", "EVADED"]:
		print("%s: hold=%d tap=%d" % [k, int(dist_hold.get(k, 0)), int(dist_tap.get(k, 0))])
	quit(0)
