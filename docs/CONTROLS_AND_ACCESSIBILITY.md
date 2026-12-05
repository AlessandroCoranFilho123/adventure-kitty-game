# Adventure Kitty — Controles e Acessibilidade

> **Projeto:** Adventure Kitty
> **Documento:** controles (tabela única ação × dispositivo) + acessibilidade
> **Fusão (Fase 3 do plano de docs, 04/12/2026):** `CONTROLS.md` v1.1 (21/11/2026) + `ACCESSIBILITY.md` v1.1 (15/11/2026) — originais na tag `docs-pre-cleanup` e no git log
> **Status:** teclado/mouse CONFIRMED (G29, atualizado por D5 e **G46**); gamepad CONFIRMED integralmente (D6, ajustado por G44/G46); **REMAPEÁVEL em jogo (G46 — PD-21 resolvida)**; acessibilidade: requisitos confirmados + implementação gradual; linhas sem decisão ficam `OPEN`
> **Referências:** DECISIONS.md (G29/D5/D6/Q11/G19/G46/Q25/R3), GDD.md §20, GAME_BALANCE.md, UI_UX.md (sprites — §12)

---

# Parte I — Controles (ex-CONTROLS.md)

## 1. Objetivo

Tabela única de controle de Adventure Kitty. Todo mapeamento aprovado vive aqui (fonte: DECISIONS.md); nenhuma tecla é inventada — linhas sem decisão ficam `OPEN` com referência à pendência.

Ações do Input Map da Godot (implementadas no `project.godot`): `move_up/down/left/right`, `attack`, `block`, `dodge`, `interact`, `open_inventory`, `open_summary`, `pause`, `lock_on`, `target_next`, `target_prev`, `jump`, `use_cure`. **`open_map` foi REMOVIDA (G46 item 4)** — o mapa vive na aba Mapa do inventário. **`map_toggle_scope` ADICIONADA (G59, 28/11/2026):** tecla **C** — alterna o mapa do reino ↔ o mapa de Zephyros (e volta ao último reino selecionado); remapeável em Configurações → Controle (G46/Q25); gamepad **dpad↑** (1B-e, 28/11/2026 — button 11).

**REMAPEAMENTO (G46 — PD-21 resolvida):** TODAS as ações da tabela são alteráveis em jogo — Configurações → Controle → cartão do dispositivo → clique no chip e pressione a nova tecla/botão (teclado/mouse na página de teclado; gamepad na própria página). As ligações personalizadas persistem em `settings.cfg` e as DICAS DO JOGO ("F para interagir") atualizam em tempo real. "Configuração Padrão" de cada página restaura os defaults abaixo.

## 2. Tabela de controles (defaults — remapeáveis por G46)

| Ação | Teclado/Mouse (G29/D5/Q11/G46) | Gamepad (D6) | Estado |
|---|---|---|---|
| Mover | **W/A/S/D** + setas | Analógico esquerdo | CONFIRMED |
| Câmera | Mouse | Analógico direito | CONFIRMED |
| Atacar | Botão esquerdo | RT | CONFIRMED |
| Ataque carregado | **Segurar o botão de ataque ~0,7 s** (Q10 — mesmo botão; gesto confirmado) | **Segurar RT** (idem) | CONFIRMED — implementação futura |
| Bloquear / Parry | Botão direito (segurar; soltar e reapertar para nova janela — D3/Q1) | LT | CONFIRMED |
| Esquiva/dash | Shift (toque — G19) | B (contextual: esquiva no gameplay / cancelar em menus) | CONFIRMED |
| **Correr** | **Segurar Control + movimento** (G47 — Control sozinho não faz nada; substitui o Shift-segurado do G37 para evitar conflito com a esquiva) | **Analógico esquerdo totalmente inclinado** (≥ 0,95) | CONFIRMED (multiplicador de velocidade 1,45 PROVISÓRIO; **sem custo — corrida infinita**) |
| Pular | Espaço | A | CONFIRMED (implementado — Fase 3) |
| Lock-on (ativar/desativar) | **Q ou clique na roda do mouse** (Q11 resolvido — G46) | R3 | CONFIRMED |
| Trocar de alvo | Roda do mouse: **baixo = próximo, cima = anterior**, um alvo por notch, debounce ~150 ms (Q11/D5) | LB anterior / RB próximo | CONFIRMED |
| Interagir (baú, descanso, NPC) | **F** (era E — G46) | X | CONFIRMED |
| Descansar / desbloquear ponto | **F** no ponto de descanso (G25/G27) | X (idem) | CONFIRMED |
| Inventário | **E** (era R — G46) | Y | CONFIRMED |
| Resumo do jogador | Tab (não usa Esc — G29) | View/Back | CONFIRMED |
| Pausa | Esc | Start | CONFIRMED |
| Cancelar em menus | Esc (`ui_cancel`) | B (contextual) | CONFIRMED |
| **Usar cura (Pílula Curativa)** | **R** (G46) | — (atribuível via Configurações) | CONFIRMED (G46) |
| **Disparar arco** | — (atribuível via Configurações — G46) | — (idem) | **OPEN** — sem default definido; remapeamento permite atribuir |
| **Trocar de equipamento** | — (atribuível via Configurações — G46) | — (idem) | **OPEN** — sem default definido; remapeamento permite atribuir |
| Mapa (abrir) | — (sem tecla — G46) | — | O mapa vive na aba Mapa do inventário (G46/G59) |
| Alternar escopo do mapa (reino ↔ Zephyros) | **C** | dpad↑ (button 11) | CONFIRMED (G59) |

## 3. Notas

