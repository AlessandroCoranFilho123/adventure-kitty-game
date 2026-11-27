# AGENTS.md — Adventure Kitty

Instruções práticas para qualquer agente de IA trabalhando neste projeto. As regras completas estão em `docs/PROJECT_RULES.md` — este arquivo é o mapa de entrada, não uma cópia do GDD.

## Identidade do projeto

- **Adventure Kitty** — jogo de ação-aventura **3D em terceira pessoa** de **uso pessoal do criador (D15/A4)**, single-player, offline (migração definitiva 2D→3D em 05/11/2026 — ADR-012; DECISIONS.md G12).
- **Engine:** Godot 4.7.2 Stable (verificada: `4.7.2.stable.official`). **Linguagem:** GDScript com tipagem estática.
- **Plataforma:** Windows x64. **Idioma inicial:** pt-BR. **Orçamento:** R$ 0,00. **Prazo:** nenhum.
- **Protagonista:** Neko (gato laranja antropomórfico, espada, facing contínuo em 3D).
- **Câmera:** third-person atrás de Neko, controle livre na exploração, lock-on nos combates (referência de experiência: Sekiro, com identidade própria).
- **Mecânica central:** postura + parry perfeito (parry perfeito não consome a postura de Neko e reduz a do inimigo — regra preservada da migração).
- **Estrutura:** 10 reinos, 10 sachês místicos (N25/Q13 — Kirigakure e Zuleida sem sachê; Skalheim com dois; chefes de Kirigakure/Zuleida protegem habilidade e equipamento), 2 reinos do terror, antagonista no último reino.
- **Estilo visual 3D:** cel shading Wind Waker (G39 — CONFIRMED); pipeline Blender + Blockbench ativo (Fase 4 concluída).

## Hierarquia de documentos

Ler antes de modificar qualquer coisa, na ordem:

