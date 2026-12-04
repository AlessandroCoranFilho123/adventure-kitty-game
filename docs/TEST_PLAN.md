# Adventure Kitty — Test Plan

> **Projeto:** Adventure Kitty
> **Documento:** Test Plan
> **Versão:** 1.1
> **Última atualização:** 04/12/2026 (gate de combate incorporado como §4.1 — Fusão 4 do plano de docs; ex-COMBAT_GATE.md na tag `docs-pre-cleanup` e no git log)
> **Status:** Estratégia definida + casos em expansão
> **Referências:** PROJECT_RULES.md, TECHNICAL_DESIGN.md, GDD.md, SCOPE.md

---

# 1. Objetivo

Este documento define a estratégia de testes de Adventure Kitty. Toda alteração relevante deve ser testada; nunca afirmar que um teste passou sem tê-lo executado.

# 2. Estratégia de ferramentas

**Status: CONFIRMED — baseline para o protótipo**

- Harness de testes nativo: script GDScript executado pela Godot em modo headless (`tests/run_tests.gd`), sem dependências externas.
- Motivo: orçamento R$ 0,00 e regra de evitar dependências sem avaliação de manutenção (PROJECT_RULES.md 10).
- Frameworks externos (GUT, gdUnit4) podem ser avaliados no futuro, mas não são dependências do projeto atual.

## 2.1. Camadas de validação — suítes automatizadas (AK-197) + playtest manual

**Lista única consolidada (15/11/2026 — antes havia duas listas divergentes neste
documento).** Execução a partir do diretório do projeto; Godot 4.7.2:

1. **Import/parsing:** `godot --headless --path . --import` — projeto importa sem erros.
2. **Testes unitários:** `godot --headless --path . --script res://tests/run_tests.gd` — postura, regras de combate (D1–D4) e SaveManager (escrita atômica/corrupção).
3. **Smoke 3D:** `godot --headless --path . --script res://tests/smoke_proto3d.gd` — fundação 3D (11 verificações): movimento relativo à câmera, câmera, lock-on, detecção espacial, regra G3, esquiva (G19), cadeia IA e suíte L3 (AK-002..004/008/009/120, D1/D3/D4).
4. **Cutscene 3D:** `godot --headless --path . --script res://tests/smoke_cutscene3d.gd` — os 8 atos sem erros de runtime.
5. **Fluxo:** `godot --headless --path . res://tests/smoke_flow3d.tscn` — menu, saves v2, casa/diálogo, morte de inimigo, inventário, O5.
6. **Aceitação do Novo Jogo:** `godot --headless --path . res://tests/smoke_newgame_flow.tscn` — menu → slots (abrir/voltar) → cutscene → casa (diálogo oficial) → controle na casa → porta → fase de abertura de Kirigakure (sem monstros/espada) → baú da Espada Comum → banner + tutorial carrossel → dica do banco → banco (sentar, menu, árvore, minimapa desbloqueado, sair) → **correr (G47: Control+W ativa e para ao soltar)** → **santuário (G38: entrada fecha, 3 inimigos → Chave → porta 2 → miniboss → Chave Especial → porta do boss)** → reinício ao menu → Continuar restaura → Descansar cura e salva.
7. **Menu headless:** `godot --headless --path . --quit-after 300` — verificar AUSÊNCIA de `SCRIPT ERROR` no log.
8. **Validação ao vivo:** `godot --path . res://tests/live_validation.tscn` — janela real, input injetado, **57 verificações — 57/57 OK (21/11/2026)**: Sessão C 2.7 re-ancorou a live ao mundo G38 (gate baú→tutorial antes das seções de combate/UI, movimento em terreno livre, baú 9c com baú de teste dedicado) e a G43 removeu os 2 checks do fluxo Resumo-sobre-a-pausa (AK-205 superado — o botão "Resumo" saiu da pausa) + re-ancorou o check AK-204 à aba Vídeo das novas Configurações + screenshots em `build/captures/live/`.
8.5. **Input replay (G57):** `godot --headless --path . --script res://tests/replay/replay_runner.gd -- res://tests/replays/<replay>.json` — regressão de combate em FRAMES EXATOS de física: reproduz sequências de input gravadas (JSON) e valida o estado do combate contra expectativas (G3 via input real — parry perfeito não acumula postura/não causa dano e reduz 20 do inimigo com FLINCHED; parry imperfeito custa 3.0 sem interromper). Determinístico verificado (traces idênticos entre runs). Replays: `parry_perfeito_basico`, `parry_imperfeito_bloqueio`, `esquiva_iframes` (G19), `bloqueio_puro` (custo 4.0) e `quebra_postura_3_parrys` (valida §C-25/PD-15 — quebra no 3º parry); gravar com `tests/replays/calibracao_ia.json` (--trace) para calibrar frames se ENEMY_WINDUP/ENEMY_SPEED mudarem; o CSV (`--trace=`) também serve de telemetria de combate. `AK_DEBUG=1` (janela real) liga o overlay de debug (estado/postura/vida/janela do parry por frame — scripts/prototype3d/combat_debug_hud.gd).
9. **Playtest manual:** sensação de combate, leitura visual e áudio — não substituível por automação.

