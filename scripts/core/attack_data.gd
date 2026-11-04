class_name AttackData
extends Resource

## Definição data-driven de um ataque (TECHNICAL_DESIGN.md 12).
## Instâncias são criadas pelos atacantes e carregadas pela Hitbox.

@export var attack_id: StringName = &"attack_basic"
@export var damage: float = 10.0
@export var posture_damage: float = 10.0
@export var unblockable: bool = false
@export var parryable: bool = true
@export var knockback_strength: float = 140.0
