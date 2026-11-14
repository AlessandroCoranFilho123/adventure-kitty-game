# Adventure Kitty — Bosses

> **Projeto:** Adventure Kitty
> **Documento:** Bosses
> **Versão:** 1.0
> **Última atualização:** 13/11/2026
> **Status:** Filosofia confirmada + identidades indefinidas
> **Referências:** GDD.md, KINGDOMS.md, NARRATIVE.md, GAME_BALANCE.md

---

# 1. Objetivo

Este documento define as regras de chefes de Adventure Kitty. Nenhum chefe foi criado; a produção de chefes só deve começar após a validação do protótipo de combate.

# 2. Filosofia

**Status: CONFIRMED**

- Um chefe **não** é um inimigo com mais vida: deve testar mecânicas ensinadas ou desenvolvidas em seu reino.
- Cada chefe deve ter identidade visual própria, padrões distintos, telegraphs claros e feedback específico.
- Chefes devem exigir observação e adaptação.
- Fases adicionais somente quando justificadas.
- Janelas de recuperação e oportunidades de punição devem existir e ser legíveis.
- O confronto deve ser aprendível: mortes devem resultar em compreensão, não em frustração aleatória.

# 3. Estrutura padrão de chefe

Todo chefe deve definir:

- Identidade visual e contextual.
- Arena dedicada.
- Introdução/apresentação.
- Padrões de ataque com telegraphs.
- Fases, quando aplicável.
- Mecânica distintiva.
- Janelas de recuperação.
- Reações a dano e a parry perfeito.
- Sequência de derrota.
- Recompensas.
- Consequências narrativas.

# 4. Tipos de chefe

## 4.1. Chefes de reino (obrigatórios)

**Status: CONFIRMED — conceito; identidades OPEN**

- ~~Cada reino terá um chefe principal associado à obtenção do sachê.~~ **Q13 (12/11/2026): Kirigakure (1º) e Zuleida (4º) NÃO têm sachê** — seus chefes protegem, um uma habilidade e o outro um equipamento. **A6 (12/11/2026): o chefe de Kirigakure é Ignis, a Chama Profanada — protege uma habilidade (a da árvore de Espada); demais atributos OPEN. Zuleida: qual equipamento OPEN (PD-09 remanescente)** Os sachês recuperáveis de chefes ficam nos demais reinos e nos 2 subordinados de Ryco.
- Dificuldade compatível com a progressão esperada do jogador naquele ponto da campanha.

## 4.2. Chefes dos reinos dominados pelo terror

**Status: CONFIRMED — conceito; identidades OPEN**

- Dois chefes diferentes, em dois reinos distintos, mais difíceis e dominados pelo terror.
- Cada um protege um sachê reunido pelo antagonista.
- Neko precisa derrotá-los para recuperar os sachês.
- Devem representar desafios especialmente difíceis dentro da curva da campanha.

## 4.3. Chefes opcionais

**Status: CONFIRMED**

- Existirão chefes opcionais.
- Recompensas: melhorias permanentes de vida (corações — O5). *(Sem atributo de defesa.)*
- Não são obrigatórios para concluir a campanha.
- Balanceamento (GAME_BALANCE.md): quem os enfrenta deve ser recompensado; quem os ignora ainda conclui o jogo; a dificuldade não pode exigir as melhorias opcionais; as recompensas não podem tornar o restante da campanha trivial.
- **OPEN:** quantidade, locação e valores das recompensas.

## 4.4. Antagonista (confronto final)

**Status: CONFIRMED — conceito; identidade OPEN**

- O último sachê permanece com o antagonista no último reino.
- O confronto final deve considerar a história dos sachês, a evolução de Neko, as revelações narrativas e o domínio das mecânicas.
- Identidade, fases e mecânicas definitivas: indefinidas.

# 5. Interação com o sistema de combate

**Status: CONFIRMED — regras**

- Chefes possuem postura, com comportamento possivelmente distinto dos inimigos comuns (valores e regras OPEN).
- Parry perfeito contra chefes segue a regra confirmada: sem consumo de postura de Neko; dano de postura ao chefe.
- Quebra de postura de chefe não pode permitir derrota por sequência única injusta (regras específicas de chefe a definir).
- Ataques não bloqueáveis e não parryáveis, quando existirem, devem ser telegraphados de forma inequívoca.
- **Alerta vermelho (R2 — caso 4 do COMBAT_GATE, 12/11/2026):** reservado aos **ataques fortes de chefes/minibosses**; ataques de inimigos comuns não o usam e não há som por ataque (regra espelhada em ENEMIES §5).

# 6. Portão de produção

**Status: CONFIRMED**

- Nenhum chefe entra em produção antes da validação do protótipo de combate.
- O primeiro chefe real entra na Vertical Slice, após o protótipo aprovado.

# 7. Catálogo

Fichas de chefes serão criadas conforme os reinos forem desenvolvidos. Estrutura de ficha: identidade, arena, padrões por fase, telegraphs, recompensas e ligação narrativa.

# 8. Regras de manutenção

1. Alterações nas regras de postura/parry devem verificar impacto nos chefes definidos.
2. A identidade dos dois chefes protetores depende da definição dos reinos dominados pelo terror (KINGDOMS.md).
3. Não definir valores numéricos de chefes sem playtest.

## Nota da migração 3D (05/11/2026 — ADR-012)

Arenas de chefe em 3D devem considerar: espaço para a câmera third-person orbitar sem clipping (SpringArm3D), legibilidade de telegraphs com lock-on ativo, distâncias de ataque coerentes com o enquadramento e posicionamento que permita flanquear. Nenhuma ficha de chefe é criada antes da validação do protótipo 3D de combate (gate mantido).
