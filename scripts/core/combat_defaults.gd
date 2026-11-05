class_name CombatDefaults
extends RefCounted

## Valores provisórios do protótipo técnico (ADR-004/GAME_BALANCE.md seção 4).
## Estes valores NÃO são balanceamento final: existem para tornar o protótipo
## testável. Ajustar aqui e documentar alterações em GAME_BALANCE.md.

## Jogador
const PLAYER_SPEED: float = 140.0
const PLAYER_MAX_HEALTH: float = 100.0
const PLAYER_MAX_POSTURE: float = 100.0
const PLAYER_POSTURE_RECOVERY_RATE: float = 25.0
const POSTURE_RECOVERY_DELAY: float = 0.8

## Ataque básico de Neko (fases: startup → active → recovery)
const ATTACK_STARTUP: float = 0.10
const ATTACK_ACTIVE: float = 0.12
const ATTACK_RECOVERY: float = 0.23
const ATTACK_DAMAGE: float = 10.0
const ATTACK_POSTURE_DAMAGE: float = 10.0
const ATTACK_HITBOX_OFFSET: float = 22.0

## Defesa (bloqueio / parry / parry perfeito) — ampliado após playtest 04/11/2026
const PARRY_WINDOW: float = 0.30
const PERFECT_PARRY_WINDOW: float = 0.15
const PARRY_POSTURE_COST: float = 5.0
const PERFECT_PARRY_ENEMY_POSTURE_DAMAGE: float = 20.0
const ENEMY_FLINCH_DURATION: float = 0.35

## Esquiva e buffers de entrada
const DODGE_SPEED: float = 300.0
const DODGE_DURATION: float = 0.30
const DODGE_IFRAMES: float = 0.18
const DODGE_COOLDOWN: float = 0.50
const INPUT_BUFFER_WINDOW: float = 0.15

## Estados de dano / postura quebrada — reforçados após playtest 04/11/2026
const STAGGER_DURATION_PLAYER: float = 1.0
const STAGGER_DURATION_ENEMY: float = 2.0
const POSTURE_RESET_FRACTION_PLAYER: float = 0.4
const POSTURE_RESET_FRACTION_ENEMY: float = 0.35
const STAGGER_DAMAGE_MULT: float = 1.5
const KNOCKBACK_STRENGTH: float = 140.0
const HIT_REACTION_DURATION: float = 0.15

## Inimigo de teste — windup mais longo e legível (feedback de playtest)
const ENEMY_SPEED: float = 90.0
const ENEMY_MAX_HEALTH: float = 40.0
const ENEMY_MAX_POSTURE: float = 80.0
const ENEMY_ATTACK_DAMAGE: float = 12.0
const ENEMY_ATTACK_POSTURE_DAMAGE: float = 15.0
const ENEMY_WINDUP: float = 0.75
const ENEMY_WINDUP_TRACK_FRACTION: float = 0.4
const ENEMY_WINDUP_DEEP_FRACTION: float = 0.6
const ENEMY_ATTACK_ACTIVE: float = 0.12
const ENEMY_RECOVER: float = 0.8
const ENEMY_ATTACK_RANGE: float = 36.0
const ENEMY_DETECT_RADIUS: float = 150.0
const ENEMY_ATTACK_COOLDOWN: float = 0.4
const ENEMY_POSTURE_RECOVERY_RATE: float = 12.0

## Morte e respawn (feedback de playtest)
const RESPAWN_DELAY: float = 1.5

## Economia (referência futura — confirmada como aproximada)
const KIBBLE_LOSS_ON_DEATH: float = 0.05
