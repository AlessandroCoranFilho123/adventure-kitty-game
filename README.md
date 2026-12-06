# Adventure Kitty

[![validate](https://github.com/AlessandroCoranFilho123/adventure-kitty-game/actions/workflows/validate.yml/badge.svg)](https://github.com/AlessandroCoranFilho123/adventure-kitty-game/actions/workflows/validate.yml)

Jogo de ação-aventura **3D em terceira pessoa**, single-player e offline, em desenvolvimento com **Godot 4.7.2**. Neko, um gato laranja antropomórfico, atravessa dez reinos em busca de dez sachês místicos capazes de conceder um desejo. O combate gira em torno de **postura e parry perfeito**; a câmera fica atrás do personagem na exploração e trava no inimigo (lock-on) nas lutas. Direção visual: **cel shading** inspirado em *The Legend of Zelda: The Wind Waker* (G39).

> **Status:** protótipo 3D funcional — Kirigakure jogável de ponta a ponta (menu → abertura → casa → vila → arena), com save v6, três slots, mapas, fast travel e combate de postura/parry. Em desenvolvimento, sem prazo definido.

**Público e gratuito (N34)** — sem venda, microtransações ou anúncios.

## Requisitos

| Categoria | Requisito |
|---|---|
| **Definido** | Windows 10 22H2 ou superior (x64) — Windows 7/8/8.1 não são suportados (ADR-011) |
| **Estimado** | GPU compatível com OpenGL 3.3 (renderizador Compatibility — ADR-003); meta de 60 FPS |
| **Testado** | validação em hardware real ainda pendente (O24) — os requisitos estimados podem mudar |

## Como executar

Ainda não há build exportado. Por enquanto, o projeto roda pelo editor/engine:

1. Instale o [Godot 4.7.2 Stable](https://godotengine.org/download).
2. Abra `project.godot` no editor ou execute na raiz do projeto:

```bash
godot --path .
```

A cena principal é o menu (`scenes/ui3d/main_menu.tscn`); o fluxo é novo jogo → cutscene → casa → vila → arena. Para abrir direto na casa:

```bash
godot --path . res://scenes/world/house.tscn
```

## Testes

```bash
# Regras de combate/postura (agnósticas de dimensão)
godot --headless --path . --script res://tests/run_tests.gd

# Smoke do protótipo 3D (movimento, câmera, lock-on, combate espacial)
godot --headless --path . --script res://tests/smoke_proto3d.gd

# Fluxo de Novo Jogo (menu → cutscene → casa → combate)
godot --headless --path . res://tests/smoke_newgame_flow.tscn
```

> No Windows, use `godot_console.exe` nos comandos headless; o `godot.exe` é a variante GUI e não bloqueia o terminal.

## Estrutura

```text
AGENTS.md                  instruções para agentes de IA
docs/                      documentação completa do projeto
docs/decisions/            registro central de decisões
assets/                    arte, áudio, fontes e shaders
scenes/ scripts/           projeto Godot (protótipo 3D)
tests/                     harness de testes nativo
tools/                     scripts de apoio (Blender, geração, validação)
.github/workflows/         CI (import, testes, registro de decisões, links e lint)
```

## Documentação

- [`docs/GDD.md`](docs/GDD.md) — o que o jogo é, limites/prioridades e funcionamento.
- [`docs/TECHNICAL_DESIGN.md`](docs/TECHNICAL_DESIGN.md) — arquitetura.
- [`docs/decisions/DECISIONS.md`](docs/decisions/DECISIONS.md) — registro central de decisões.
- [`docs/INDEX.md`](docs/INDEX.md) — mapa de todos os documentos.
- Espelho público dos docs (Context7/llms.txt): <https://adventure-kitty.vercel.app/llms.txt>.

## Licenças e créditos

- **Código:** MIT — ver [`LICENSE`](LICENSE).
- **Assets do criador:** CC0 1.0 (PD-42), conforme a nota em `LICENSE`.
- **Terceiros:** licenças e atribuições completas em [`docs/THIRD_PARTY_LICENSES.md`](docs/THIRD_PARTY_LICENSES.md) — inclui Godot (MIT), fontes Cinzel/Nunito Sans (SIL OFL 1.1) e packs CC0 (Quaternius, Kenney e Nobiax).
- **Contribuições:** o projeto é pessoal do criador; sugestões são bem-vindas, mas o rumo criativo é dele.

Site oficial: <https://adventure-kitty.vercel.app/> · Repositório: <https://github.com/AlessandroCoranFilho123/adventure-kitty-game>

© 2026 Alessandro Coran Filho.