As suítes usam `user://test_saves` (`SaveManager.save_dir` injetável) — o save real fica intacto.

# 3. Casos críticos

## 3.1. Movimento

- Movimento funciona de forma relativa à câmera (3D).
- Diagonal normalizada (velocidade diagonal ≤ velocidade cardinal).
- Colisões impedem atravessar paredes.
- Posição permanece válida após colisões contínuas.
- Movimento cessa corretamente quando a entrada cessa.

## 3.2. Combate

- Ataques disparam o comportamento correto e aplicam dano apenas na janela ativa.
- Um ataque não aplica dano múltiplas vezes no mesmo alvo.
- Hitboxes correspondem ao comportamento visual.
- Janela de parry respeitada; janela perfeita distinguível da normal.
- Parry perfeito: sem dano de vida, sem custo de postura de Neko, dano de postura ao inimigo.
- Parry normal: sem dano de vida, pequeno custo de postura.
- Bloqueio: sem dano de vida, pressão de postura transferida.
- Esquiva: i-frames apenas no intervalo definido; fora dele, dano normal.
- Quebra de postura dispara stagger e recupera corretamente.

## 3.3. IA de inimigos

- Detecção funciona no alcance definido.
- Transições de estado válidas apenas.
- Inimigo não ataca de estados inválidos.
- Inimigo pode ser interrompido (parry perfeito → flinch).
- Recompensa de morte concedida exatamente uma vez.

## 3.4. Inventário e economia (fases futuras)

- Adição, remoção e empilhamento corretos.
- Quantidades com tratamento seguro.
- Crunchies concedido/deduzido corretamente.
- Compra sem fundos tratada; venda respeita permissão por item.
- Recompensas duplicadas prevenidas.

## 3.5. Salvamento (fases futuras)

- Save criado e recarregado com posição, inventário, progresso de reinos, chefes e missões preservados.
- Arquivos corrompidos tratados sem descartar silenciosamente dados.
- Versão de save validada; migração definida quando houver mudança de schema.

## 3.6. Regressão

- Mudanças em postura/parry devem reexecutar os testes de combate completos.
- Mudanças em economia devem reexecutar testes de inventário/loja.

# 4. Playtest do protótipo

**Status: CONFIRMED — critérios manuais**

Checklist manual do protótipo técnico (SCOPE.md 4.4) — **caixas manuais permanecem NÃO
marcadas** (o playtest do criador é irredutível); ao lado de cada item, a classificação
formal do gate (§4.1, ex-COMBAT_GATE.md) (Q24 — **PASS INTEGRAL 11/11 desde 21/11/2026**; os checks abaixo são de REGRESSÃO)
playtest do criador):

- [ ] Neko se movimenta corretamente de forma relativa à câmera (3D). *(COMBAT_GATE caso 1 — PASS)*
- [ ] Câmera mantém enquadramento adequado. *(COMBAT_GATE caso 2 — PASS)*
- [ ] Ataques atingem somente com hitbox ativa. *(COMBAT_GATE caso 3 — PASS)*
- [ ] Inimigo apresenta telegraph compreensível. *(COMBAT_GATE caso 4 — **validado pelo criador 21/11**)*
- [ ] Bloqueio funciona consistentemente. *(COMBAT_GATE caso 5 — PASS)*
- [ ] Parry e parry perfeito são distinguíveis (visual e sonoro). *(COMBAT_GATE caso 6 — PASS na mecânica; MANUAL na percepção)*
- [ ] Parry perfeito não consome postura de Neko. *(COMBAT_GATE caso 7 — PASS)*
- [ ] Parry perfeito reduz postura do inimigo. *(COMBAT_GATE caso 8 — PASS)*
- [ ] Esquiva evita ataques durante i-frames. *(COMBAT_GATE caso 9 — PASS)*
- [ ] Quebra de postura testável nos dois lados. *(COMBAT_GATE caso 10 — PASS)*
- [ ] Feedback de combate suficiente para entender cada ação. *(COMBAT_GATE caso 11 — **validado pelo criador 21/11**)*
- [ ] Sem erros críticos que impeçam o teste. *(critério geral — fora da tabela do gate)*

**Estado do gate (21/11/2026): PASS INTEGRAL 11/11** — re-playtest aprovado pelo criador ('pd10 certo')
ajustados pela Parte E pendente (PD-10).

