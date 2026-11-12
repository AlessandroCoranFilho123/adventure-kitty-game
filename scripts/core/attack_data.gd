class_name AttackData
extends Resource

## Q9: tipos de dano — apenas para feedback/VFX, sem resistências nem
## multiplicadores (GDD proíbe resistências sem necessidade concreta).
enum DamageType { FISICO, PROJETIL, ESPECIAL }

## Q2: dano residual em bloqueio — 0 por padrão; ataques pesados
## específicos podem definir uma fração (ex.: 0.15).
@export var chip_damage_ratio: float = 0.0

## Q3: sobrescreve o custo de postura do bloqueio (6 padrão);
## 0 = usa o padrão global. Ataques pesados: 12–18.
@export var block_posture_cost_override: float = 0.0

@export var damage_type: DamageType = DamageType.FISICO

## Definição data-driven de um ataque (TECHNICAL_DESIGN.md 12).
## Instâncias são criadas pelos atacantes e carregadas pela Hitbox.

@export var attack_id: StringName = &"attack_basic"
@export var damage: float = 10.0
@export var posture_damage: float = 10.0
@export var unblockable: bool = false
@export var parryable: bool = true
@export var knockback_strength: float = 140.0
