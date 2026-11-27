# Adventure Kitty — Level Design

> **Projeto:** Adventure Kitty
> **Documento:** Level Design
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Diretrizes confirmadas + conteúdo indefinido
> **Referências:** GDD.md, KINGDOMS.md, GAME_BALANCE.md, TECHNICAL_DESIGN.md

---

# 1. Objetivo

Este documento define as diretrizes de level design de Adventure Kitty. Nenhum nível definitivo foi projetado ainda; este documento registra as regras que os níveis devem seguir.

# 2. Princípios

**Status: CONFIRMED**

- Todo elemento de nível deve ter propósito deliberado.
- Evitar espaço vazio excessivo e estruturas de sala repetitivas.
- O jogador deve aprender mecânicas antes de ser exigido a dominá-las.
- Puzzles devem ser compreensíveis, criativos e variados.
- A dificuldade deve progredir gradualmente dentro de cada reino e entre reinos.
- A densidade visual alta (referência conceitual Eastward) nunca deve comprometer a leitura dos elementos de gameplay.

## 2.1. Considerações de 3D (ADR-012, 05/11/2026)

Com a câmera third-person, o level design ganha responsabilidades novas:

- **Espaço de câmera:** corredores e áreas internas precisam de volume suficiente para a câmera orbitar sem clipping excessivo (SpringArm3D resolve colisão, mas o enquadramento precisa ser jogável).
- **Visibilidade vertical:** paredes/elevações ocultam o que a câmera atrás de Neko não vê; telegraphs e inimigos devem permanecer legíveis.
- **Arenas de combate:** espaço para lock-on, flanqueio e i-frames de esquiva; sem becos sem saída que punam a esquiva.
- **Navegação:** inimigos usam movimento direto no protótipo; NavigationAgent3D/navmesh entram com geometria real — layouts devem ser navegáveis sem degraus implícitos não resolvidos (traversal como pulo/escalada permanece OPEN — O27).
- **Village 2D aposentada:** a aldeia do Reino 1 (temática Japão — M5) foi removida com o protótipo 2D; o spawn 3D da campanha EXISTE (Kirigakure implementada — casa/arena/santuário) conforme LEVEL_DESIGN quando a fundação estiver validada.

# 3. Elementos de exploração

**Status: CONFIRMED — categoria; distribuição OPEN**

Cada área deve considerar:

- Fluxo de exploração e caminhos alternativos.
- Posicionamento de inimigos coerente com o desafio pretendido.
- Storytelling ambiental.
- Salas secretas e baús.
- Portas trancadas e atalhos.
- Progressão de puzzles.
- Recompensas justificando o desvio.
- Checkpoints.
- Retrocesso (backtracking) com valor real, não artificial.

# 4. Checkpoints

**Status: CONFIRMED — frequentes; distribuição OPEN**

- Checkpoints serão frequentes.
- Objetivo: evitar grande perda de progresso após a morte, sem eliminar a importância de sobreviver aos encontros.
- A distribuição deve considerar: dificuldade da região, presença de inimigos, chefes, dungeons, distância entre desafios e tempo de retorno após a morte.
- Não estabelecer distância fixa entre checkpoints sem analisar o ritmo de cada área.
- A morte também implica perda de **exatamente 5%** do Crunchies carregado (G23); a frequência de checkpoints e essa penalidade devem ser avaliadas em conjunto para não gerar frustração composta.

**Status: CONFIRMED — sistema (G25/G27, 07/11/2026)**

Os checkpoints são **pontos de descanso** — o mesmo sistema dos pontos de fast travel: **Q17/M4 (12/11/2026): hub como cena própria; reinos carregados sob demanda; fast travel é abstração de jogo sem lore (estilo ídolos de Sekiro) — sem portais de Sabu (N20).**
- Primeira interação com **E**: desbloqueia o ponto e o integra à rede de fast travel.
- Ao descansar: vida restaurada, **cargas do item de cura restauradas**, **progresso salvo automaticamente**.
- **Inimigos comuns reaparecem**; inimigos especiais e chefes derrotados permanecem derrotados.
- Tipo visual do ponto: OPEN.

## 4.1. Exploração e backtracking (G28/G32/N26)

- Exploração vertical **moderada** (pulo, escalada e natação confirmados como movimentos — ainda não implementados no protótipo).
- **Áreas secretas contam obrigatoriamente** para a porcentagem de exploração (categorias separadas — G28).
- **Backtracking** existe antes da entrada nos dois últimos reinos (Phra-Siam e Skalheim), nos quais Neko precisa estar mais forte (N26).

# 5. Mapas e exploração

**Status: CONFIRMED**

Regras de mapa por área:

1. O jogador pode explorar normalmente sem possuir o mapa.
2. Áreas sem mapa comprado não aparecem na interface cartográfica.
3. A compra do mapa libera a visualização da área correspondente.
4. O mapa possui opção de exibir a porcentagem de exploração.
5. A ausência de mapa não pode bloquear a progressão obrigatória.
6. O mapa deve incentivar exploração e oferecer informação, não funcionar como barreira artificial.

**OPEN:** critério de cálculo da porcentagem de exploração (salas descobertas, regiões, pontos de interesse ou combinação). A métrica deve ser consistente e não incentivar exploração artificial de espaços vazios.

# 6. Estrutura de dungeons

**Status: PROPOSED**

Estrutura de referência para dungeons (a validar na Vertical Slice):

1. Entrada com marco claro de transição.
2. Bloco inicial ensinando a mecânica central da dungeon.
3. Expansão com caminhos alternativos e segredos.
4. Bloco intermediário combinando combate e puzzle.
5. Atalho de retorno ativável.
6. Sala do chefe com arena dedicada.
7. Recompensa (sachê no caso dos reinos; equipamentos/melhorias em dungeons menores).

# 7. Ritmo de combate

**Status: CONFIRMED — diretrizes**

- Encontros devem variar em composição e espaço, evitando repetição mecânica.
- Espaço de luta deve permitir esquiva e reposicionamento; corredores estreitos devem ser uso deliberado, não acidente.
- Antes de cada chefe, espaço para checkpoint.
- Inimigos posicionados para ensinar leitura de telegraphs progressivamente.

# 8. Fast travel

**Status: CONFIRMED — existência; regras OPEN**

- Viagem rápida entre reinos existirá.
- Respeita a progressão da campanha e não permite acesso antecipado a regiões bloqueadas.
- **OPEN:** condições de desbloqueio dos pontos, pontos disponíveis por reino, restrições durante dungeons.

# 9. Ferramentas de exploração

**Status: CONFIRMED — categoria; lista OPEN**

- Ferramentas que liberam áreas antes inacessíveis farão parte da progressão horizontal.
- Algumas ferramentas serão recompensas de missões secundárias, não itens de loja.
- A lista de ferramentas não foi definida; não inventar ferramentas definitivas sem aprovação.

# 10. Regras de manutenção

1. Level design definitivo de cada reino deve ser documentado na ficha do reino (KINGDOMS.md, seção 7).
2. Todo nível novo deve especificar propósito de cada área antes da produção visual.
3. Mudanças de layout após playtest devem registrar o motivo da alteração.
