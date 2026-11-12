# Adventure Kitty — Accessibility

> **Projeto:** Adventure Kitty
> **Documento:** Accessibility
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Requisitos confirmados + implementação gradual
> **Referências:** GDD.md, UI_UX.md, GAME_BALANCE.md

---

# 1. Objetivo

Este documento define os requisitos de acessibilidade de Adventure Kitty. O público-alvo inclui jogadores casuais e jovens; acessibilidade não reduz a qualidade do jogo — ela amplia quem consegue apreciá-lo.

# 2. Princípios

**Status: CONFIRMED**

- Dificuldade única não significa acessibilidade ausente: o balanceamento para uma única experiência deve incluir recursos que facilitem aprendizado sem remover desafio.
- Informações de combate devem ser compreensíveis por múltiplos canais (visual, sonoro, espacial).
- Opções de acessibilidade não devem ser substitutas de dificuldade: elas ajustam apresentação e controle, não o desafio em si.
- O jogo pode ser pausado a qualquer momento.

# 3. Requisitos confirmados

**Status: CONFIRMED — requisitos; implementação gradual**

| Requisito | Área |
|---|---|
| Controles independentes de áudio (Master, Music, SFX, Ambience) | Áudio |
| Opção de silenciar canais individualmente | Áudio |
| Legendas em diálogos e cenas | Narrativa |
| Texto legível (tamanho e contraste adequados à identidade visual) | UI |
| Telegraphs visuais claros para todos os ataques | Combate |
| Informações não dependentes exclusivamente de cor | Combate/UI |
| **Remapeamento de controles — OBRIGATÓRIO para lançamento (Q25)** | Controles |
| Suporte a controles (gamepad) | Controles |
| **Volumes por bus (Master/Music/SFX/Ambience) — OBRIGATÓRIO (Q25)** | Áudio |
| **Legendas para conteúdos narrativos falados — OBRIGATÓRIO (Q25)** | Narrativa |
| **Redução de screen shake — OBRIGATÓRIO (Q25; AK-172: hit-stop/shake devem respeitar a opção)** | Efeitos |
| **Redução de flash/estímulos intensos — OBRIGATÓRIO (Q25)** | Efeitos |
| **Escala de UI — OBRIGATÓRIO (Q25; ≠ tamanho de fonte, que segue PROPOSED)** | UI |
| Redução de screen shake, quando viável | Efeitos |
| Redução de flashes, quando viável | Efeitos |
| Pausa disponível em jogo | Sistema |
| Checkpoints frequentes (GAME_BALANCE.md/LEVEL_DESIGN.md) | Progressão |

# 4. Requisitos propostos

**Status: PROPOSED**

- Modo de alto contraste para elementos de combate.
- Opção de aumentar tamanho da fonte.
- Indicadores adicionais para telegraphs e ataques, legíveis a partir da câmera third-person.
- Modo de cores alternativo para daltônicos (postura/vida com formas distintas).
- Ajuste de velocidade de texto.
- Conforto de câmera 3D: sensibilidade ajustável, inversão opcional e avaliação de redução de movimento da câmera (DECISIONS.md O28).

# 5. Controles

**Status: OPEN — mapeamento definitivo**

- O mapeamento final de teclado e controles não está aprovado.
- O sistema de entrada deve usar o Input Map da Godot, com remapeamento avaliado no escopo de acessibilidade (TECHNICAL_DESIGN.md, seção 15).
- Movimentação 3D relativa à câmera deve ser acessível tanto no stick analógico quanto no teclado.
- Ações previstas: mover, ataque básico, ataque carregado, ataque à distância, bloqueio/parry, esquiva, interagir, inventário, mapa, pausa, controle de câmera e lock-on/troca de alvo.
- Mapeamento do protótipo 3D (G29/D5/D6): WASD/setas mover; botão esquerdo/RT atacar; botão direito/LT bloquear-parry; Shift/B esquivar; Q/botão do meio/R3 lock-on; roda do mouse ou LB/RB trocar alvo; mouse/analógico direito câmera; E/X interagir; R/Y inventário; Tab resumo; Esc/Start pausa.

# 6. Regras de manutenção

1. Cada tela nova deve ser avaliada contra os requisitos da seção 3.
2. Efeitos visuais novos (flash, shake) devem prever opção de redução.
3. Requisitos propostos só se tornam obrigatórios com aprovação.
