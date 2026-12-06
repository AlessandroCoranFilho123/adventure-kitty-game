# Adventure Kitty — Game Balance

> **Projeto:** Adventure Kitty
> **Documento:** Game Balance
> **Versão:** 1.2
> **Última atualização:** 15/11/2026
> **Status:** Restrições confirmadas + valores indefinidos
> **Referências:** GDD.md, ENEMIES_AND_BOSSES.md, DECISIONS.md (D1–D13)

---

# 1. Objetivo

Este documento centraliza as regras de balanceamento de Adventure Kitty. Valores numéricos definitivos não foram aprovados: este documento registra as restrições confirmadas, as variáveis a balancear e os valores provisórios do protótipo técnico.

# 2. Regras de balanceamento confirmadas

**Status: CONFIRMED**

| Regra | Definição |
|---|---|
| Parry perfeito | Não consome a postura de Neko; **não causa dano à vida de Neko**; reduz a postura do inimigo |
| Parry imperfeito | Consome **6** pontos de postura de Neko |
| Bloqueio mantido | Consome **6** pontos de postura de Neko; mecânica distinta do parry perfeito |
| Golpes diretos em Neko | Causam **exclusivamente dano de vida**; **não aumentam a postura de Neko** (D1) — a postura de Neko só sobe por bloqueio (6) e parry imperfeito (6). O dano de postura a **inimigos** é regra distinta, com valores próprios (§4, PROPOSTO) |
| Ataques não parryáveis, mas bloqueáveis | Executam o **bloqueio normal** (4 de postura — P2/G48); parry perfeito indisponível contra eles; bloqueio bem-sucedido impede dano de vida; sem defesa, causam dano normalmente (D2). `blockable` e `parryable` são **propriedades independentes**; ataques não bloqueáveis são categoria distinta |
| Reabertura da janela de parry | **Cooldown entre tentativas**, sem custo adicional de postura; o bloqueio normal permanece disponível durante o cooldown; manter a defesa pressionada **não** reinicia a janela automaticamente ao fim do cooldown (D3). Duração: **0,5 s contados do início da tentativa (Q1 — complementa D3)**; nova tentativa exige soltar e reapertar; ajuste fino por playtest (PD-07/PD-10) |
| Dano no stagger | **Somente inimigos** recebem **×1,5** de dano durante stagger; Neko em stagger recebe dano normal, sem multiplicador, e continua vulnerável durante a recuperação (D4) |
| Vida de Neko | Em **corações**: inicial 5 corações (10 meios-corações); máxima **20 corações** (40 meios) — O5 |
| Melhorias de vida | Itens permanentes de **+1 coração** obtidos de minibosses em áreas específicas (reinos 1–5: dois minibosses por reino; reinos 6–10: um por reino; 15 corações ao chegar ao 5º reino, 20 no final) — referência: sistema de Sekiro, com item concedendo um coração completo |
| Dano inicial | Espada inicial de Neko causa **10** de dano; inimigos fracos das áreas iniciais possuem **30 HP** — O5 |
| Postura de Neko | Máxima fixa em **60** durante todo o jogo; sem progressão de postura; **sem atributo de defesa separado e sem sistema de armaduras** — a sobrevivência depende de vida, postura, parry e bloqueio (O5) |
| Dano residual em bloqueios | **0% global (Q2)** — `chip_damage_ratio` por ataque (padrão 0, propriedade INDEPENDENTE do custo de postura de bloqueio) para pesados específicos; protótipo: não usado |
| Postura | Mecânica central do combate, presente em Neko e inimigos; defesa passiva não pode ser a estratégia dominante |
| Perda de Crunchies ao morrer | Exatamente **5%** do Crunchies total carregado (G23); somente Crunchies é perdido — reafirmado por D13 (a penalidade se aplica mesmo com a janela sem foco) |
| Penalidade de morte | Afeta apenas Crunchies; nunca armas, equipamentos, melhorias permanentes ou sachês |
| Chefes opcionais | Concedem melhorias permanentes de **vida** (corações); sem atributo de defesa (O5) |
| Campanha sem opcionais | Deve permanecer concluível sem os chefes opcionais |
| Dificuldade | Única; recompensa aprendizado, observação, domínio do combate e exploração |
| Checkpoints | Frequentes; reduzem frustração sem eliminar o valor de sobreviver aos encontros |
| Mapas | Compráveis; a ausência de mapa não pode impedir a progressão obrigatória |
| Cura — **Pílula Curativa** (G18/Q5) | Item principal com **4 cargas fixas**; cada carga cura **~40% da vida máxima**; cargas restauradas nos pontos de descanso; uso em combate com vulnerabilidade; obtido no reino 1, no tutorial, via Sabu; ícone: pílula de medicamento (asset a produzir) |
| Esquiva/dash | **Shift**; direção relativa à câmera; janela de i-frames curta e independente da duração; **sem custo de postura e sem stamina**; repetição limitada (G19) — valores provisórios |
| Recuperação de postura | Automática fora de combate; **segurar defesa também recupera**; ao derrotar inimigo, dano acumulado reduzido em **50%** (G16) |
| Quebra de postura de Neko | Cair de joelhos, vulnerável; levantamento acelerável por botão ou automático (G17) |
| Crunchies | **Crunchies = XP × 2** para toda fonte de recompensa (G23) |

