---
name: adventure-kitty
description: Conhecimento especializado para desenvolver Adventure Kitty — jogo de ação-aventura 3D em terceira pessoa em Godot 4.7.2/GDScript com combate de postura e parry perfeito, câmera third-person e lock-on. Usar ao implementar qualquer sistema, cena ou conteúdo do projeto.
---

# Skill: Adventure Kitty Development

Conhecimento especializado para desenvolvimento do Adventure Kitty. Este documento complementa (não duplica) `AGENTS.md` e `docs/PROJECT_RULES.md`, focando em **como implementar** dentro dos padrões do projeto.

## 1. Identidade e filosofia

- Ação-aventura **3D em terceira pessoa** (migração definitiva 2D→3D — ADR-012), 10 reinos, combate técnico com espada, câmera atrás de Neko com controle livre e lock-on.
- **Escopo de distribuição: uso pessoal do criador (D15)** — sem comercialização, Steam ou distribuição pública. Licenciamento comercial de assets NÃO é requisito de produção, mas **proveniência e restrições continuam registradas** (não é autorização automática de direitos autorais).
- Filosofia: qualidade > quantidade; validar mecânicas antes de produzir conteúdo; escopo controlado; acessibilidade sem remover domínio.
- Referências são para princípios, nunca para cópia de conteúdo (Zelda LTTP: exploração; Sekiro/Nine Sols: postura/parry e câmera de combate; Eastward: densidade visual conceitual).

## 2. Convenções Godot do projeto

- Godot 4.7.2 Stable, GDScript tipado. Não usar beta. Não migrar versão sem avaliação.
- Renderizador **Compatibility (CONFIRMED — ADR-003/Q19)**; não migrar sem decisão do criador. UI em `CanvasLayer` com stretch `canvas_items`; a cena 3D renderiza em resolução de janela. **Estilo visual 3D OFICIAL: cel shading inspirado em The Legend of Zelda: The Wind Waker (G39)** — toon shading em bandas + outline.
- Autoloads com moderação (ADR-009): só SaveManager hoje. Comunicação local por sinais; referências diretas apenas locais e previsíveis.
- Nomes de actions do Input Map (G29 + D5/D6 — teclado, mouse e gamepad confirmados): `move_up/down/left/right` (WASD/setas/analógico), `attack` (LMB/RT), `block` (RMB/LT — bloqueio/parry), `dodge` (Shift/B), `lock_on` (Q/botão do meio/R3), `switch_target` (roda — direção O34), `target_next`/`target_prev` (RB/LB), `interact` (E/X), `open_inventory` (R/Y), `open_summary` (Tab/View), `~~open_map~~ removida (G47 — mapa no inventário)` (M/dpad↑ — minimapa alternável), `pause` (Esc/Start), `jump` (Espaço/A — pulo ainda não implementado). O `ui_cancel` (Esc/B) fica para cancelar menus.
- IDs estáveis para dados: `item_dry_leaf`, `weapon_iron_sword`, `enemy_...`, `kingdom_01_map`.

## 3. Arquitetura de combate (padrões obrigatórios)

### 3.1. Componentes

- `HealthComponent` (vida, dano, morte) e `PostureComponent` (postura, dano de postura, recuperação com atraso, quebra, reset) — agnósticos de dimensão, reutilizáveis entre Neko, inimigos e chefes.
- Hitbox/hurtbox como `Area3D` (`Hitbox3D`) com layers/masks dedicados (mesma numeração semântica do 2D: world/player_body/enemy_body/hurtboxes/hitboxes); hitbox desabilitada fora da janela ativa.
- `CombatResolver` centraliza a resolução de interações. A regra do parry perfeito existe **uma única vez**, no resolver.
- Personagens: `CharacterBody3D`; câmera: rig dedicado (`CameraRig3D`) com `SpringArm3D` para colisão; lock-on: `LockOnComponent` (adquirir/trocar/soltar); facing = -Z local (padrão Godot).

### 3.2. Ordem de resolução de um acerto (invariante do projeto)

1. Defensor morto → ignorar.
2. Defensor em i-frames (esquiva) → evadido, sem efeito.
3. Ataque dentro da janela de parry **perfeita** (início da janela) → parry perfeito: **zero dano de vida, zero custo de postura do defensor, dano de postura ao atacante**, reação de flinch no atacante.
4. Dentro da janela de parry normal → sem dano de vida, pequeno custo de postura.
5. Defensor bloqueando → sem dano de vida, pressão de postura no defensor; se postura exceder máximo → quebra.
6. Caso contrário → dano de vida + hit reaction.

