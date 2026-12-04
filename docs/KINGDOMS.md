# Adventure Kitty — Kingdoms

> **Projeto:** Adventure Kitty
> **Documento:** Kingdoms
> **Versão:** 1.2 (matriz da campanha incorporada — Fusão 5b do plano de docs, 04/12/2026; ex-CAMPAIGN_BEATS.md na tag `docs-pre-cleanup` e no git log)
> **Última atualização:** 04/12/2026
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

# 8. Matriz de eventos por reino (ex-CAMPAIGN_BEATS.md — incorporada na Fusão 5b do plano de docs, 04/12/2026)

> Células `OPEN` não são preenchidas por conta própria — só entram com decisão registrada em DECISIONS.md.

## 8.1. Regra

Esta matriz consolida o que já está confirmado por reino. Células `OPEN` **não são
preenchidas por conta própria** — só entram com decisão registrada em DECISIONS.md.

## 8.2. Matriz por reino

| # | Reino (M6/O25) | País de referência | Sachê (N25/Q13/R6) | Chefe | Minibosses (G6/Q18) | Sábio associado (N23) | Eventos narrativos confirmados |
|---:|---|---|---|---|---|---|---|
| 1 | Domínio de Kirigakure | Japão | **Não** (Q13 — tutorial) | **Ignis, a Chama Profanada** (A6/D21 — protege a **habilidade**: árvore de Espada + E01 grátis) | 2 | OPEN | Tutorial; Pílula Curativa via Sabu (Q5); revelação 'último ancião' pública na abertura |
| 2 | As Terras de Ourobor | Austrália | Sim (chefe) | OPEN (identidade) | 2 | Espadachim (conceito — ensina Neko; nome OPEN) | **Fim do arco: revelação de Sabu — é sábio e transportou Neko (N28)**; desbloqueio das árvores de Postura e Movimentação |
| 3 | Selva de Brasa-Verde | Brasil | Sim (chefe) | OPEN | 2 | OPEN | Destino de Neko no final (N18 — construir família) |
| 4 | Oásis de Zuleida | Marrocos | **Não** (Q13) | o chefe protege um **equipamento**: o **GANCHO** (D21 emendada por G60, 28/11/2026 — PD-11 RESOLVIDA); identidade OPEN | 2 | OPEN | — |
| 5 | Cordilharia de Kazlora | Chile | Sim (chefe) | OPEN | 2 | OPEN | — |
| 6 | Sultanato de Khem-Amun | Egito | Sim (chefe) | OPEN | 1 | OPEN | Após este reino Neko tem 4 sachês de reino + o de Sabu = 5 no total (contagem P1/G48: Ourobor 1, Brasa-Verde 2, Kazlora 3, Khem-Amun 4) |
| 7 | Ilha de Elderglen | Irlanda | Sim (chefe) | OPEN | 1 | OPEN | **Após este reino: cutscene N26** (5º sachê de reino → Neko tem 6 no total; revelação dos 3 de Ryco + reino devastado — Q16; correção P1/G48) |
| 8 | Mirante de Veridia | Costa Rica | Sim (chefe — 6º e último sachê de reino, fechando a conta de Neko: 7) | OPEN | 1 | OPEN | — |
| 9 | Domínio de Phra-Siam | Tailândia | Sim — **1º chefe subordinado** | **Pitbull preto** (N27; nome/história OPEN) | 1 | OPEN | Backtracking/preparação antes dos dois reinos do terror (N26) |
| 10 | Fiordes de Skalheim | Noruega | Sim — **2 (2º chefe subordinado + Ryco)** | **Pinscher marrom-claro** (N27) + **Ryco** (confronto final) | 1 | OPEN | Morte de Sabu ANTES do confronto com Ryco (N19/N29); sucessão; final único (N18) |

**Ordem das revelações (Q16):** fim de Ourobor (N28) → cutscene do N26 (após 5 sachês de
reino) → backtracking → reinos 9–10.

## 8.3. Contagens de conferência

| Contagem | Valor | Fonte | Status |
|---|---|---|---|
| Sachês | 7 (Neko: 1 de Sabu + 6 de reinos) + 3 (Ryco: 2 chefes + Ryco) = **10** | N25/N22 | CONFIRMED (7+3=10 fecha) |
| Minibosses | 10 (reinos 1–5) + 5 (reinos 6–10) = **15** | G6/Q18 | CONFIRMED |
| Sábios futuros | **9** (um por reino, exceto Kirigakure — só Ourobor tem identidade de conceito: espadachim) | N23 | **DERIVADA — dedução, não canon (G61: N23 não declara a distribuição; PD-20 aberta)**; identidades OPEN |
| Chefes de reino | **8** (reinos 1–8, com Ignis no 1º) | — | **DERIVADO — NÃO CONFIRMADO**: Q18/G6 declara a faixa "8–10 chefes de reino + 2 de terror"; não existe decisão explícita de que cada reino 1–8 tenha um chefe próprio (ou se 9–10 também contam). Aguarda decisão (PD-24) |
| Chefes dos reinos do terror | **2** (Phra-Siam e Skalheim) | N7/N25/N27 | CONFIRMED |
| Corações por miniboss | +1 coração completo por miniboss (15 ao chegar ao 5º reino; 20 no final) | G13/GDD 6.1 | CONFIRMED — leitura "ao chegar × ao concluir" questionada em PD-28 |

# 9. Regras de manutenção

1. Não nomear reinos nem definir inspirações culturais definitivas sem aprovação.
2. A identidade de cada reino deve ser documentada antes da produção de assets.
3. A ameaça do antagonista deve crescer gradualmente através dos reinos; evitar apresentá-lo apenas no final.
