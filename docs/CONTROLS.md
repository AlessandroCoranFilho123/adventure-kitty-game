# Adventure Kitty — Controls

> **Projeto:** Adventure Kitty  
> **Documento:** Controles — tabela única ação × dispositivo  
> **Versão:** 1.0  
> **Última atualização:** 15/11/2026  
> **Status:** teclado/mouse CONFIRMED (G29, atualizado por D5); gamepad CONFIRMED integralmente (D6); teclas ainda não decididas marcadas OPEN  
> **Referências:** DECISIONS.md (G29/D5/D6/Q11/G19), GDD.md §20, ACCESSIBILITY.md §5, SPRITE_INTEGRATION_SPEC.md

---

# 1. Objetivo

Tabela única de controle de Adventure Kitty. Todo mapeamento aprovado vive aqui (fonte: DECISIONS.md); nenhuma tecla é inventada — linhas sem decisão ficam `OPEN` com referência à pendência.

Ações do Input Map da Godot (implementadas no `project.godot`): `move_up/down/left/right`, `attack`, `block`, `dodge`, `interact`, `open_inventory`, `open_summary`, `pause`, `lock_on`, `target_next`, `target_prev`, `jump`, `open_map`.

# 2. Tabela de controles

| Ação | Teclado/Mouse (G29/D5/Q11) | Gamepad (D6) | Estado |
|---|---|---|---|
| Mover | WASD / setas | Analógico esquerdo | CONFIRMED |
| Câmera | Mouse | Analógico direito | CONFIRMED |
| Atacar | Botão esquerdo | RT | CONFIRMED |
| Ataque carregado | **Segurar o botão de ataque ~0,7 s** (Q10 — mesmo botão; gesto confirmado) | **Segurar RT** (idem) | CONFIRMED — implementação futura |
| Bloquear / Parry | Botão direito (segurar; soltar e reapertar para nova janela — D3/Q1) | LT | CONFIRMED |
| Esquiva/dash | Shift (toque — G19) | B (contextual: esquiva no gameplay / cancelar em menus) | CONFIRMED |
| **Correr** | **Segurar Shift ≥ 0,25 s enquanto anda** (G37 — após o dash do toque) | **Analógico esquerdo totalmente inclinado** (≥ 0,95) | CONFIRMED (G37 — multiplicador de velocidade 1,45 PROVISÓRIO) |
| Pular | Espaço | A | CONFIRMED (pulo ainda não implementado no protótipo) |
| Lock-on (ativar/desativar) | Q | R3 | CONFIRMED — **botão do meio do mouse NÃO confirmado (Q11)** |
| Trocar de alvo | Roda do mouse: **baixo = próximo, cima = anterior**, um alvo por notch, debounce ~150 ms (Q11/D5) | LB anterior / RB próximo | CONFIRMED |
| Interagir (baú, descanso, NPC) | E | X | CONFIRMED |
| Descansar / desbloquear ponto | E no ponto de descanso (G25/G27) | X (idem) | CONFIRMED |
| Inventário | R | Y | CONFIRMED |
| Resumo do jogador | Tab (não usa Esc — G29) | View/Back | CONFIRMED |
| Mapa / minimapa | M (alternável — D6/dpad↑) | Direcional para cima | CONFIRMED |
| Pausa | Esc | Start | CONFIRMED |
| Cancelar em menus | Esc (`ui_cancel`) | B (contextual) | CONFIRMED |
| **Usar cura (Pílula Curativa)** | — | — | **OPEN — aguarda decisão (PD-21)** |
| **Disparar arco** | — | — | **OPEN — aguarda decisão (PD-21)** (a hotbar secundária e o item existem; a tecla não) |
| **Trocar de equipamento** | — | — | **OPEN — aguarda decisão (PD-21)** |

# 3. Notas

- As teclas sugeridas por auditorias para cura/arco/troca (F, C, 1/2, D-pad etc.) são **apenas propostas** — não são canon e não entram nesta tabela enquanto PD-21 não for respondido.
- O resumo não usa Esc; Esc abre o menu de pausa, que possui **Salvar e Sair** (G30).
- Remapeamento de controles é requisito OBRIGATÓRIO para a versão final (Q25/R3) — ver ACCESSIBILITY.md §3/§5.
- Novas ações entram primeiro no Input Map (names estáveis) e depois nesta tabela com a decisão correspondente em DECISIONS.md.
