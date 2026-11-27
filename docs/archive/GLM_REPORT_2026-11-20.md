# GLM_REPORT_2026-11-20

> **Protocolo GLM** (4 sessões: A/B/C/D) — branch `glm/2026-11-20-fase1`
> **Este documento:** uma seção por sessão, conforme o prompt do protocolo.

---

# SESSÃO A — Baseline + conflitos documentais (Fases 0 e 1) — 21/11/2026

## Fase 0 — Baseline (bateria real, com tempos)

| Suíte | Comando | Resultado | Tempo |
|---|---|---|---|
| import | `--headless --path . --import` | rc=0, 0 erros | 3,0 s |
| run_tests | `--headless --script res://tests/run_tests.gd` | rc=0 — **3/3 suítes** | 0,3 s |
| smoke_proto3d | `--headless --script res://tests/smoke_proto3d.gd` | rc=0 — SMOKE OK | 14,7 s |
| smoke_cutscene3d | `--headless --script res://tests/smoke_cutscene3d.gd` | rc=0 — 8 atos | 4,6 s |
| smoke_flow3d | `--headless res://tests/smoke_flow3d.tscn` | rc=0 — SMOKE OK | 1,8 s |
| smoke_newgame_flow | `--headless res://tests/smoke_newgame_flow.tscn` | rc=0 — **ACEITAÇÃO OK (18/18)** | 15,5 s |
| headless menu | `--headless --quit-after 300` | rc=0 — 0 SCRIPT ERROR | 2,3 s |
| live_validation | janela real | **39 OK / 12 falha(s)** — todas de âncoras desalinhadas com o mundo G38 (baseline conhecido; re-ancoragem = Sessão C 2.7) | — |

**Observação de processo:** a primeira execução da bateria usou ordem de argumentos errada para as suítes `--script` (o caminho antes da flag) — 3 suítes travaram até o timeout; re-executadas com a ordem correta. Registrado como armadilha de shell, não como defeito do projeto.

## Fase 1 — Varredura de conflitos (itens 1–13 do prompt)

| # | arquivo:local | conflito | classe | ação |
|---|---|---|---|---|
| 1 | AUDIO_BIBLE §3 (chefes "vocais quando aprovado") × D17 | ambiguidade sem entrada em PENDING | B | sinalizado na tabela; **PD-39 criada** |
| 2 | ROADMAP Fase 8 "Revisão de localização" × D16/A4 | lançamento/tradução fora de escopo | A | riscado com SUPERSEDED |
| 2 | TECHNICAL_DESIGN 863 (Yarn "Localização ✓") | comparativo histórico | D | verificado — mantido (tabela histórica do PR20) |
| 2 | ITEMS 117 ("nome localizável") | campo sugere localização futura | D | mantido (estrutura de dados; não implica plano de localização) |
| 3 | SCOPE 36 "baseline proposta" × ADR-001 | status velho | A | "baseline CONFIRMED (ADR-001)" |
| 3 | SCOPE 558 "O26 em aberto; IA assistindo concept" × G39/P1 | estilo + pipeline velhos | A | sincronizado (G39; P1/Q20 deprecado) |
| 3 | SCOPE 562 "ADR-003 reavaliado" × Q19 | status velho | A | "CONFIRMED (Q19)"; gate = O24 |
| 3 | SCOPE 634 "validado em hardware real" × R8 | requisito (não alegação) | D | verificado — consistente |
| 4 | ARCHITECTURE_DECISIONS ADR-003/005/006/007/008/009 | corpos "Decisão proposta" com Status CONFIRMED | A | 5 corpos → "Decisão:" (ADR-003 já tinha nota Q19) |
| 5 | Lançamento/Steam/preço fora de banner | nenhum achado (lojas/preços = economia do jogo) | D | verificado — sem conflito |
| 6 | PRODUCT_DEFINITION §2/§9.1/§9.4/§10 × G39/P1/Q20 | estilo "em definição"; fluxo IA | A | 4 pontos sincronizados (G39; P1/Q20) |
| 6 | DECISIONS O26 "OPEN" × G39 | O26 encerrado | A | anotado na linha O26 |
| 6 | DECISIONS O32 "4 categorias" × D20 (três ramificações) | contagem velha | A | anotado na linha O32 |
| 7 | N32 × N13/CHARACTERS/NARRATIVE | causa da queda dos nove | A | "ATUALIZADO POR N32" em NARRATIVE §4 e CHARACTERS (sem reescrever narrativa); OPENING_CUTSCENE já riscado |
| 7 | objetivo de Ryco na abertura (N32) × NARRATIVE | mistério abandonado | A | já resolvido na v1.3 §0/PARTE VI (verificado) |
| 8 | PENDING PR19 "BLOQUEIA" × Q23 (CONFIRMED) | pendência resolvida ainda aberta | A | row → RESOLVIDA (desbloqueia a Vertical Slice) |
| 8 | ROADMAP 214 "decidida (PR19)" | checklist concluído | A | marcado no bloco reescrito |
| 8 | DIAGNOSTICO_VISUAL 67 (SKILL.md desatualizado) | já corrigido em 19/11 | D | verificado — SKILL.md sincronizado |
| 9 | SAVE_SCHEMA v3/payload v2/"kibble" × código `SAVE_VERSION = 4` + `crunchies` | doc × código | C | schema alinhado ao código (v4; crunchies; nota da remoção da chave histórica; migração v4 documentada) |
| 10 | ASSET_REGISTRY ~~riscados~~ soltos | verificado — as linhas removidas foram reorganizadas na varredura de 18/11 | D | verificado |
| 11 | Input Map × CONTROLS (jump/open_map/lock_on/target_next/open_summary/pause) | ação por ação | D | verificado — consistente |
| 12 | Contagens de testes (11/59/7/18) × execução real | TEST_PLAN atualizado (51 live; newgame 18/18 ✓; smoke 11 ✓ mantido) | A | TEST_PLAN corrigido |
| 13 | Consolidação classe B | bloqueios dispersos | B | seção "DECISÕES QUE BLOQUEIAM" no topo do PENDING_DECISIONS |
| novo | AUDIO_BIBLE × D17 | vocais de chefes | B | **PD-39 criada** |

**Item 7 extra:** PRODUCT_DEFINITION §6.3 — não localizou a frase "peso dos poderes" (a formulação lá difere); a causa da queda já está coberta pela anotação N32 em CHARACTERS/NARRATIVE. Verificado.

## Commits da sessão (no branch `glm/2026-11-20-fase1`)

1. `68500c4` — feat: 10 houses spread across the whole map (pedido do criador nesta mensagem)
2. `4b78990` — docs: GLM SESSÃO A — Fase 1 conflict sweep (todos os itens acima)
3. `5d00445` (antes) — handoff inicial

## Pendências ao criador (desta sessão)

- **PD-39** (nova): vocais de chefes × D17 — forma dos vocais (recomendação: não-verbais como SFX).
- **PD-35** re-encaminhada com a referência correta (a chave é consumida na porta 2?).
- Demais perguntas já registradas: PD-02 (specs de polimento virão — mantido), PD-06 (polimento final), PD-31 (retrato à mão em produção), PD-33/34 resolvidas nesta rodada, PD-36/37/38 (provisórios novos).

## Bateria final da sessão
Idêntica à Fase 0 (nenhum código de jogo alterado — apenas docs): **todas as suítes verdes**; live 39/51 (âncoras — Sessão C).

---
