---
name: adventure-kitty
description: Conhecimento especializado para desenvolver Adventure Kitty — jogo de ação-aventura 2D top-down em Godot 4.7.2/GDScript com combate de postura e parry perfeito. Usar ao implementar qualquer sistema, cena ou conteúdo do projeto.
---

# Skill: Adventure Kitty Development

Conhecimento especializado para desenvolvimento do Adventure Kitty. Este documento complementa (não duplica) `AGENTS.md` e `docs/PROJECT_RULES.md`, focando em **como implementar** dentro dos padrões do projeto.

## 1. Identidade e filosofia

- Ação-aventura 2D top-down, pixel art de alta densidade (referência Eastward), 10 reinos, combate técnico com espada.
- Filosofia: qualidade > quantidade; validar mecânicas antes de produzir conteúdo; escopo controlado; acessibilidade sem remover domínio.
- Referências são para princípios, nunca para cópia de conteúdo (Zelda LTTP: exploração; Sekiro/Nine Sols: postura/parry; Eastward: densidade visual).

## 2. Convenções Godot do projeto

- Godot 4.7.2 Stable, GDScript tipado. Não usar beta. Não migrar versão sem avaliação.
- Renderizador Compatibility (ADR-003, PROPOSED); resolução provisória 640×360 com nearest + stretch `canvas_items` + escala inteira (ADR-004, provisório).
- Sem autoloads no protótipo (ADR-009). Comunicação local por sinais; referências diretas apenas locais e previsíveis.
- Nomes de actions do Input Map: `move_up/down/left/right`, `attack`, `charge_attack`, `ranged_attack`, `block` (bloqueio/parry), `dodge`, `interact`, `open_inventory`, `open_map`, `pause`.
- IDs estáveis para dados: `item_dry_leaf`, `weapon_iron_sword`, `enemy_...`, `kingdom_01_map`.

## 3. Arquitetura de combate (padrões obrigatórios)

### 3.1. Componentes

- `HealthComponent` (vida, dano, morte) e `PostureComponent` (postura, dano de postura, recuperação com atraso, quebra, reset) — reutilizáveis entre Neko, inimigos e chefes.
- Hitbox/hurtbox como `Area2D` com layers/masks dedicados; hitbox desabilitada fora da janela ativa.
- `CombatResolver` centraliza a resolução de interações. A regra do parry perfeito existe **uma única vez**, no resolver.

### 3.2. Ordem de resolução de um acerto (invariante do projeto)

1. Defensor morto → ignorar.
2. Defensor em i-frames (esquiva) → evadido, sem efeito.
3. Ataque dentro da janela de parry **perfeita** (início da janela) → parry perfeito: **zero dano de vida, zero custo de postura do defensor, dano de postura ao atacante**, reação de flinch no atacante.
4. Dentro da janela de parry normal → sem dano de vida, pequeno custo de postura.
5. Defensor bloqueando → sem dano de vida, pressão de postura no defensor; se postura exceder máximo → quebra.
6. Caso contrário → dano de vida + hit reaction.

### 3.3. Estados

- Neko (protótipo): `IDLE, MOVING, ATTACKING, BLOCKING, PARRYING, DODGING, HIT, STAGGERED, DEAD`.
- Inimigo: `IDLE, CHASE, WINDUP, ATTACK, RECOVER, STAGGERED, DEAD`.
- FSM explícita por entidade no protótipo (ADR-006); framework genérico só com necessidade real.
- A lógica determina validade de ações; animação apenas sinaliza eventos (TECHNICAL_DESIGN.md 7.3). Feedback visual nunca contradiz o resultado mecânico (PROJECT_RULES.md 6).

### 3.4. Telegraphs

- Todo ataque inimigo tem windup legível antes da janela ativa; recuperação punível; ataques não bloqueáveis (quando existirem) com telegraph distinto.

## 4. Valores de balanceamento

- Todos os valores provisórios vivem em `scripts/core/combat_defaults.gd` — nunca espalhar números por scripts.
- Valores atuais são PROPOSTED/provisórios (GAME_BALANCE.md 4); ajustar lá e documentar.

## 5. Pixel art e animação

- Filtro nearest, sem blur; animações de personagens em **oito direções** (decisão confirmada) — arquitetura de spritesheets e de seleção de animação deve nascer 8-dir, não 4-dir "por enquanto".
- Hitboxes acompanham a animação; dano só na janela ativa; sem hitbox genérica sempre ligada.
- Placeholders programáticos são provisórios e registrados (ART_BIBLE.md 6, ASSET_REGISTRY.md).

## 6. Áudio

- Buses: Master/Music/SFX/Ambience com controle independente (implementar com AudioServer buses quando o sistema de áudio entrar).
- Identidade sonora do parry perfeito deve ser inconfundível (requisito confirmado).

## 7. Dados e persistência

- Definições (itens, inimigos, ataques) em `Resource` com IDs estáveis; dados separados da lógica.
- Save local versionado, múltiplos slots, validação e migração; nunca descartar save corrompido silenciosamente; escrita atômica quando prático (TECHNICAL_DESIGN.md 13).

## 8. Testes

- Harness nativo headless: `godot --headless --path . --script res://tests/run_tests.gd`.
- Regras críticas testadas: ordem de resolução da seção 3.2, postura (quebra/recuperação/reset), dano único por ataque, i-frames.
- Playtest manual para sensação de combate é irredutível.

## 9. Workflow

1. Antes de implementar: ler AGENTS.md → PROJECT_RULES.md → docs relevantes → código existente relacionado.
2. Implementar de forma incremental e focada; validar com as três camadas de TEST_PLAN.md.
3. Atualizar documentação afetada + registro de decisões; CHANGELOG.md para mudanças relevantes.
4. Commits coerentes (feat/fix/refactor/perf/test/docs/art/audio/build); nunca push sem autorização.

## 10. Definition of Done (padrão do projeto)

Uma funcionalidade está concluída quando: critérios de aceitação atendidos (SCOPE.md/GDD.md), testes passaram (executados de fato), sem regressão crítica conhecida, código revisado e legível, documentação atualizada e comportamento verificado em execução real. Existir código não significa concluído.
