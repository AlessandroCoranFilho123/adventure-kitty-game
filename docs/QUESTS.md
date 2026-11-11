# Adventure Kitty — Quests

> **Projeto:** Adventure Kitty
> **Documento:** Quests
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Estrutura confirmada + conteúdo indefinido
> **Referências:** GDD.md, NARRATIVE.md, ITEMS.md, KINGDOMS.md

---

# 1. Objetivo

Este documento define o sistema e a estrutura de missões de Adventure Kitty. Nenhuma missão específica foi escrita ainda.

# 2. Tipos de missão

**Status: CONFIRMED — tipos; conteúdo OPEN**

| Tipo | Função |
|---|---|
| Missões principais | Conduzem a narrativa e a progressão pelos dez reinos |
| Missões secundárias | Recompensam exploração e envolvimento com NPCs |

## 2.1. Missões secundárias

- Podem conceder: Crunchies, equipamentos, itens, ferramentas de exploração e outras recompensas aprovadas.
- **CONFIRMED:** algumas ferramentas especiais de exploração serão recompensas de missões secundárias, não itens de loja.
- **OPEN:** quantidade de missões, distribuição por reino e conteúdo específico.

## 2.2. Missões principais

- Devem permitir identificar ao jogador: objetivo atual, local relacionado, etapas concluídas e próxima ação necessária.
- Ligadas diretamente à progressão dos sachês e às revelações narrativas (NARRATIVE.md).

# 3. Sistema de missões

**Status: PROPOSED — requisitos técnicos**

O gerenciador de missões deverá suportar:

- Definições data-driven com IDs estáveis (`quest_...`).
- Estados por missão: não iniciada, ativa, etapa em curso, concluída, falhável (quando aplicável).
- Objetivos sequenciais e paralelos.
- Recompensas aplicáveis (Crunchies, itens, equipamentos, ferramentas, melhorias).
- Persistência no save (missões ativas e concluídas).
- Integração com diálogos, NPCs e eventos de mundo.
- Registro no log de missões da interface (UI_UX.md).

Não criar um sistema genérico de missões mais complexo que a necessidade real: começar pelo mínimo que suporte a Vertical Slice e expandir com justificativa.

# 4. Diretrizes de design

**Status: CONFIRMED — diretrizes**

- Missões devem ter propósito claro e recompensa coerente.
- Evitar missões de coleta repetitivas sem contexto.
- Missões secundárias devem incentivar exploração e uso das mecânicas.
- O log de missões deve ser opcional de consultar, não obrigatório para entender o objetivo atual.

# 5. Catálogo

As missões serão especificadas conforme os reinos forem desenvolvidos. Estrutura de ficha de missão:

```text
ID:                  quest_xxx
Tipo:                principal | secundária
Reino/área:          ...
Pré-requisitos:      ...
Objetivos:           ...
Recompensas:         ...
NPCs envolvidos:     ...
Diálogos:            ...
Integração narrativa: ...
```

# 6. Regras de manutenção

1. Toda missão nova exige ficha completa antes da implementação.
2. Ferramentas de exploração obtidas por missão devem estar registradas em ITEMS.md.
3. Recompensas de missão fazem parte do balanceamento econômico (GAME_BALANCE.md).
