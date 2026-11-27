# Gate do Protótipo de Combate 3D (Q24 — 12/11/2026)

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

## Resultado formal

- **STATUS FINAL: PASS 11/11 (21/11/2026) — os 3 casos MANUAL-PIVOT validados pelo criador no re-playtest ('pd10 certo': telegraph ✓, distinguibilidade ✓ — 'distinção de sons ok', feedback ✓). O gate está FECHADO com aprovação integral; os valores da Parte E (parry 3 / bloqueio 4 / janela 0,30 s) deixam de ser provisórios (D22 cumprida)**
- *Histórico: os casos 4, 6-percepção e 11 estiveram em MANUAL-PIVOT até o
  re-playtest de 21/11/2026.* **Gate FECHADO: PASS INTEGRAL** — a produção em
  escala de chefes/minibosses (Q18) está liberada.
