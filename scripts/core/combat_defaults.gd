class_name CombatDefaults
extends RefCounted

## Valores provisórios do protótipo (ADR-004/GAME_BALANCE.md seção 4).
## Estes valores NÃO são balanceamento final: existem para tornar o protótipo
## testável. Ajustar aqui e documentar alterações em GAME_BALANCE.md.

## Jogador — vida em MEIOS-CORAÇÕES e postura confirmados (O5, 06/11/2026)
## Inicial: 10 meios (5 corações). Máxima: 40 meios (20 corações, via
## itens de miniboss). Postura fixa em 60 durante todo o jogo.
const PLAYER_MAX_HEALTH: float = 10.0
const PLAYER_MAX_HEALTH_MAX: float = 40.0
const PLAYER_MAX_POSTURE: float = 60.0
const PLAYER_POSTURE_RECOVERY_RATE: float = 25.0
## Q4 preservado (PD-15/G64, 06/12/2026): com ciclo de ~1,5 s entre impactos,
## 2 parries perfeitos consecutivos (20 + 20) quebram os 40 de postura do
## inimigo — a recuperação (12/s) só começa após este atraso. Compartilhado
## entre jogador e inimigo (comportamento anterior preservado; a assimetria
## de taxa fica em PLAYER/ENEMY_POSTURE_RECOVERY_RATE).
const POSTURE_RECOVERY_DELAY: float = 1.6

## Custos defensivos (O5): custo fixo por ataque, independente do ataque.
## Parte E (caso 11 do gate — "postura desce rápido"): os 6 originais de
## O5 rebaixados para parry imperfeito 3 / bloqueio 4 — gradiente
## parry perfeito (0) < parry imperfeito < bloqueio. PROVISÓRIO até o
## re-playtest do gate (R2).
const PARRY_POSTURE_COST: float = 3.0
const BLOCK_POSTURE_COST: float = 4.0

## Ataque básico de Neko (fases: startup → active → recovery)
## Dano da espada inicial confirmado: 10 (O5).
const ATTACK_STARTUP: float = 0.10
const ATTACK_ACTIVE: float = 0.12
const ATTACK_RECOVERY: float = 0.23
const ATTACK_DAMAGE: float = 10.0
const ATTACK_POSTURE_DAMAGE: float = 10.0

## Defesa (bloqueio / parry / parry perfeito) — janelas ampliado após playtest 04/11/2026
const PARRY_WINDOW: float = 0.30
const PERFECT_PARRY_WINDOW: float = 0.15
const PERFECT_PARRY_ENEMY_POSTURE_DAMAGE: float = 20.0
const ENEMY_FLINCH_DURATION: float = 0.35

## Esquiva/dash (G19 — Shift; 8 direções relativas à câmera; sem direção
## = orientação atual; sem custo de postura; sem stamina). Valores
## PROVISÓRIOS até balanceamento.
const DODGE_DURATION: float = 0.30
const DODGE_IFRAMES: float = 0.18
const DODGE_COOLDOWN: float = 0.50
const DODGE_IFRAME_GRACE: int = 2

## Corrida (G37/G46 — criador): Control segurado + movimento (run_modifier);
## gamepad = analógico totalmente inclinado. SEM custo (corrida infinita).
## Multiplicador PROVISÓRIO (PR10).
const RUN_SPEED_MULTIPLIER: float = 1.45
const RUN_STICK_THRESHOLD: float = 0.95

## Miniboss (G38 — criador, 16/11/2026): inimigo elite dos 2 minibosses de
## Kirigakure (oeste guarda 50 Crunchies; santuário guarda a Chave
## Especial). Valores PROVISÓRIOS (PR10) — spec de ataques próprios:
## PROPOSTA pendente (PD-33).
const MINIBOSS_HEALTH: float = 90.0
const MINIBOSS_SCALE: float = 1.35
const MINIBOSS_DAMAGE_MULTIPLIER: float = 1.5
const INPUT_BUFFER_WINDOW: float = 0.15

## FASE 3 (FASE 3 prompt — 3.2 Pílula Curativa, G18/Q5) — PROVISÓRIO:
## cargas da cura, fração da vida MÁXIMA por carga e duração do uso
## (vulnerável durante). Ícone: placeholder do agente (o asset é do criador).
const CURE_CHARGES_MAX: int = 4
const CURE_HEAL_FRACTION: float = 0.4
const CURE_USE_DURATION: float = 1.0

## FASE 3 (3.4 — Q10 confirmado): ataque carregado e arco — PROVISÓRIO.
const CHARGE_THRESHOLD: float = 0.7
const CHARGED_DAMAGE_MULT: float = 2.0
const CHARGED_POSTURE_MULT: float = 1.5
const BOW_DAMAGE_RATIO: float = 0.5
const BOW_POSTURE_RATIO: float = 0.5
const BOW_RELOAD: float = 5.0

## FASE 3 (3.5 — G32): pulo e dano de queda — PROVISÓRIO.
const JUMP_SPEED: float = 6.6
const FALL_DAMAGE_MIN_HEIGHT: float = 7.0
const FALL_DAMAGE_PER_METER: float = 5.0

