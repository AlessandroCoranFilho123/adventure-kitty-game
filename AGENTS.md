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
2. `docs/GDD.md` — o que o produto é, limites/prioridades (§36) e funcionamento do jogo (absorve PRODUCT_DEFINITION e SCOPE — Fase 4 do plano de docs).
3. `docs/TECHNICAL_DESIGN.md` — arquitetura.
4. `docs/decisions/DECISIONS.md` — registro central de decisões (CONFIRMED/PROPOSED/OPEN).
5. Documentos específicos: NARRATIVE, CHARACTERS (com glossário §8), KINGDOMS (com matriz da campanha §8), ART_BIBLE, AUDIO_BIBLE, GAME_BALANCE, LEVEL_DESIGN, ENEMIES_AND_BOSSES, ITEMS, QUESTS, UI_UX (com spec de sprites §12), CONTROLS_AND_ACCESSIBILITY, TEST_PLAN (com o gate de combate como §4.1), ASSET_REGISTRY, THIRD_PARTY_LICENSES, ARCHITECTURE_DECISIONS, CHANGELOG, SAVE_SCHEMA, SKILL_TREE_DESIGN, PENDING_DECISIONS, ENGINE_API, release/DISTRIBUTION, release/WEBSITE, P24-archive.
6. Mapa com "ler quando" de cada documento: `docs/INDEX.md`. Conteúdo morto fica em `docs/archive/` (referência histórica — não reanimar) e está listado em `.agentignore` na raiz: agentes não leem archive/, `build/`, `.godot/` nem binários de assets por padrão.
7. Context7 (MCP em `.zcode/config.json`): docs de bibliotecas externas via `query-docs`. **Docs do projeto no Context7 (G56):** libraryId `/llmstxt/adventure-kitty_vercel_app_llms_txt` — 37 documentos publicados em https://adventure-kitty.vercel.app/llms.txt (espelho público de `docs/`, sem `archive/`). Após editar documentação no jogo: publicar o espelho (copiar `docs/` para o repo do site + push → Vercel) e refrescar a fonte no Context7 (limite de 10 dias entre refreshes). O caminho Docs7 (site `6fc573dde9684532`) foi DESCARTADO — exigia Docs7 Pro pago; o repositório do jogo é público desde 05/12/2026 (N34; PD-12/PD-30 resolvidas).

Divergência entre documentos: registrar, não resolver silenciosamente (PROJECT_RULES.md 2).

**5 regras permanentes de documentação (PROJECT_RULES §2.1):** (1) um fato, um dono;
(2) docs de estado descrevem só o presente — sem riscados/banners/supersession;
(3) DECISIONS é append-only e é o único lugar de "antes/depois";
(4) não documentar o que não existe;
(5) gerar o que der para gerar a partir do código — apenas PROPOR, nunca implementar sem aprovação.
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

> **Windows:** use `godot_console.exe` no lugar de `godot` nos comandos acima — o `godot.exe` do WinGet é a variante GUI e o PowerShell retorna antes do término (exit code vazio).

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
oficial do jogo em `docs/release/WEBSITE.md` (regras e estados no próprio
documento). Não interrompa a tarefa para implementá-las; cite itens novos no relatório.
Não misture esse backlog com o backlog de desenvolvimento do jogo.

## Ao terminar uma tarefa

Relatório conforme PROJECT_RULES.md 14: alterações, arquivos, decisões, testes executados e resultados, problemas conhecidos, pendências, impacto na documentação e hash do commit.
