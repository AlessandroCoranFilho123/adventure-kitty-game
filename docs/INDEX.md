# Adventure Kitty — Índice de Documentos

> **Uma linha por documento: o que é + LER QUANDO.** O mapa de entrada do
> agente continua sendo o `AGENTS.md` (raiz); este índice evita abrir docs
> desnecessários. Regras completas: `docs/PROJECT_RULES.md`. Estado das
> decisões: `docs/decisions/DECISIONS.md` (+ `decisions.json` estruturado e
> `CANON_SUMMARY.md` só-canon, gerados por `tools/generate_decisions.py`).

## Núcleo (ler antes de qualquer mudança)

| Documento | Ler quando |
|---|---|
| `PROJECT_RULES.md` | Sempre, antes da primeira mudança — regras de comportamento, código, testes e Git |
| `PRODUCT_DEFINITION.md` | Para lembrar O QUE o produto é (visão — N34, 03/12/2026: jogo público e gratuito) |
| `SCOPE.md` | Antes de propor qualquer feature — limites, prioridades P0–P3, out of scope |
| `GDD.md` | Antes de mexer em gameplay/sistemas — funcionamento do jogo |
| `TECHNICAL_DESIGN.md` | Antes de mexer em arquitetura/código — decisões técnicas e estrutura |
| `ROADMAP.md` | Antes de planejar a próxima fase — gates de produção |
| `docs/decisions/DECISIONS.md` | Antes de decidir QUALQUER coisa — registro central CONFIRMED/PROPOSED/OPEN |
| `PENDING_DECISIONS.md` | Antes de implementar — nada daqui é implementado sem resposta do criador |

## Design do jogo

| Documento | Ler quando |
|---|---|
| `NARRATIVE.md` | Trabalhando história, arco, revelações, cutscenes |
| `CHARACTERS.md` | Trabalhando personagens (Neko, Sabu, Ryco, sábios) |
| `KINGDOMS.md` | Trabalhando os 10 reinos (nomes oficiais O25) |
| `CAMPAIGN_BEATS.md` | Trabalhando a sequência de eventos da campanha |
| `GAME_BALANCE.md` | Qualquer valor numérico — provisórios só em `scripts/core/combat_defaults.gd` |
| `LEVEL_DESIGN.md` | Trabalhando áreas, parkour, pontos de descanso |
| `ENEMIES.md` | Trabalhando inimigos comuns/minibosses |
| `BOSSES.md` | Trabalhando chefes (Ignis D21, caninos N27) |
| `ITEMS.md` | Trabalhando itens, baús, Crunchies (D14) |
| `QUESTS.md` | Trabalhando missões/objetivos (HUD e aba Missões) |
| `SKILL_TREE_DESIGN.md` | Trabalhando a árvore de habilidades (G51; §8 conflitos pendentes) |
| `UI_UX.md` | Trabalhando telas/interface (réplicas dos HTMLs do criador) |
| `ACCESSIBILITY.md` | Trabalhando acessibilidade (Q25, aba Acessibilidade) |
| `CONTROLS.md` | Trabalhando controles/remapeamento (PD-21 resolvida, D6 gamepad) |
| `GLOSSARY.md` | Termos canônicos (Crunchies, sachê, postura...) |

## Técnico

| Documento | Ler quando |
|---|---|
| `ARCHITECTURE_DECISIONS.md` | Mudanças de arquitetura — ADRs numerados |
| `COMBAT_GATE.md` | Antes de mexer em combate — gate formal do protótipo (PASS integral) |
| `TEST_PLAN.md` | Antes de validar — as 7 suítes e critérios |
| `SAVE_SCHEMA.md` | Trabalhando saves (v5; slots, .bak, corrupção) |
| `TECHNICAL_AUDIT.md` | Contexto de auditorias — log AK-xxx |
| `ENGINE_API.md` | Antes de usar API nativa não coberta pelos docs — dump/sonda da engine (verificado em 4.7.2) |
| `BLENDER_PIPELINE.md` | Gerando assets 3D via Blender (`tools/blender/lib_ak.py`) |
| `BLOCKBENCH_PIPELINE.md` | Gerando assets via Blockbench |
| `SPRITE_INTEGRATION_SPEC.md` | Contexto dos sprites de UI do criador (procedência PD-12) |

## Assets e licenças

| Documento | Ler quando |
|---|---|
| `ART_BIBLE.md` | Qualquer decisão visual (G39 cel shading WW = OFICIAL) |
| `AUDIO_BIBLE.md` | Qualquer decisão de áudio (buses Music/SFX/Ambience, D17 sem voz) |
| `ASSET_REGISTRY.md` | Antes de criar/usar/remover assets — registro e procedência (PD-30) |
| `THIRD_PARTY_LICENSES.md` | Antes de redistribuir ou integrar packs de terceiros |
| `TOOLBOX.md` | Antes de adotar QUALQUER ferramenta nova — estado/gate/licença por área (G55) |
| `asset_production/STYLE_GUIDE.md` | Produzindo arte nova (paletas, formas) |
| `asset_production/ASSET_BACKLOG.md` | Planejando produção de assets |
| `docs/licenses/assets-3d-pack/` | Licenças preservadas do pack 3D (PD-08) |

## Processo

| Documento | Ler quando |
|---|---|
| `CHANGELOG.md` | Registrando alterações documentais/build por data |
| `GLM_HANDOFF.md` | Iniciando/encerrando sessão multi-sessão do protocolo GLM |
| `WEBSITE_FUTURE_IMPROVEMENTS.md` | Trabalhando no site oficial (backlog separado do jogo) |

## Narrativa e decisões (subpastas)

| Documento | Ler quando |
|---|---|
| `narrative/OPENING_CUTSCENE.md` | Refazendo a cutscene de abertura (pendência separada) |
| `decisions/DECISIONS.md` | Fonte da verdade das decisões (editar aqui, nunca no JSON) |
| `decisions/decisions.json` | Consumo por agentes — GERADO, não editar |
| `decisions/CANON_SUMMARY.md` | Canon CONFIRMED compacto — GERADO, não editar |

## Arquivo (referência histórica — NÃO reanimar)

`archive/RELEASE_PLAN.md` · `archive/DIAGNOSTICO_VISUAL.md` ·
`archive/TECHNICAL_AUDIT_partes_arquivadas.md` ·
`archive/OPENING_CUTSCENE_cenas_v1.md` · `archive/GLM_REPORT_2026-11-20.md`

Conteúdo morto mantido para rastreabilidade. Ler SOMENTE sob referência
explícita de outro documento.
