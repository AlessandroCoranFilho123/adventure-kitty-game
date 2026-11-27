# Adventure Kitty

Jogo de ação-aventura 3D em terceira pessoa, single-player e offline, com câmera atrás de Neko, controle livre de câmera e lock-on em combate (ADR-012). Neko, um gato antropomórfico laranja, atravessa dez reinos em busca de dez sachês místicos capazes de conceder um desejo — em uma jornada com combate baseado em postura e parry perfeito, inspiração de exploração em Zelda: A Link to the Past e densidade visual referenciada em Eastward.

> **Status:** protótipo 3D funcional (Kirigakure completa, save v5, combate postura/parry). Em desenvolvimento, sem prazo definido.

- **Engine:** Godot 4.7.2 Stable · **Linguagem:** GDScript (tipagem estática) · **Plataforma:** Windows x64
- **Site:** https://adventure-kitty.vercel.app/ (vitrine pessoal — D15/P28)
- **Documentação:** veja [`docs/`](docs/) — comece por `docs/PRODUCT_DEFINITION.md` e `docs/PROJECT_RULES.md`.
- **Decisões:** registro central em [`docs/decisions/DECISIONS.md`](docs/decisions/DECISIONS.md).

## Estrutura

```text
AGENTS.md                  instruções para agentes de IA
docs/                      documentação completa do projeto
docs/decisions/            registro central de decisões
.agents/skills/            skill de projeto (adventure-kitty)
scenes/ scripts/           projeto Godot (protótipo técnico)
assets/audio/sfx/          placeholders de áudio sintéticos
tests/                     harness de testes nativo
```

## Executar

Abra o projeto em Godot 4.7.2 e execute a cena principal, ou via linha de comando:

```bash
godot --path .
# (a cena principal é o menu; o fluxo novo jogo → cutscene → casa → arena)
# Fluxo alternativo direto (pulando o menu):
# godot --path . res://scenes/world/house.tscn
```

## Testes

```bash
godot --headless --path . --script res://tests/run_tests.gd
```

## Licenças

Godot Engine sob licença MIT — avisos incluídos na distribuição (ver `docs/THIRD_PARTY_LICENSES.md`). Assets do jogo: proveniência registrada em `docs/ASSET_REGISTRY.md`.

© 2026 Alessandro Coran Filho. Todos os direitos reservados.