Não confundir dificuldade única com dificuldade excessiva.

# 3. Variáveis a balancear

O projeto deve documentar e testar:

**Combate**
- Vida e dano de Neko (a postura é fixa — O5; não existe atributo de defesa).
- Vida, dano e postura dos inimigos e chefes.
- Dano de postura de ataques, parrys e parrys perfeitos.
- Recuperação de postura (jogador e inimigos) e **redução de 50% do acumulado por abate**.
- Duração de janelas: parry, parry perfeito, esquiva, i-frames; **cooldown de reabertura da janela de parry (definido em Q1 — 0,5 s do início da tentativa)**.
- **Esquiva: duração, distância, velocidade e cooldown** (provisórios — G19).
- Duração de ataques (startup, active, recovery).
- Knockback e stun.
- Ataques não bloqueáveis e não parryáveis.
- Dano residual em bloqueios imperfeitos: **definido (Q2): 0% global; `chip_damage_ratio` opcional por ataque**.
- Cura: cargas e vida restaurada: **definido (Q5/G18): Pílula Curativa, 4 cargas, ~40% da vida máxima**.

**Progressão**
- XP por fonte (inimigos, chefes, desafios, segredos): inimigo fraco **10 XP — valor atual de referência (Q8, faixa adotada 8–15)**; fórmula de nível e custos de habilidade — **aguardando a especificação do criador (árvore de habilidades, custos, ordem de desbloqueio, lojas)**.
- Crunchies recebido = XP × 2 (exato — G23).

**Economia**
- Recompensas de Crunchies por fonte (vegetação, puzzles, baús, missões).
- Preços de lojas: itens, equipamentos, mapas *(a vida máxima só aumenta por minibosses — G13; catálogo das lojas aguarda a spec do criador — PENDING_DECISIONS.md §6)*.
- Preço de venda de itens (ex.: folha seca).
- Custo de morte (percentual de Crunchies).
- Ritmo de acúmulo versus progressão de preços.

**Progressão**
- Ganhos de vida (corações) por melhorias permanentes e minibosses/chefes opcionais.
- Impacto das melhorias opcionais sobre a dificuldade do restante da campanha.

Nenhum valor definitivo deve ser atribuído sem testes.

# 4. Valores provisórios do protótipo técnico

**Status: PROPOSED — implementação provisória, não balanceamento final**

Os valores abaixo existem apenas para tornar o protótipo jogável e testável. Estão centralizados em `scripts/core/combat_defaults.gd` e são fáceis de ajustar.