> **DIVERGÊNCIA REGISTRADA (Fusão 4, 04/12/2026 — aguardando decisão do criador, não resolvida):**
> este parágrafo diz "Parte E **pendente** (PD-10)" enquanto o "Resultado formal" do gate
> (§4.1 abaixo) diz "os valores da Parte E **deixam de ser provisórios** (D22 cumprida)".
> DECISIONS.md (D22/Q24/PD-10 RESOLVIDA e G61) registra o gate como PASS INTEGRAL fechado;
> os dois trechos foram preservados como estavam — o criador decide o texto definitivo.

## 4.1. Gate do Protótipo de Combate 3D (ex-COMBAT_GATE.md — Q24, 12/11/2026; incorporado na Fusão 4, 04/12/2026)

> **Base:** TEST_PLAN §4 (checklist manual do SCOPE 4.4) + fixes do lote L3
> **Método:** cada caso classificado como PASS (com evidência de execução
> automatizada), FAIL, BLOCKED ou NOT APPLICABLE — nada marcado PASS sem
> evidência. Casos de **percepção/sensação** exigem playtest manual do criador.

> **Base:** TEST_PLAN §4 (checklist manual do SCOPE 4.4) + fixes do lote L3
> **Método:** cada caso classificado como PASS (com evidência de execução
> automatizada), FAIL, BLOCKED ou NOT APPLICABLE — nada marcado PASS sem
> evidência. Casos de **percepção/sensação** exigem playtest manual do criador.

| # | Caso (TEST_PLAN §4) | Classificação | Evidência |
|---|---|---|---|
| 1 | Movimento relativo à câmera (3D) | **PASS** | live_validation "movimento WASD desloca Neko" (1,66 m) + smoke_proto3d |
| 2 | Câmera mantém enquadramento | **PASS** | live "mouse gira a câmera" + lock-on enquadrado (foto `12_lockon.png`) |
| 3 | Ataques somente com hitbox ativa | **PASS** | suíte L3 AK-003 (hitbox encerrada ao levar dano; fantasma eliminado) + live "ataque acerta" |
| 4 | Telegraph compreensível | **PASS (validado pelo criador 21/11)** | windup 2 fases + "!" + direção travada implementados; **legibilidade é sensação** — aguarda playtest |
| 5 | Bloqueio funciona consistentemente | **PASS** | live check 10 (BLOCKING via RT/LT) + smoke D3 (cooldown Q1) |
| 6 | Parry × parry perfeito distinguíveis (visual/sonoro) | **PASS (mecânica + percepção validada pelo criador 21/11)** | outcomes distintos + SFX distintos (`parry.wav`/`perfect_parry.wav`) verificados em suíte; a **distinguibilidade perceptual** aguarda playtest |
| 7 | Parry perfeito não consome postura de Neko | **PASS** | `test_posture`/`test_combat_rules` (G3) + live |
| 8 | Parry perfeito reduz postura do inimigo | **PASS** | suíte L3 AK-002 (ciclos de quebra → STAGGERED → reset → 2º ciclo) |
| 9 | Esquiva evita ataques durante i-frames | **PASS** | live check 11 (EVADED) + smoke G19 |
| 10 | Quebra de postura testável nos dois lados | **PASS** | `test_posture` (quebra/reset) + suíte L3 (inimigo) + player STAGGERED implementado |
| 11 | Feedback de combate suficiente | **PASS (validado pelo criador 21/11)** | feedbacks implementados (flashes, FX, mensagens, hitstop futuro AK-172); **suficiência = playtest** |

### Resultado formal

- **STATUS FINAL: PASS 11/11 (21/11/2026) — os 3 casos MANUAL-PIVOT validados pelo criador no re-playtest ('pd10 certo': telegraph ✓, distinguibilidade ✓ — 'distinção de sons ok', feedback ✓). O gate está FECHADO com aprovação integral; os valores da Parte E (parry 3 / bloqueio 4 / janela 0,30 s) deixam de ser provisórios (D22 cumprida)**
- *Histórico: os casos 4, 6-percepção e 11 estiveram em MANUAL-PIVOT até o
  re-playtest de 21/11/2026.* **Gate FECHADO: PASS INTEGRAL** — a produção em
  escala de chefes/minibosses (Q18) está liberada.

# 5. Processo

1. Antes de finalizar uma alteração: executar as suítes aplicáveis da seção 2.1 e registrar resultado.
2. Falhas conhecidas não podem ser ocultadas nem ter testes removidos para passar.
3. Tarefas só são concluídas sem falhas críticas não resolvidas (PROJECT_RULES.md 14).
4. Registrar em ASSET_REGISTRY.md/CHANGELOG.md quando testes não puderem ser executados e o risco remanescente.

*(O apêndice "Suítes automatizadas" e a antiga seção 6 "Cobertura atual" foram
consolidados na lista única da seção 2.1 em 15/11/2026; o feedback de playtest de
04/11/2026 permanece registrado no CHANGELOG. O smoke 2D e o smoke da vila foram
aposentados com a migração 3D.)*
