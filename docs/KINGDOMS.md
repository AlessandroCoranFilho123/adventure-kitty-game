# Adventure Kitty — Kingdoms

> **Projeto:** Adventure Kitty
> **Documento:** Kingdoms
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Estrutura confirmada + conteúdo indefinido
> **Referências:** GDD.md, NARRATIVE.md, LEVEL_DESIGN.md, SCOPE.md

---

# 1. Objetivo

Este documento define a estrutura dos dez reinos de Adventure Kitty. Nenhum reino foi nomeado ou caracterizado ainda: este documento registra o que está confirmado e os requisitos de produção por reino.

# 2. Estrutura confirmada

**Status: CONFIRMED**

| Regra | Definição |
|---|---|
| Quantidade de reinos | 10 |
| Sachês místicos | 10, um por reino |
| Reinos com dois sachês | Não existem |
| Reinos sem sachê | Não existem |
| Reinos dominados pelo terror | 2, mais difíceis, sob controle do antagonista |
| Chefes protetores | 2 chefes diferentes protegendo 2 sachês reunidos pelo antagonista — **servos leais a Ryco** (N22) |
| Sachê final | 1 permanece com o antagonista no último reino |
| Inspiração cultural | Referências de países e regiões reais, sem representação literal |
| Reino 1 | **Inspiração no Japão** (CONFIRMED pelo criador em 04/11/2026); nome OPEN |
| Ordem da campanha | OPEN |
| Nomes dos reinos | OPEN |
| Inspirações culturais específicas (reinos 2–10) | OPEN |

**Protótipo:** a aldeia inicial do Reino 1 (`scenes/world/village.tscn`) já reflete a temática japonesa com placeholders — torii, casas machiya, cerejeiras, lanternas de papel — e serve de spawn da campanha, com NPCs aldeões e inimigos no campo além das cercas.

**Status: PROPOSED — estrutura híbrida de mundo**

Um mundo/hub central conecta os dez reinos; cada reino possui áreas próprias exploráveis. A arquitetura de cenas deve permitir essa estrutura sem carregar o mundo inteiro simultaneamente (ver TECHNICAL_DESIGN.md, seção 14). Fast travel entre reinos respeita a progressão (CONFIRMED — existência; regras de desbloqueio OPEN).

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
- Sachê místico.
- Missões secundárias.
- Segredos.
- Eventos narrativos.

Os reinos devem ser distintos mecanicamente e visualmente, não apenas variações estéticas de um mesmo cenário.

# 4. Reinos dominados pelo terror

**Status: CONFIRMED — conceito; detalhes OPEN**

- Dois reinos apresentam maior dificuldade e estão dominados pelo terror.
- Cada um abriga um chefe diferente protegendo um sachê que estava em posse do antagonista.
- Derrotar esses chefes é a única forma de recuperar esses dois sachês.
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
Inimigos:                [ENEMIES.md]
Chefe:                   [BOSSES.md]
Sachê:                   [posição e proteção]
Puzzles:                 [LEVEL_DESIGN.md]
NPCs e missões:          [QUESTS.md]
Narrativa:               [eventos e revelações]
Conexões de mundo:       [acessos e fast travel]
```

# 8. Regras de manutenção

1. Não nomear reinos nem definir inspirações culturais definitivas sem aprovação.
2. A identidade de cada reino deve ser documentada antes da produção de assets.
3. A ameaça do antagonista deve crescer gradualmente através dos reinos; evitar apresentá-lo apenas no final.