## FASE 3 (3.6 — G22/Q8): progressão — tabela de XP PROVISÓRIA
## (injetável; NÃO são efeitos de habilidade). Listada em PENDING_DECISIONS.
## LIGADA em 06/12/2026 (G65): add_xp aplica a tabela — a cada nível sobe,
## concede 1 ponto de habilidade (G22). Acima do nível 10 (tabela esgotada)
## não há progressão até a curva definitiva (O32/PD-40).
const PROGRESSION_XP_TABLE: Array = [100, 250, 450, 700, 1000, 1350,
        1750, 2200, 2700]
## Hit-stop: congelamento do inimigo ao ser atingido (06/12/2026).
const HIT_FREEZE_DURATION: float = 0.12
## Flash branco do inimigo: preenchimento por 3 frames @60 fps (~0,05 s).
const HIT_WHITE_FLASH_HOLD: float = 0.05

## Estados de dano / postura quebrada — reforçados após playtest 04/11/2026
const STAGGER_DURATION_PLAYER: float = 1.0
const STAGGER_DURATION_ENEMY: float = 2.0
const POSTURE_RESET_FRACTION_PLAYER: float = 0.4
const POSTURE_RESET_FRACTION_ENEMY: float = 0.35
const STAGGER_DAMAGE_MULT: float = 1.5
const KNOCKBACK_STRENGTH: float = 140.0
const HIT_REACTION_DURATION: float = 0.15

## Inimigo de teste — windup mais longo e legível (feedback de playtest)
## HP 30 confirmado para inimigos fracos iniciais (O5). Dano do ataque
## inimigo em meios-corações (2 corações por acerto) é PROPOSTO — o autor
## não definiu o dano dos ataques inimigos.
const ENEMY_MAX_HEALTH: float = 30.0
## Q4: inimigo fraco 30-40 (parry perfeito de 20 quebra em 2);
## postura alta so em elites/chefes. Valor a playtest.
const ENEMY_MAX_POSTURE: float = 40.0
# D1: o ataque inimigo não carrega postura (posture_damage = 0 em
# enemy_3d._build_attack) — golpes diretos em Neko não geram postura.
const ENEMY_ATTACK_DAMAGE: float = 4.0
const ENEMY_WINDUP: float = 0.75
const ENEMY_WINDUP_TRACK_FRACTION: float = 0.4
const ENEMY_ATTACK_ACTIVE: float = 0.12
const ENEMY_RECOVER: float = 0.8
const ENEMY_ATTACK_COOLDOWN: float = 0.4
const ENEMY_POSTURE_RECOVERY_RATE: float = 12.0

## Morte e respawn (feedback de playtest)
const RESPAWN_DELAY: float = 1.5

## Protótipo 3D — movimento, câmera e mira (provisórios; ADR-012).
## Tempos de combate (startup/active/recovery, janelas, staggers) permanecem
## os mesmos do protótipo 2D — as regras são preservadas na migração.
const PLAYER_SPEED_3D: float = 4.6
const PLAYER_ACCEL_3D: float = 40.0
const PLAYER_TURN_SPEED_3D: float = 14.0
const DODGE_SPEED_3D: float = 9.5
const GRAVITY_3D: float = 18.0
const PLAYER_ATTACK_OFFSET_3D: float = 1.0

const CAMERA_PIVOT_HEIGHT: float = 1.5
const CAMERA_DISTANCE: float = 4.5
const CAMERA_FOLLOW_SPEED: float = 12.0
const CAMERA_PITCH_MIN: float = -1.1
const CAMERA_PITCH_MAX: float = 0.5
const CAMERA_SENSITIVITY: float = 0.0032
const CAMERA_LOCKON_LERP: float = 8.0

## Gamepad (D6 — analógico direito gira a câmera). Valores PROPOSTOS
## (política PR10): zona morta do stick e velocidade máxima em rad/s.
const GAMEPAD_STICK_DEADZONE: float = 0.2
const GAMEPAD_CAMERA_SPEED: float = 2.5

## D3/O33: cooldown de reabertura da janela de parry perfeito (PROPOSTO —
## a duração exata permanece OPEN; o bloqueio normal não é afetado).
const PARRY_WINDOW_COOLDOWN: float = 0.5

## AK-009: taxa de decaimento exponencial do empurrão (PROPOSTO).
const KNOCKBACK_DAMP: float = 6.0

## Q11/O34: debounce da roda do mouse para troca de alvos (PROPOSTO).
const TARGET_SWITCH_DEBOUNCE: float = 0.15

const LOCKON_RANGE: float = 11.0
const LOCKON_BREAK_FACTOR: float = 1.25

const ENEMY_SPEED_3D: float = 3.4
const ENEMY_ATTACK_RANGE_3D: float = 2.0
const ENEMY_ATTACK_OFFSET_3D: float = 1.1
const ENEMY_DETECT_RADIUS_3D: float = 9.0

## Economia (referência futura — confirmada como aproximada)
const CRUNCHIES_LOSS_ON_DEATH: float = 0.05

## Experiência (N24 — contabilização direta, sem item físico). Valor por
## inimigo PROPOSTO (exemplo do autor: +500 EXP); fórmulas permanecem OPEN.
## Q8: inimigo fraco ~10 XP (faixa sugerida 8-15, a validar com os
## precos de loja). O antigo 500 era absurdo para 30 HP.
const ENEMY_XP: float = 10.0