| Parâmetro | Valor atual | Observação |
|---|---|---|
| Vida de Neko | 10 meios-corações (5 corações) | **Alinhado ao O5**; máxima 40 meios (20 corações) via minibosses |
| Postura de Neko | 60 | **Alinhado ao O5** (fixa); recuperação contínua fora de pressão |
| Vida do inimigo de teste | 30 | **Alinhado ao O5** (inimigo fraco inicial) |
| Postura do inimigo de teste | **40** (era 80) | Q4: inimigo fraco 30–40 para o parry perfeito (20) quebrar em 2; postura alta só em elites/chefes. **Valor atual de referência (adotado 12/11/2026); alterável somente por decisão do criador** |
| Dano do ataque básico | 10 | Espada — **confirmado (O5)** |
| Dano de postura do ataque | 10 | PROPOSTO — aplica-se à postura de **inimigos** (D1: golpes diretos em Neko não geram postura; AK-001: regra ainda não implementada) |
| Dano do ataque inimigo | 4 meios-corações (2 corações) | PROPOSTO — O5 não define dano dos ataques inimigos |
| Dano de postura do ataque inimigo | 15 | **Sem efeito** em Neko: golpe direto não gera postura (D1) e bloqueio consome custo fixo (O5/D2; padrão provisório 4 — Parte E); valor **removido do código** (10/11/2026 — o ataque inimigo carrega posture_damage 0), mantido aqui apenas como referência histórica |
| Bloqueio | Zera dano de vida; transfere pressão de postura; **custo 4 de postura por golpe** | Era 6 (O5) — rebaixado na Parte E (caso 11 do gate, R2/D22) |
| Parry (janela normal) | 0,30 s; **custo 3 de postura por golpe**; a janela cumpre a duração completa mesmo com o botão solto | Ampliado após playtest 04/11/2026; custo era 6 (O5) e a soltura encerrava a defesa — ajustes da Parte E (casos 6/11 do gate, R2/D22) |
| Parry perfeito (janela) | 0,15 s iniciais da janela de parry | Ampliado após playtest; postura de Neko intacta; dano de postura ao inimigo |
| Cooldown da janela de parry | 0,5 s **do início da tentativa** | Q1 — **complementa D3** (não substitui): soltar antes do fim da janela não reinicia; nova tentativa exige soltar e reapertar. **Valor adotado (Q1); playtest só para AJUSTE** — critérios (PD-07): (a) taxa de parries perfeitos por encontro com e sem cooldown; (b) percepção de punição do spam; (c) legibilidade do bloqueio normal durante o cooldown |
| Esquiva | 0,30 s, i-frames 0,18 s | Distância: equivalente 3D pendente de medição (a referência ~90 px era unidade 2D) |
| Windup do inimigo | 0,75 s, 2 fases + "!" + direção travada cedo | Antecipação legível (feedback de playtest) |
| Quebra de postura | Stagger 1,0 s (Neko) / 2,0 s (inimigo); dano recebido ×1,5 durante stagger **somente para inimigos — D4; Neko recebe dano normal** | Durações e multiplicador seguem parâmetros de balanceamento |
| Recuperação de postura | Após **1,6 s** sem dano de postura | G64 (06/12/2026): 0,8 → 1,6 s para preservar Q4 (2 parries perfeitos quebram 40) |

**Revisão 04/11/2026 (playtest do criador):** janelas de parry ampliadas (0,30/0,15), windup do inimigo mais longo e antecipável (2 fases de animação + indicador "!" + direção travada nos primeiros 40%), quebra de postura mais longa e punitiva (dano ×1,5 durante stagger; reset do inimigo para 35%), recuperação de postura mais rápida (0,8 s). Todos os valores seguem PROPOSED até nova rodada de playtest.

**Revisão 06/12/2026 (PD-15/G64 — decisão do criador):** atraso de recuperação de postura **0,8 → 1,6 s**; taxa de recuperação mantida em 12/s. Com ciclo de ~1,5 s entre impactos, o 2º parry perfeito chega antes do início da recuperação — a quebra de 40 de postura ocorre no **2º parry perfeito consecutivo**, preservando Q4. Implementado em `CombatDefaults.POSTURE_RECOVERY_DELAY` (constante compartilhada jogador/inimigo); replay `quebra_postura_2_parrys.json` regravado e verde. Nota: o atraso vale também para o jogador (constante única).

**Revisão 14/11/2026 (Parte E — casos 6 e 11 do COMBAT_GATE reprovados no playtest, R2/D22):** (1) a janela de parry sobrevive à soltura do botão — um toque defende os 0,30 s completos (antes, soltar encerrava a defesa e o golpe seguinte era dano total; medido em `tests/measure_defense_sweep.gd`); (2) custos defensivos padrão rebaixados: parry imperfeito 6→3, bloqueio 6→4 (canon O5/Q3 de 6/6 registrado em §7 com nota de divergência). **VALIDADOS no re-playtest do gate (21/11/2026 — PD-10: "pd10 certo"; gate PASS 11/11). Deixam de ser provisórios.**

**Revisão 16/11/2026 (G38 — Kirigakure com 7 baús e minibosses):**

| Parâmetro | Valor atual | Observação |
|---|---|---|
| Vida do miniboss | 90 | 3× o inimigo comum (30). Constante `MINIBOSS_HEALTH` (combat_defaults) |
| Escala visual do miniboss | 1,35× | `MINIBOSS_SCALE` |
| Dano do ataque do miniboss | dano inimigo ×1,5 (6 meios-corações) | `MINIBOSS_DAMAGE_MULTIPLIER` sobre `ENEMY_ATTACK_DAMAGE` (4). Ataques próprios: **PD-33 RESOLVIDO (21/11) — em Kirigakure é um inimigo comum reforçado, EXCEÇÃO formal à Q18 (G61); ataques próprios ficam para os reinos futuros** |
| Recompensas dos baús (G38) | 5 / 10 / 15 / 50 Crunchies; Espada Comum; 1 Chave; 1 Chave Especial | Dados de cena (.tscn), fonte: `kirigakure_environment.tscn`. Crunchies entram DIRETO na moeda (Q7) |
| Corrida (G37) | multiplicador 1,45×; limiar de segurar 0,25 s | Registrado em §9/CONTROLS — repetido aqui por completude da revisão |

