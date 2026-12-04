# Adventure Kitty — Kingdoms

> **Projeto:** Adventure Kitty
> **Documento:** Kingdoms
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Estrutura confirmada + conteúdo indefinido
> **Referências:** GDD.md, NARRATIVE.md, LEVEL_DESIGN.md, SCOPE.md

---

# 1. Objetivo

Este documento define a estrutura dos dez reinos de Adventure Kitty. ~~Nenhum reino foi nomeado ainda~~ **M6/Q17 (12/11/2026): os dez reinos têm nomes e ordem oficiais** (tabela §2.1); caracterização detalhada permanece gradual.

# 2. Estrutura confirmada

**Status: CONFIRMED**

| Regra | Definição |
|---|---|
| Quantidade de reinos | 10 |
| Sachês místicos | 10 no total, distribuídos conforme N25 (Skalheim abriga dois: do 2º chefe e de Ryco) |
| Reinos com dois sachês | Um: Fiordes de Skalheim (N25) |
| Reinos sem sachê | Dois: **Kirigakure (1º)** e **Oásis de Zuleida (4º)** — Q13 (12/11/2026). Os chefes desses reinos protegem **um uma habilidade e o outro um equipamento** — A6/D21 (12/11/2026): Ignis (Kirigakure) protege a habilidade; o equipamento de Zuleida é o **GANCHO** (G60 — 28/11/2026; spec em ITEMS §0.1) |
| Reinos dominados pelo terror | 2 — os **dois últimos**: Domínio de Phra-Siam (9º) e Fiordes de Skalheim (10º), sob controle do antagonista (N25) |
| Chefes protetores | 2 chefes caninos antropomórficos (**pitbull preto** em Phra-Siam; **pinscher marrom-claro** em Skalheim), servos leais a Ryco (N27). **A6 (12/11/2026): o chefe de Kirigakure (1º reino) é Ignis, a Chama Profanada — protege uma habilidade (da árvore de Espada), não um sachê; demais atributos OPEN** |
| Sachê final | Ryco possui seu próprio sachê em Skalheim (10º reino) — **que também abriga o sachê do segundo chefe: dois sachês no reino final** (N25) |
| Inspiração cultural | Referências de países e regiões reais, sem representação literal |

## 2.1. Nomes e ordem oficial de exploração (O25 — CONFIRMED, 06/11/2026)

O país representa a **referência cultural** utilizada no desenvolvimento do reino; o **nome oficial** dentro de Zephyros é o da terceira coluna. Não traduzir, substituir ou modificar os nomes.

| Ordem de visita | País de referência | Nome do reino em Zephyros |
|---:|---|---|
| 1 | Japão | Domínio de Kirigakure |
| 2 | Austrália | As Terras de Ourobor |
| 3 | Brasil | Selva de Brasa-Verde |
| 4 | Marrocos | Oásis de Zuleida |
| 5 | Chile | Cordilharia de Kazlora |
| 6 | Egito | Sultanato de Khem-Amun |
| 7 | Irlanda | Ilha de Elderglen |
| 8 | Costa Rica | Mirante de Veridia |
| 9 | Tailândia | Domínio de Phra-Siam |
| 10 | Noruega | Fiordes de Skalheim |

**OPEN (não criar sem aprovação do autor):** detalhes de arquitetura, clima, fauna, flora, culinária, costumes e habitantes de cada reino. A ordem de **produção** dos reinos permanece como proposta (§6/PR3) — a ordem confirmada acima é a de exploração na campanha.

**Protótipo:** a aldeia inicial do Reino 1 (`scenes/world/village.tscn`) já refletia a temática japonesa com placeholders e foi **removida com o protótipo 2D** (ADR-012); o spawn 3D da campanha EXISTE (Kirigakure implementada) conforme LEVEL_DESIGN quando a fundação estiver validada.

**Status: CONFIRMED — M4/Q17 (12/11/2026): hub como cena própria; reinos carregados sob demanda; conectados por rotas; fast travel = abstração de jogo (sem lore — N20)**

Um mundo/hub central conecta os dez reinos; cada reino possui áreas próprias exploráveis. A arquitetura de cenas deve permitir essa estrutura sem carregar o mundo inteiro simultaneamente (ver TECHNICAL_DESIGN.md, seção 14). Fast travel entre reinos: desbloqueio pela primeira interação com **E** no ponto de descanso; viagem livre entre todos os reinos **já visitados**, sem restrições adicionais (CONFIRMED — G27); quantidades de pontos por reino permanecem OPEN (G26).

