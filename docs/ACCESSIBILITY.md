# Adventure Kitty — Accessibility

> **Projeto:** Adventure Kitty
> **Documento:** Accessibility
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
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

# 4. Requisitos propostos

**Status: PROPOSED**

- Modo de alto contraste para elementos de combate.
- Opção de aumentar tamanho da fonte.
- Indicadores adicionais para telegraphs e ataques, legíveis a partir da câmera third-person.
- Modo de cores alternativo para daltônicos (postura/vida com formas distintas).
- Ajuste de velocidade de texto.
- Conforto de câmera 3D: sensibilidade ajustável, inversão opcional e avaliação de redução de movimento da câmera (DECISIONS.md O28).

# 5. Controles

**Status: CONFIRMED — teclado/mouse CONFIRMED (G29); gamepad CONFIRMED (D6)**

- Mapeamento aprovado: teclado/mouse por G29 (+D5: roda alterna alvos) e gamepad integral por D6 (tabela completa em DECISIONS.md). Tabela ação × dispositivo em `docs/CONTROLS.md` — linhas sem tecla decidida estão marcadas `OPEN` (**PD-21 RESOLVIDA em G46, 21/11/2026: cura = R; arco/troca de equipamento sem default, mas REMAPEÁVEIS em Configurações → Controle**).
- O sistema de entrada deve usar o Input Map da Godot, com remapeamento avaliado no escopo de acessibilidade (TECHNICAL_DESIGN.md, seção 15).
- Movimentação 3D relativa à câmera deve ser acessível tanto no stick analógico quanto no teclado.
- Ações previstas: mover, ataque básico, ataque carregado, ataque à distância, bloqueio/parry, esquiva, interagir, inventário, mapa, pausa, controle de câmera e lock-on/troca de alvo.
- Mapeamento do protótipo 3D (G29/D5/D6, **atualizado G49/B-06 — sempre por NOME DE AÇÃO**: mover WASD/setas; atacar = botão esquerdo/RT; bloquear = botão direito/LT; esquivar = Shift/B; correr = Control+W (G47); pular = Espaço/A; interagir = **tecla de interação** (F por padrão — G46)/X; inventário = **tecla de inventário** (E)/Y; lock-on = Q ou clique da roda (Q11 resolvida — G46)/R3; resumo = Tab/Back; pausa = Esc/Start; cura = **tecla de cura** (R — G46); mapa = **sem tecla** — vive na aba do inventário (G47))

# 6. Regras de manutenção

1. Cada tela nova deve ser avaliada contra os requisitos da seção 3.
2. Efeitos visuais novos (flash, shake) devem prever opção de redução.
3. Requisitos propostos só se tornam obrigatórios com aprovação.
