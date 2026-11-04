# AGENTS.md — Adventure Kitty

Instruções práticas para qualquer agente de IA trabalhando neste projeto. As regras completas estão em `docs/PROJECT_RULES.md` — este arquivo é o mapa de entrada, não uma cópia do GDD.

## Identidade do projeto

- **Adventure Kitty** — jogo comercial de ação-aventura 2D top-down em pixel art, single-player, offline.
- **Engine:** Godot 4.7.2 Stable (verificada: `4.7.2.stable.official`). **Linguagem:** GDScript com tipagem estática.
- **Plataforma:** Windows x64. **Idioma inicial:** pt-BR. **Orçamento:** R$ 0,00. **Prazo:** nenhum.
- **Protagonista:** Neko (gato laranja antropomórfico, espada, combate em 8 direções).
- **Mecânica central:** postura + parry perfeito (parry perfeito não consome a postura de Neko e reduz a do inimigo).
- **Estrutura:** 10 reinos, 10 sachês místicos (1 por reino), 2 reinos do terror, antagonista no último reino.

## Hierarquia de documentos

Ler antes de modificar qualquer coisa, na ordem:

1. `docs/PROJECT_RULES.md` — regras obrigatórias de comportamento, código, testes e Git.
2. `docs/PRODUCT_DEFINITION.md` — o que o produto é.
3. `docs/SCOPE.md` — limites e prioridades.
4. `docs/GDD.md` — funcionamento do jogo.
5. `docs/TECHNICAL_DESIGN.md` — arquitetura.
6. `docs/decisions/DECISIONS.md` — registro central de decisões (CONFIRMED/PROPOSED/OPEN).
7. Documentos específicos: NARRATIVE, CHARACTERS, KINGDOMS, ART_BIBLE, AUDIO_BIBLE, GAME_BALANCE, LEVEL_DESIGN, ENEMIES, BOSSES, ITEMS, QUESTS, UI_UX, ACCESSIBILITY, TEST_PLAN, ASSET_REGISTRY, THIRD_PARTY_LICENSES, RELEASE_PLAN, ARCHITECTURE_DECISIONS, CHANGELOG.

Divergência entre documentos: registrar, não resolver silenciosamente (PROJECT_RULES.md 2).

## Regras de decisão

- Estados de decisão: `CONFIRMED`, `PROPOSED`, `OPEN`, `BLOCKED`, `DEPRECATED` (+ `IMPLEMENTED`/`OUT OF SCOPE` em PROJECT_RULES.md 3.2).
- Não transformar sugestão em requisito, proposta em canon ou valor provisório em definitivo.
- Não inventar narrativa, nomes de reinos, personagens, valores de balanceamento nem requisitos mínimos de hardware.
- Valores provisórios de protótipo: permitidos apenas centralizados em `scripts/core/combat_defaults.gd` e marcados (GAME_BALANCE.md 4).
- Decisões novas entram em `docs/decisions/DECISIONS.md`.

## Código

- Tipar variáveis, parâmetros e retornos; sem números mágicos; valores de balanceamento centralizados.
- Composição antes de herança; sinais para eventos desacoplados; sem autoloads desnecessários; sem scripts gigantes.
- Combate: regras compartilhadas no `CombatResolver`; nunca duplicar a regra do parry perfeito por entidade.
- Não recriar sistemas nativos da Godot sem justificativa.

## Validação obrigatória

```bash
# 1. Import/parsing (do diretório do projeto)
godot --headless --path . --import
# 2. Testes unitários
godot --headless --path . --script res://tests/run_tests.gd
# 3. Smoke de combate (cadeia completa em cena real)
godot --headless --path . --script res://tests/smoke_combat.gd
# 4. Execução headless da cena principal (verificar AUSENCIA de "SCRIPT ERROR" no log)
godot --headless --path . --quit-after 300
```

Não afirmar que algo foi testado sem executar. Playtest manual continua obrigatório para sensação de combate (TEST_PLAN.md).

## Git

- Repositório no diretório do projeto (ADR-010). Commits coerentes com tipos: feat, fix, refactor, perf, test, docs, art, audio, build.
- Não fazer push sem autorização explícita. Não reescrever histórico. Não commitar `.godot/`, caches, saves de teste ou segredos.
- Revisar o diff antes de commitar; não incluir mudanças não relacionadas.

## Proibições rápidas

- Não reescrever arquivos inteiros sem necessidade; não deletar trabalho válido; não refatorar fora do escopo da tarefa.
- Não implementar mecânicas não aprovadas (cura, consumíveis, machado, crafting, postura final sem protótipo).
- Não produzir chefes/reinos antes da validação do combate (gates do ROADMAP.md).
- Não adicionar dependências pagas ou sem avaliação de licença (orçamento zero).

## Ao terminar uma tarefa

Relatório conforme PROJECT_RULES.md 14: alterações, arquivos, decisões, testes executados e resultados, problemas conhecidos, pendências, impacto na documentação e hash do commit.