# 3. Requisitos por reino

Cada reino deve eventualmente possuir:

- Nome.
- Inspiração cultural e geográfica documentada.
- Identidade visual e paleta própria (ART_BIBLE.md).
- Arquitetura e ambientação.
- Música e ambiência (AUDIO_BIBLE.md).
- NPCs.
- Inimigos próprios ou variações coerentes.
- Mecânicas ambientais.
- Desafios de exploração.
- Puzzles.
- Dungeon ou área de desafio, quando aplicável.
- Chefe principal.
- Sachês conforme N25/Q13 — **Kirigakure (1º) e Zuleida (4º) sem sachê**; demais reinos com um (Skalheim com dois).
- **Baús:** Kirigakure (1º reino) está DEFINIDO e FECHADO — **7 baús com conteúdo** (G38: Espada Comum, 5/10/15/50 Crunchies, Chave e Chave Especial; valores em GAME_BALANCE §5). Os demais reinos aguardam definição do criador.
- Missões secundárias.
- Segredos.
- Eventos narrativos.

Os reinos devem ser distintos mecanicamente e visualmente, não apenas variações estéticas de um mesmo cenário.

# 4. Reinos dominados pelo terror

**Status: CONFIRMED — conceito; detalhes OPEN**

- Os dois últimos reinos apresentam maior dificuldade e estão dominados pelo terror: **Domínio de Phra-Siam (9º)** e **Fiordes de Skalheim (10º)**.
- Cada um abriga um chefe canino antropomórfico subordinado a Ryco, protegendo um sachê (N27): pitbull preto em Phra-Siam; pinscher marrom-claro em Skalheim.
- Skalheim abriga **dois sachês**: o do segundo chefe e o próprio sachê de Ryco (N25).
- Derrotar esses chefes e Ryco é a única forma de reunir os dez sachês.
- **Backtracking:** existe preparação/backtracking antes de entrar nos dois últimos reinos (N26).
- Os demais reinos não devem depender desses dois para a progressão básica da campanha.

# 5. Pesquisa cultural

**Status: CONFIRMED — diretrizes**

Ao desenvolver um reino inspirado em uma cultura real:

- Pesquisar os elementos culturais relevantes.
- Evitar estereótipos e generalizações.
- Evitar representação baseada apenas em trajes superficiais.
- Não tratar símbolos sagrados como decoração genérica.
- Distinguir inspiração geográfica de representação cultural direta.
- Não combinar culturas não relacionadas sem justificativa.
- Documentar referências e decisões artísticas de cada reino.

# 6. Ordem proposta de produção

**Status: PROPOSED**

A ordem da campanha e a ordem de produção não precisam coincidir. Recomenda-se produzir primeiro:

1. Um reino inicial simples, para ensinar movimento, ataque e esquiva.
2. Um reino intermediário, para validar puzzles e exploração.
3. Um dos reinos do terror, para validar dificuldade elevada e o ciclo de recuperação de sachês.

Após a validação desse ciclo, os demais reinos seguem a ordem da campanha definida em NARRATIVE.md.

# 7. Modelo de ficha de reino

Quando um reino começar a ser desenvolvido, criar um documento próprio (`docs/kingdoms/KINGDOM_XX.md`) contendo:

```text
Nome:                    [OPEN até aprovação]
Inspiração cultural:     [documentada, com referências]
Ambiente e geografia:    [definição]
Paleta e identidade:     [ART_BIBLE]
Mecânica ambiental:      [distinção mecânica do reino]
Inimigos:                [ENEMIES_AND_BOSSES.md]
Chefe:                   [ENEMIES_AND_BOSSES.md]
Sachê:                   [posição e proteção]
Baús:                    [quantidade e conteúdo — Kirigakure: 7 baús DEFINIDOS e FECHADOS (G38; valores em GAME_BALANCE §5); demais reinos OPEN]
Puzzles:                 [LEVEL_DESIGN.md]
NPCs e missões:          [QUESTS.md]
Narrativa:               [eventos e revelações]
Conexões de mundo:       [acessos e fast travel]
```

# 8. Regras de manutenção

1. Não nomear reinos nem definir inspirações culturais definitivas sem aprovação.
2. A identidade de cada reino deve ser documentada antes da produção de assets.
3. A ameaça do antagonista deve crescer gradualmente através dos reinos; evitar apresentá-lo apenas no final.