### 3.3. Estados

- Neko (protótipo 3D): `IDLE, MOVING, ATTACKING, BLOCKING, PARRYING, DODGING, HIT, STAGGERED, DEAD` — FSM preservada da migração.
- Inimigo: `IDLE, CHASE, WINDUP, ATTACK, RECOVER, FLINCHED, STAGGERED, DEAD`.
- FSM explícita por entidade no protótipo (ADR-006); framework genérico só com necessidade real.
- A lógica determina validade de ações; animação apenas sinaliza eventos (TECHNICAL_DESIGN.md 7.3). Feedback visual nunca contradiz o resultado mecânico (PROJECT_RULES.md 6).
- Movimento: relativo à câmera, com aceleração; lock-on muda o facing para o alvo (strafe).

### 3.4. Telegraphs

- Todo ataque inimigo tem windup legível antes da janela ativa, legível a partir da câmera third-person e com lock-on ativo; recuperação punível; ataques não bloqueáveis (quando existirem) com telegraph distinto.

## 4. Valores de balanceamento

- Todos os valores provisórios vivem em `scripts/core/combat_defaults.gd` — nunca espalhar números por scripts. Tempos de combate preservados do protótipo 2D; movimento/câmera/lock-on 3D têm seção própria.
- Valores atuais são PROPOSED/provisórios (GAME_BALANCE.md 4 e 8); ajustar lá e documentar.

## 5. Visual e animação 3D

- Estilo visual 3D OFICIAL: cel shading WW (G39) — não presumir estilo; placeholders legíveis (primitivas) são a política atual (ART_BIBLE.md 6).
- Modelos reais usarão `Skeleton3D` + `AnimationPlayer`/`AnimationTree` com facing contínuo; no protótipo, feedback visual é procedural (arco de arma, flashes de material, Label3D de telegraph, barras billboard).
- Hitboxes acompanham a janela ativa da ação; dano só na janela ativa; sem hitbox genérica sempre ligada.
- Placeholders são provisórios e registrados (ART_BIBLE.md 6, ASSET_REGISTRY.md).

## 6. Ferramentas e pipelines (obrigatório consultar antes de produzir assets)

### 6.1. Ferramentas oficiais
- **Godot 4.7.2**: engine, integração, validação (import + suites de teste).
- **LibreSprite**: produção/edição de sprites 2D. Regras de integração em `docs/UI_UX.md` §12 (ex-SPRITE_INTEGRATION_SPEC): escala uniforme (0,5/0,25), filtro NEAREST, molduras e ícones como elementos independentes, número/texto sempre renderizado pela Godot (nunca na imagem).
- **Bfxr** (bfxr.net): SFX simples por síntese (pulo, coleta, feedbacks curtos). Exportar WAV, inspecionar (duração/mono), nomear em snake_case e colocar em `assets/audio/sfx/<categoria>/`.
- **Pixabay** e **FreeGameAssets**: bibliotecas de consulta/obtenção de áudio. **Registrar origem e condições de cada arquivo efetivamente usado** (D15: licença comercial não é requisito, mas proveniência é obrigatória).
- **Modelagem 3D**: **Blender CONFIRMED (PR19/Q23)** — scripts Python versionados em `tools/blender/` executados COM janela (o criador acompanha); pipeline documentado em `docs/asset_production/ASSET_PIPELINE.md` (Parte III). Blockbench (GPL-3.0) CONFIRMADO (17/11/2026) para texturização pixel/low-poly — fluxo em `docs/asset_production/ASSET_PIPELINE.md` (Parte IV); divisão: Blender forma, Blockbench pinta, Godot ilumina.
- **Yarn Spinner**: avaliação PENDENTE (não adotar, não instalar, não criar sistema paralelo até a decisão registrada). Sistema atual: `DialogueSequence`/`DialogueLine` (`.tres` em `data/dialogue/`) + `DialogueBox`. Requisitos visuais do diálogo (referência OoT Remake): nome do falante em bloco próprio no canto superior esquerdo, painel principal semitransparente com texto branco centralizado, Nunito Sans — não finalizar a composição sem o criador aprovar contra a referência.