- **G46:** os defaults de interação mudaram (F interagir, E inventário, R cura); o remapeamento em jogo cobre o que resta em OPEN — o criador pode atribuir arco/troca de equipamento nas próprias Configurações quando quiser.
- **Regra G45/G46 de UI:** styles de estado alternativos (hover/focus/pressed) preservam as margens do estilo normal — os botões nunca deslocam o texto; na tela inicial o amarelo é EXCLUSIVO do hover.
- O resumo não usa Esc; Esc abre o menu de pausa, que possui **Salvar e Sair** (G30).
- Remapeamento de controles é requisito OBRIGATÓRIO para a versão final (Q25/R3) — ver Parte II §3/§5.
- Novas ações entram primeiro no Input Map (names estáveis) e depois nesta tabela com a decisão correspondente em DECISIONS.md.

---

# Parte II — Acessibilidade (ex-ACCESSIBILITY.md)

## 1. Objetivo

Este documento define os requisitos de acessibilidade de Adventure Kitty. O público-alvo inclui jogadores casuais e jovens; acessibilidade não reduz a qualidade do jogo — ela amplia quem consegue apreciá-lo.

## 2. Princípios

**Status: CONFIRMED**

- Dificuldade única não significa acessibilidade ausente: o balanceamento para uma única experiência deve incluir recursos que facilitem aprendizado sem remover desafio.
- Informações de combate devem ser compreensíveis por múltiplos canais (visual, sonoro, espacial).
- Opções de acessibilidade não devem ser substitutas de dificuldade: elas ajustam apresentação e controle, não o desafio em si.
- O jogo pode ser pausado a qualquer momento.

## 3. Requisitos confirmados

**Status: CONFIRMED — requisitos; implementação gradual**

| Requisito | Área |
|---|---|
| Controles independentes de áudio (Master, Music, SFX, Ambience) | Áudio |
| Opção de silenciar canais individualmente | Áudio |
| Legendas em diálogos e cenas | Narrativa |
| Texto legível (tamanho e contraste adequados à identidade visual) | UI |
| Telegraphs visuais claros para todos os ataques | Combate |
| Informações não dependentes exclusivamente de cor | Combate/UI |
| **Remapeamento de controles — OBRIGATÓRIO para a versão final (Q25/R3)** | Controles |
| Suporte a controles (gamepad) | Controles |
| **Volumes por bus (Master/Music/SFX/Ambience) — OBRIGATÓRIO (Q25)** | Áudio |
| **Legendas para conteúdos narrativos — OBRIGATÓRIO (Q25)** | Narrativa |
| **Redução de screen shake — OBRIGATÓRIO (Q25; AK-172: hit-stop/shake devem respeitar a opção)** | Efeitos |
| **Redução de flash/estímulos intensos — OBRIGATÓRIO (Q25)** | Efeitos |
| **Escala de UI — OBRIGATÓRIO (Q25; ≠ tamanho de fonte, que segue PROPOSED)** | UI |
| Pausa disponível em jogo | Sistema |
| Checkpoints frequentes (GAME_BALANCE.md/LEVEL_DESIGN.md) | Progressão |

*(Nota R7/D17: não haverá conteúdo falado — o texto é o canal narrativo; o requisito de legendas permanece por Q25. Linhas duplicadas de volumes/legendas/remapeamento/shake/flash foram fundidas nas versões OBRIGATÓRIO (Q25) — 15/11/2026.)*

## 4. Requisitos propostos

**Status: PROPOSED**

- Modo de alto contraste para elementos de combate.
- Opção de aumentar tamanho da fonte.
- Indicadores adicionais para telegraphs e ataques, legíveis a partir da câmera third-person.
- Modo de cores alternativo para daltônicos (postura/vida com formas distintas).
- Ajuste de velocidade de texto.
- Conforto de câmera 3D: sensibilidade ajustável, inversão opcional e avaliação de redução de movimento da câmera (DECISIONS.md O28).

## 5. Controles

**Status: CONFIRMED — teclado/mouse CONFIRMED (G29); gamepad CONFIRMED (D6)**

- Mapeamento aprovado: teclado/mouse por G29 (+D5: roda alterna alvos) e gamepad integral por D6 (tabela completa em DECISIONS.md). Tabela ação × dispositivo na Parte I deste documento — linhas sem tecla decidida estão marcadas `OPEN` (**PD-21 RESOLVIDA em G46, 21/11/2026: cura = R; arco/troca de equipamento sem default, mas REMAPEÁVEIS em Configurações → Controle**).
- O sistema de entrada deve usar o Input Map da Godot, com remapeamento avaliado no escopo de acessibilidade (TECHNICAL_DESIGN.md, seção 15).
- Movimentação 3D relativa à câmera deve ser acessível tanto no stick analógico quanto no teclado.
- Ações previstas: mover, ataque básico, ataque carregado, ataque à distância, bloqueio/parry, esquiva, interagir, inventário, mapa, pausa, controle de câmera e lock-on/troca de alvo.
- Mapeamento do protótipo 3D (G29/D5/D6, **atualizado G49/B-06 — sempre por NOME DE AÇÃO**: mover WASD/setas; atacar = botão esquerdo/RT; bloquear = botão direito/LT; esquivar = Shift/B; correr = Control+W (G47); pular = Espaço/A; interagir = **tecla de interação** (F por padrão — G46)/X; inventário = **tecla de inventário** (E)/Y; lock-on = Q ou clique da roda (Q11 resolvida — G46)/R3; resumo = Tab/Back; pausa = Esc/Start; cura = **tecla de cura** (R — G46); mapa = **sem tecla** — vive na aba do inventário (G47))

## 6. Regras de manutenção

1. Cada tela nova deve ser avaliada contra os requisitos da seção 3.
2. Efeitos visuais novos (flash, shake) devem prever opção de redução.
3. Requisitos propostos só se tornam obrigatórios com aprovação.