1. `docs/PROJECT_RULES.md` — regras obrigatórias de comportamento, código, testes e Git.
2. `docs/PRODUCT_DEFINITION.md` — o que o produto é.
3. `docs/SCOPE.md` — limites e prioridades.
4. `docs/GDD.md` — funcionamento do jogo.
5. `docs/TECHNICAL_DESIGN.md` — arquitetura.
6. `docs/decisions/DECISIONS.md` — registro central de decisões (CONFIRMED/PROPOSED/OPEN).
7. Documentos específicos: NARRATIVE, CHARACTERS, KINGDOMS, ART_BIBLE, AUDIO_BIBLE, GAME_BALANCE, LEVEL_DESIGN, ENEMIES, BOSSES, ITEMS, QUESTS, UI_UX, ACCESSIBILITY, TEST_PLAN, ASSET_REGISTRY, THIRD_PARTY_LICENSES, ARCHITECTURE_DECISIONS, CHANGELOG, CONTROLS, GLOSSARY, CAMPAIGN_BEATS, SAVE_SCHEMA, SKILL_TREE_DESIGN, COMBAT_GATE, PENDING_DECISIONS, ENGINE_API, P24-archive.
8. Mapa com "ler quando" de cada documento: `docs/INDEX.md`. Conteúdo morto fica em `docs/archive/` (referência histórica — não reanimar) e está listado em `.agentignore` na raiz: agentes não leem archive/, `build/`, `.godot/` nem binários de assets por padrão.
9. Context7 (MCP em `.zcode/config.json`): docs de bibliotecas externas via `query-docs`. O projeto tem repository ID próprio no context7.com (`6fc573dde9684532`); ao consultar, usar o libraryId no formato `/owner/repo` que o context7.com exibir para esse ID (formato verificado exigido pela ferramenta; o repositório ainda não respondia em 27/11/2026 — provavelmente pendente de indexação). **Site do projeto (Docs7):** o `context7-admin` (config do USUÁRIO, https://admin.mcp.context7.com/mcp) expõe docs7_connect_repository/docs7_deploy — o login OAuth é do criador (Settings → MCP → context7-admin → Authenticate); numa sessão futura com o admin conectado: conectar o repositório ao site `6fc573dde9684532` e rodar deploy (docs7_get_deployment com wait).

Divergência entre documentos: registrar, não resolver silenciosamente (PROJECT_RULES.md 2).
- **Regra permanente:** toda instrução do criador vira atualização documental na MESMA rodada.

## Regras de decisão

- Estados de decisão: `CONFIRMED`, `PROPOSED`, `OPEN`, `BLOCKED`, `DEPRECATED` (+ `IMPLEMENTED`/`OUT OF SCOPE` em PROJECT_RULES.md 3.2).
- Não transformar sugestão em requisito, proposta em canon ou valor provisório em definitivo.
- Não inventar narrativa, nomes de reinos, personagens, valores de balanceamento nem requisitos mínimos de hardware.
- Valores provisórios de protótipo: permitidos apenas centralizados em `scripts/core/combat_defaults.gd` e marcados (GAME_BALANCE.md 4).
- Decisões novas entram em `docs/decisions/DECISIONS.md`.

## Código

- Tipar variáveis, parâmetros e retornos; sem números mágicos; valores de balanceamento centralizados.
- Composição antes de herança; sinais para eventos desacoplados; sem autoloads desnecessários; sem scripts gigantes.
- Combate: regras compartilhadas no `CombatResolver` (agnóstico de dimensão); nunca duplicar a regra do parry perfeito por entidade.
- Espacialidade 3D: `CharacterBody3D` para personagens, `Area3D` para hitbox/hurtbox (`Hitbox3D`), `Camera3D` + `SpringArm3D` para a câmera, movimento relativo à câmera; usar capacidades nativas da Godot antes de sistemas próprios.
- Não recriar sistemas nativos da Godot sem justificativa.

## Validação obrigatória

```bash
# 1. Import/parsing (do diretório do projeto)
godot --headless --path . --import
# 2. Testes unitários (regras de combate/postura — agnósticas de dimensão)
godot --headless --path . --script res://tests/run_tests.gd
# 3. Smoke do protótipo 3D (movimento, câmera, lock-on, combate espacial)
godot --headless --path . --script res://tests/smoke_proto3d.gd
# 4. Fluxo de Novo Jogo (aceitação — menu → cutscene → casa → combate)
godot --headless --path . res://tests/smoke_newgame_flow.tscn
# 5. Execução headless da cena principal (verificar AUSÊNCIA de "SCRIPT ERROR")
godot --headless --path . --quit-after 300
```

Não afirmar que algo foi testado sem executar. Playtest manual continua obrigatório para sensação de combate (TEST_PLAN.md).

## Git

- Repositório no diretório do projeto (ADR-010). Commits coerentes com tipos: feat, fix, refactor, perf, test, docs, art, audio, build.
- Não fazer push sem autorização explícita. Não reescrever histórico. Não commitar `.godot/`, caches, saves de teste ou segredos.
- Trabalho paralelo por agentes: `git worktree` próprio por sessão (PROJECT_RULES 9.3). `.gitattributes` marca binários; LFS não é usado. CI espelha a validação headless (`.github/workflows/validate.yml`).
- Revisar o diff antes de commitar; não incluir mudanças não relacionadas.

## Proibições rápidas

- Não reescrever arquivos inteiros sem necessidade; não deletar trabalho válido; não refatorar fora do escopo da tarefa.
- Não implementar mecânicas não aprovadas (machado, crafting, postura final sem protótipo). Cura (G18/Q5), traversal (G32), pulo e corrida (G37/G47) estão CONFIRMED e implementados.
- Não decidir o estilo visual 3D nem produzir arte final sem decisão do criador (O26); placeholders legíveis apenas.
- Não produzir chefes/reinos antes da validação do combate 3D (gates do ROADMAP.md).
- Não adicionar dependências pagas ou sem avaliação de licença (orçamento zero).
- Não reanimar a implementação 2D: ela é referência histórica (histórico Git), não código ativo.

## Backlog do site oficial

Durante qualquer tarefa, observe e registre oportunidades de melhoria para o site
oficial do jogo em `docs/WEBSITE_FUTURE_IMPROVEMENTS.md` (regras e estados no próprio
documento). Não interrompa a tarefa para implementá-las; cite itens novos no relatório.
Não misture esse backlog com o backlog de desenvolvimento do jogo.

## Ao terminar uma tarefa

Relatório conforme PROJECT_RULES.md 14: alterações, arquivos, decisões, testes executados e resultados, problemas conhecidos, pendências, impacto na documentação e hash do commit.
