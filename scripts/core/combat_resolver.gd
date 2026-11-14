class_name CombatResolver
extends RefCounted

## Regras compartilhadas de resolução de combate (ADR-005).
## A regra do parry perfeito existe APENAS aqui — nunca duplicá-la por
## entidade (TECHNICAL_DESIGN.md 8.3, PROJECT_RULES.md 6).
##
## Interface esperada do defensor (duck typing documentada):
##   is_invulnerable() -> bool
##   get_defense_state() -> int (DefenseState)
##   get_parry_window_elapsed() -> float
##   posture -> PostureComponent
##   health -> HealthComponent
##   on_hit_taken(attack: AttackData, attacker: Node)   [opcional]
## O atacante pode implementar on_attack_parried(perfect: bool)  [opcional]

enum Outcome { EVADED, PERFECT_PARRY, PARRY, BLOCK, HIT }
enum DefenseState { NONE, BLOCKING, PARRY_WINDOW }


## Determina o resultado de um acerto com base no estado defensivo atual
## do defensor. Função pura — testável isoladamente.
static func resolve_attack(attack: AttackData, invulnerable: bool, defense_state: int, parry_elapsed: float) -> int:
	if invulnerable:
		return Outcome.EVADED
	if attack.unblockable:
		return Outcome.HIT
	match defense_state:
		DefenseState.PARRY_WINDOW:
			if parry_elapsed > CombatDefaults.PARRY_WINDOW:
				# Janela esgotada sem transição de estado: parry falhou.
				return Outcome.HIT
			if not attack.parryable:
				# D2: não parryável, mas bloqueável — executar o bloqueio
				# normal (o parry perfeito não funciona contra ele).
				return Outcome.BLOCK
			if parry_elapsed <= CombatDefaults.PERFECT_PARRY_WINDOW:
				return Outcome.PERFECT_PARRY
			return Outcome.PARRY
		DefenseState.BLOCKING:
			return Outcome.BLOCK
		_:
			return Outcome.HIT


## Aplica o resultado a defensor e atacante via componentes.
## Regra confirmada (G3): parry perfeito NÃO consome a postura do defensor
## e REDUZ a postura do atacante.
static func apply_outcome(defender: Node, attacker: Node, attack: AttackData, outcome: int) -> Dictionary:
	var result := {
		"outcome": outcome,
		"damage_dealt": 0.0,
		"posture_damage_dealt": 0.0,
	}
	match outcome:
		Outcome.EVADED:
			pass
		Outcome.PERFECT_PARRY:
			if attacker != null and attacker.get("posture") != null:
				attacker.posture.add_damage(CombatDefaults.PERFECT_PARRY_ENEMY_POSTURE_DAMAGE)
				result["posture_damage_dealt"] = CombatDefaults.PERFECT_PARRY_ENEMY_POSTURE_DAMAGE
			if attacker != null and attacker.has_method("on_attack_parried"):
				attacker.on_attack_parried(true)
		Outcome.PARRY:
			defender.posture.add_damage(CombatDefaults.PARRY_POSTURE_COST)
			result["posture_damage_dealt"] = CombatDefaults.PARRY_POSTURE_COST
		Outcome.BLOCK:
			# Q2/Q3: custo padrão (O5 fixava 6; Parte E — caso 11 do gate —
			# rebaixou o padrão provisório para 4), com override por ataque
			# (pesados 12–18); dano residual 0% global, ratio opcional.
			var block_cost := CombatDefaults.BLOCK_POSTURE_COST
			if attack.block_posture_cost_override > 0.0:
				block_cost = attack.block_posture_cost_override
			defender.posture.add_damage(block_cost)
			result["posture_damage_dealt"] = block_cost
			if attack.chip_damage_ratio > 0.0:
				defender.health.take_damage(attack.damage * attack.chip_damage_ratio)
				result["damage_dealt"] = attack.damage * attack.chip_damage_ratio
		Outcome.HIT:
			defender.health.take_damage(attack.damage)
			result["damage_dealt"] = attack.damage
			# AK-001: um golpe que acerta transfere a pressão de postura do
			# ataque ao defensor. D1 diferencia os lados: o ataque do inimigo
			# carrega posture_damage = 0, então Neko não ganha postura por
			# golpe direto — a pressão de espada (10, PROPOSTO) vale para
			# inimigos.
			if defender.get("posture") != null and attack.posture_damage > 0.0:
				defender.posture.add_damage(attack.posture_damage)
				result["posture_damage_dealt"] = attack.posture_damage
			if defender.has_method("on_hit_taken"):
				defender.on_hit_taken(attack, attacker)
	return result