Esses valores devem ser ajustados por playtest. O objetivo do protótipo é validar a sensação do combate, não o balanceamento final.

# 5. Diretrizes de balanceamento

**Status: CONFIRMED — princípios**

- Combate justo e legível; ataques com telegraphs compreensíveis.
- Recompensa por habilidade: parrys perfeitos devem valer a pena.
- Progressão perceptível sem grind obrigatório.
- Economia equilibrada: Crunchies obtido por exploração e combate deve ser suficiente sem repetição artificial.
- A campanha deve ser concluível por jogadores que ignoram conteúdo opcional.
- Balanceamento construído para a dificuldade única.

# 5b. Valores implementados na FASE 3 (P4/G48 — 21/11/2026)

Registrados a pedido do criador (P4): a Fase 3 implementou sistemas sem ID de decisão — os valores abaixo são PROVISÓRIOS (PR10) centralizados em `combat_defaults.gd`:

| Sistema | Valor no código | Conforme spec? |
|---|---|---|
| Tabela de XP/níveis (3.6) | `PROGRESSION_XP_TABLE = [100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700]` (níveis 2–10) | **LIGADA (06/12/2026 — G65)** — `add_xp()` aplica a tabela a cada ganho de XP: sobe o nível (1 ponto de habilidade por nível, G22) e emite `level_gained` (o indicador de nível da HUD reage; o som de level-up usa o baú). Saves antigos são promovidos ao derivado do XP ao carregar (diferença vira pontos; nível nunca é rebaixado). Acima do nível 10 (tabela esgotada) não há progressão. **A tabela segue PROVISÓRIA** até O32/PD-40 — não balancear sobre ela (PD-53) |
| XP por inimigo fraco (Q8) | `ENEMY_XP = 10` | ✓ Q8 (faixa 8–15) |
| Crunchies (G23) | `XP × 2` automático | ✓ G23 |
| Cura (Q5) | `CURE_HEAL_FRACTION = 0.4` (~40% da vida máxima); 4 cargas iniciais (G38); uso trava ações 1,0 s | ✓ Q5 (~40%) |
| Ataque carregado (Q10) | `CHARGE_THRESHOLD = 0.7` s; `CHARGED_DAMAGE_MULT = 2.0`; `CHARGED_POSTURE_MULT = 1.5` | ✓ Q10 (~0,7 s; 2×/1,5×) |
| Arco (G20) | `BOW_DAMAGE_RATIO = 0.5`; `BOW_POSTURE_RATIO = 0.5`; `BOW_RELOAD = 5.0` | **NOVO** — G20 não definiu números (PROVISÓRIO) |
| Pulo (G32) | `JUMP_SPEED = 6.6` | **NOVO** — sem número em decisão (PROVISÓRIO) |
| Corrida (G47) | `RUN_SPEED_MULTIPLIER = 1.45`; `RUN_STICK_THRESHOLD = 0.95` | PROVISÓRIO (G37) |
| Hit-stop ao acertar (06/12/2026) | `HIT_FREEZE_DURATION = 0.12` (IA/timers param; knockback continua integrando); `HIT_WHITE_FLASH_HOLD = 0.05` (~3 frames de branco puro) | **NOVO (G65)** — spec do criador, sem valores anteriores (PROVISÓRIO) |

**Resposta P4:** carregado, cura e pulo **batem** com Q10/Q5; o arco e o pulo são novos números sem origem em decisão (PROVISÓRIO PR10); a tabela de XP está LIGADA desde 06/12/2026 (G65), mas permanece PROVISÓRIA até O32/PD-40.

# 6. Processo

1. Alterar valores apenas em `combat_defaults.gd` / Resources de dados.
2. Registrar alterações relevantes neste documento.
3. Validar por playtest e pelos testes automatizados aplicáveis.
4. Não considerar um valor definitivo sem sessão de testes documentada.

# 7. Valores confirmados pelo autor (O5 — 06/11/2026)

**Status: CONFIRMED — canon; divergem dos provisórios do protótipo**

