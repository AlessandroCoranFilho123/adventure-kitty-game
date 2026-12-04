# Adventure Kitty — Quests

> **Projeto:** Adventure Kitty
> **Documento:** Quests — REDUZIDO em 04/12/2026 (catálogo vazio; texto integral na tag `docs-pre-cleanup` e no git log)
> **Status:** Estrutura confirmada + conteúdo indefinido — nada a implementar ainda
> **Referências:** GDD.md, NARRATIVE.md, ITEMS.md, KINGDOMS.md

# 1. Regras confirmadas

- **Tipos de missão (CONFIRMED):** principais (progressão dos sachês e das revelações narrativas) e secundárias (exploração e NPCs).
- Missões secundárias podem conceder Crunchies, equipamentos, itens e ferramentas; **algumas ferramentas especiais de exploração serão recompensas de missões secundárias, não itens de loja** (CONFIRMED).
- Missões principais identificam ao jogador: objetivo atual, local relacionado, etapas concluídas e próxima ação.
- Diretrizes (CONFIRMED): propósito claro e recompensa coerente; evitar coleta repetitiva sem contexto; log de missões opcional de consultar, nunca obrigatório para entender o objetivo.
- Toda missão nova exige ficha completa antes da implementação (ID `quest_xxx`; tipo; reino/área; pré-requisitos; objetivos; recompensas; NPCs; diálogos; integração narrativa).
- Ferramentas obtidas por missão registram-se em ITEMS.md; recompensas de missão fazem parte do balanceamento econômico (GAME_BALANCE.md).

# 2. Pendente

- Requisitos técnicos do gerenciador de missões (data-driven, estados por missão, objetivos sequenciais/paralelos, persistência no save, integração com diálogos/NPCs/eventos): **PROPOSED** — texto integral no histórico Git; começar pelo mínimo que suporte a Vertical Slice.
- Catálogo: vazio; as missões serão especificadas conforme os reinos forem desenvolvidos.
