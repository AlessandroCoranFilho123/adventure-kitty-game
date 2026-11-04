# Adventure Kitty — Changelog

> **Projeto:** Adventure Kitty
> **Formato:** alterações documentais e de build, por data
> **Versões de jogo:** semantic versioning proposto (RELEASE_PLAN.md 6)

---

## 2026-11-04

### Documentação

- Criados os documentos fundamentais do projeto (v1.0): `PRODUCT_DEFINITION.md`, `GDD.md`, `SCOPE.md`, `PROJECT_RULES.md`, `ROADMAP.md`, `TECHNICAL_DESIGN.md`.
- Criados os documentos complementares: `NARRATIVE.md`, `CHARACTERS.md`, `KINGDOMS.md`, `ART_BIBLE.md`, `AUDIO_BIBLE.md`, `GAME_BALANCE.md`, `LEVEL_DESIGN.md`, `ENEMIES.md`, `BOSSES.md`, `ITEMS.md`, `QUESTS.md`, `UI_UX.md`, `ACCESSIBILITY.md`, `TEST_PLAN.md`, `ASSET_REGISTRY.md`, `THIRD_PARTY_LICENSES.md`, `RELEASE_PLAN.md`, `ARCHITECTURE_DECISIONS.md`.
- Criado o registro central de decisões: `decisions/DECISIONS.md`.
- Criado `AGENTS.md` (instruções para agentes de IA) e `.agents/skills/adventure-kitty/SKILL.md`.
- Atualizado `ROADMAP.md` (marcados como concluídos os documentos existentes da Fase 0).
- Atualizado `PRODUCT_DEFINITION.md` e `TECHNICAL_DESIGN.md`: status da engine elevado para CONFIRMED após verificação do binário Godot 4.7.2.stable.official no ambiente.
- Criado `README.md` raiz.

### Ambiente e protótipo

- Inicializado repositório Git do projeto (ADR-010) e criado `.gitignore`.
- Criado projeto Godot 4.7.2 (renderizador Compatibility proposto, 640×360 provisório, nearest, stretch canvas_items).
- Implementado protótipo técnico: movimento em oito direções, câmera, colisões, ataque básico, bloqueio, parry, parry perfeito, esquiva com i-frames, postura (jogador e inimigo), quebra de postura, inimigo de teste com telegraph, arena de testes e HUD provisória.
- Arquitetura de combate: componentes de vida/postura, hitbox/hurtbox e `CombatResolver` central (ADR-005).
- Gerados placeholders de áudio sintéticos para feedback de combate (registrados em ASSET_REGISTRY.md).
- Harness de testes nativo headless (`tests/run_tests.gd`) com testes unitários de postura e regras de combate.

## 2026-11-04 — Atualização 2 (plataforma, arte, apresentação)

### Decisão de plataforma (criador)

- **Plataforma mínima: Windows 10 22H2 ou superior** (ADR-011). Windows 7/8/8.1 fora do escopo; compatibilidade adicional só com aprovação. Validação em hardware pendente.
- Atualizados: PRODUCT_DEFINITION, SCOPE, TECHNICAL_DESIGN, PROJECT_RULES, RELEASE_PLAN, decisions/DECISIONS (T3, O24), ARCHITECTURE_DECISIONS (ADR-011; nota no ADR-003).
- Inconsistência registrada: site ainda anuncia Windows 7 — página deve ser atualizada (RELEASE_PLAN §4).

### Arte e apresentação

- Pixel art gerada programaticamente (`tools/asset_generation/generate_sprites.py`): Neko (8 direções × 13 linhas com espada embutida), Sabu, inimigo de teste, tiles de grama/pedra e rocha — registrados em ASSET_REGISTRY.
- Sprites integrados ao player, inimigo e arena (animações por estado; seleção de frame por direção/ângulo).
- **Tela inicial** (`scenes/main/main_menu.tscn`): título, botões iniciar/sair com navegação por teclado/controle; cena principal do projeto.
- **Sistema de cutscene** provisório (`scenes/cinematics/intro_cutscene.tscn`): sequência de texto com typewriter, retratos, letterbox, avanço (J/E/Enter) e skip (ESC). Roteiro demonstrativo baseado apenas na premissa oficial — não é canon; produção definitiva depende de roteiro aprovado.
- Fluxo: menu → cutscene (pulável) → arena → ESC volta ao menu.
- Validação completa reaplicada: import, testes unitários, smoke de combate, runs headless de menu/cutscene/arena — sem erros.