| Parâmetro | Valor confirmado |
|---|---|
| Vida inicial de Neko | 5 corações (10 meios-corações) |
| Vida máxima de Neko | 20 corações (40 meios-corações) |
| Melhorias de vida | Itens de +1 coração completo, de minibosses (reinos 1–5: dois por reino; reinos 6–10: um por reino) |
| Postura máxima de Neko | 60, fixa durante todo o jogo |
| Parry imperfeito | Consome **3** de postura *(P2/G48 — canon definitivo, substitui os 6 de O5)* |
| Bloqueio mantido | Consome **4** de postura *(P2/G48 — canon definitivo, substitui os 6 de O5)* |
| Parry perfeito | Sem custo de postura e sem dano de vida |
| Dano da espada inicial | 10 |
| HP de inimigos fracos iniciais | 30 |

**Alinhamento (06/11/2026):** o protótipo 3D foi alinhado aos valores confirmados — corações (10 meios iniciais/40 máximos, HUD em corações), postura 60 fixa, parry imperfeito e bloqueio 6, espada 10, inimigo fraco 30 HP, XP direto (+500 EXP flutuante, valor PROPOSTO à época; referência atual: 10 XP — Q8). Permanecem provisórios: postura do inimigo (**40 — valor atual de referência desde Q4, 12/11/2026**; era 80), dano do ataque inimigo (4 meios — PROPOSTO), dano de postura do parry perfeito (20) e fórmulas de XP (O32).

**CANON DEFINITIVO (P2/G48 — 22/11/2026, re-playtest aprovado 'pd10 certo'):** os custos **3 (parry imperfeito) e 4 (bloqueio)** e a janela de 0,30 s substituem os 6/6 de O5/Q3 em TODO o canon (GDD/G13/G16/D1 atualizados na G48). O mecanismo de O5/Q3 (custo fixo por ataque, independente do ataque, com override em `AttackData`) permanece.

**Dano residual em bloqueios imperfeitos: definido (Q2, 12/11/2026) — 0% global** — campo opcional `chip_damage_ratio` em `AttackData` (padrão 0) para ataques pesados específicos; propriedade independente do custo de postura de bloqueio. Nenhuma porcentagem global é aplicada.

# 8. Em aberto

**Status: OPEN**

- Fórmula de XP, níveis, custos e quantidade de habilidades (O32).
- Valores definitivos de todas as variáveis da seção 3.
- Quantidade de cargas da cura e vida restaurada: **Definido (Q5): Pílula Curativa, 4 cargas, ~40% da vida máxima.**
- Duração do cooldown de reabertura da janela de parry e semântica de nova tentativa: **Definido (Q1): 0,5 s do início da tentativa; ajuste fino por playtest (PD-07).**
- Recompensas numéricas dos chefes opcionais.
- Diferenças numéricas entre armas (espada agora; machado futuro).

**Estimativa de quebra da postura do inimigo com os valores atuais do protótipo (atualizado em 06/12/2026 — PD-15/G64; antes: 15/11/2026 — C-25; leitura de `combat_defaults.gd`/`enemy_3d.gd`, não é playtest):** postura do inimigo 40; parry perfeito causa 20 de dano de postura; recuperação do inimigo = 12/s após **1,6 s** sem dano (D3/Q1; era 0,8 s); ciclo de ataque do inimigo após um parry perfeito ≈ 1,5 s entre impactos (flinch 0,35 + cooldown 0,4 + windup 0,75, presumindo Neko em alcance e parando todo golpe). **Resolvido (06/12/2026, PD-15/G64, decisão do criador):** o atraso subiu para 1,6 s — o 2º parry perfeito atinge o inimigo antes do início da recuperação; a quebra ocorre no **2º parry perfeito consecutivo** (20 + 20 = 40), preservando Q4. Verificado end-to-end pelo replay `quebra_postura_2_parrys.json` (substitui `quebra_postura_3_parrys.json`).

# 9. Valores de movimento/câmera do protótipo 3D

**Adicionado em 05/11/2026 (ADR-012) — PROPOSED, provisórios**

Com a migração 3D, `scripts/core/combat_defaults.gd` recebeu valores provisórios de movimento, câmera e lock-on (seção "Protótipo 3D"): velocidade/aceleração de Neko, velocidade e alcance do inimigo, offset de hitbox, pivot/distância/limites de pitch da câmera, sensibilidade e faixa de lock-on; em 09/11/2026 (D6) foram adicionados a zona morta do analógico (`GAMEPAD_STICK_DEADZONE` 0,2) e a velocidade da câmera no stick (`GAMEPAD_CAMERA_SPEED` 2,5 rad/s) — PROPOSTOS. Os tempos de combate (startup/active/recovery, janelas de parry, staggers) foram preservados do protótipo 2D — as regras não mudaram.

Todos seguem a mesma política da seção 4: provisórios, centralizados, ajustáveis e nunca definitivos sem sessão de testes documentada.