### 6.2. Áudio
- `EventSfx` (`scripts/core/event_sfx.gd`) toca eventos one-shot: `game_start.mp3` (entrar no mundo via novo jogo OU continuar — nunca no menu), `game_over.mp3` (morte, junto à tela de Fim de Jogo), `chest_open.mp3` (baú). Tabela oficial em `docs/AUDIO_BIBLE.md`.
- Buses Master/Music/SFX/Ambience ainda não implementados (AK-080 pendente); não criar gerenciador paralelo.
- Identidade sonora do parry perfeito deve ser inconfundível (requisito confirmado).

### 6.3. Assets 3D e licenças
- Packs CC0 preservados em `docs/licenses/assets-3d-pack/` (licenças e readmes originais): **Kenney** Model Kit + Universal Animation Library (manequins com rig compartilhado — retargeting viável na engine), **Quaternius** Stylized Nature MegaKit Standard (68/116 modelos), **Nobiax** (arcos/rochas). Re-download: kenney.nl e quaternius.com.
- Antes de integrar qualquer asset: inspecionar, registrar proveniência/licença em THIRD_PARTY_LICENSES.md, classificar (selecionado/with-adaptations/referência/rejeitado), validar em cena antes de remover originais.
- Moeda oficial: **Crunchies** (D14 — Kibble é nomenclatura antiga). A chave de serialização histórica `"kibble"` permanece nos saves; NÃO renomear chaves de save sem migração documentada.

## 7. Dados e persistência

- Definições (itens, inimigos, ataques) em `Resource` com IDs estáveis; dados separados da lógica.
- Save local versionado, múltiplos slots, validação e migração; nunca descartar save corrompido silenciosamente; escrita atômica quando prático (TECHNICAL_DESIGN.md 13).

## 8. Testes

- **7 suítes documentadas em TEST_PLAN.md** (AK-197): unitários (`run_tests.gd` — postura/combate D1–D4/SaveManager), smoke_proto3d (fundação 3D + suíte L3), cutscene, flow, aceitação de Novo Jogo, headless do menu (0 SCRIPT ERROR) e live_validation (janela real, input injetado, 57 checks, screenshots). Todas usam `user://test_saves` — saves reais ficam intactos.
- Regras críticas testadas: ordem de resolução da seção 3.2, postura (quebra/recuperação/reset), dano único por ataque, i-frames, regra G3 em contexto 3D.
- Playtest manual para sensação de combate/câmera é irredutível.

## 9. Workflow

1. Antes de implementar: ler AGENTS.md → PROJECT_RULES.md → docs relevantes → código existente relacionado.
   **REGRA PERMANENTE (criador, 17/11/2026): toda instrução/direção do criador gera atualização
   documental NA MESMA rodada (DECISIONS/CHARACTERS/ITEMS/ART_BIBLE/etc. conforme o assunto) —
   nunca deixar docs desatualizados "para um lote futuro".**
2. Implementar de forma incremental e focada; validar com as três camadas de TEST_PLAN.md.
3. Atualizar documentação afetada + registro de decisões; CHANGELOG.md para mudanças relevantes.
4. Commits coerentes (feat/fix/refactor/perf/test/docs/art/audio/build); nunca push sem autorização.
5. **Pendências do criador**: consulte e mantenha `docs/PENDING_DECISIONS.md`
   (decisões PD-*, conteúdo DIA-* e a classificação dos parâmetros atuais);
   especificações vindas do criador (ex.: árvore de habilidades/lojas) nunca são
   preenchidas por conta própria.
6. **Backlog do site**: durante qualquer tarefa, observar e registrar oportunidades de
   melhoria para o site oficial em `docs/WEBSITE_FUTURE_IMPROVEMENTS.md` (estados e regras
   no próprio documento). Não interromper a tarefa atual para implementá-las; mencionar os
   itens novos no relatório. Não misturar com o backlog do jogo.

## 10. Definition of Done (padrão do projeto)

Uma funcionalidade está concluída quando: critérios de aceitação atendidos (SCOPE.md/GDD.md), testes passaram (executados de fato), sem regressão crítica conhecida, código revisado e legível, documentação atualizada e comportamento verificado em execução real. Existir código não significa concluído.
