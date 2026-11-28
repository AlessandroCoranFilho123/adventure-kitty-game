# Adventure Kitty — Controls

> **Projeto:** Adventure Kitty  
> **Documento:** Controles — tabela única ação × dispositivo  
> **Versão:** 1.1  
> **Última atualização:** 21/11/2026  
> **Status:** teclado/mouse CONFIRMED (G29, atualizado por D5 e **G46**); gamepad CONFIRMED integralmente (D6, ajustado por G44/G46); **REMAPEÁVEL em jogo (G46 — PD-21 resolvida)**; linhas sem decisão ficam `OPEN`  
> **Referências:** DECISIONS.md (G29/D5/D6/Q11/G19/**G46**), GDD.md §20, ACCESSIBILITY.md §5, SPRITE_INTEGRATION_SPEC.md

---

# 1. Objetivo

Tabela única de controle de Adventure Kitty. Todo mapeamento aprovado vive aqui (fonte: DECISIONS.md); nenhuma tecla é inventada — linhas sem decisão ficam `OPEN` com referência à pendência.

Ações do Input Map da Godot (implementadas no `project.godot`): `move_up/down/left/right`, `attack`, `block`, `dodge`, `interact`, `open_inventory`, `open_summary`, `pause`, `lock_on`, `target_next`, `target_prev`, `jump`, `use_cure`. **`open_map` foi REMOVIDA (G46 item 4)** — o mapa vive na aba Mapa do inventário. **`map_toggle_scope` ADICIONADA (G59, 28/11/2026):** tecla **C** — alterna o mapa do reino ↔ o mapa de Zephyros (e volta ao último reino selecionado); remapeável em Configurações → Controle (G46/Q25); default de gamepad PENDENTE (decisão do criador — 1B-e).

**REMAPEAMENTO (G46 — PD-21 resolvida):** TODAS as ações da tabela são alteráveis em jogo — Configurações → Controle → cartão do dispositivo → clique no chip e pressione a nova tecla/botão (teclado/mouse na página de teclado; gamepad na própria página). As ligações personalizadas persistem em `settings.cfg` e as DICAS DO JOGO ("F para interagir") atualizam em tempo real. "Configuração Padrão" de cada página restaura os defaults abaixo.

# 2. Tabela de controles (defaults — remapeáveis por G46)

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
| ~~Mapa / minimapa~~ | ~~M~~ **REMOVIDO (G46 item 4)** | ~~Direcional ↑~~ | **REMOVIDO** — o mapa fica SEMPRE visível na aba Mapa do inventário |

# 3. Notas

- **G46:** os defaults de interação mudaram (F interagir, E inventário, R cura); o remapeamento em jogo cobre o que resta em OPEN — o criador pode atribuir arco/troca de equipamento nas próprias Configurações quando quiser.
- **Regra G45/G46 de UI:** styles de estado alternativos (hover/focus/pressed) preservam as margens do estilo normal — os botões nunca deslocam o texto; na tela inicial o amarelo é EXCLUSIVO do hover.
- O resumo não usa Esc; Esc abre o menu de pausa, que possui **Salvar e Sair** (G30).
- Remapeamento de controles é requisito OBRIGATÓRIO para a versão final (Q25/R3) — ver ACCESSIBILITY.md §3/§5.
- Novas ações entram primeiro no Input Map (names estáveis) e depois nesta tabela com a decisão correspondente em DECISIONS.md.
