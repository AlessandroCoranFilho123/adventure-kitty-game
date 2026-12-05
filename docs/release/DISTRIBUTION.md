# Adventure Kitty — Distribuição

> **Projeto:** Adventure Kitty
> **Documento:** distribuição do jogo (reescrito de `archive/RELEASE_PLAN.md` na Fase 4 do plano de docs, 04/12/2026 — o Git guarda o original na tag `docs-pre-cleanup`)
> **Status:** vivo — apenas o que é verdade hoje; PDs abertas por referência

---

# 1. Modelo de distribuição (N34, 03/12/2026)

- **Público e gratuito** — sem venda, sem preço, sem microtransações, sem anúncios (N34/PD-44).
- **Canais (já existentes e públicos):**
  - Site próprio **Adventure Kitty** — hospedado na Vercel (URL/stack/domínio: **PD-43**).
  - Repositório GitHub público — https://github.com/AlessandroCoranFilho123/Adventure_Kitty_Game
- **Idioma:** apenas pt-BR (D16).
- **Modo:** single-player, offline.
- **Licenças do produto:** código e assets ainda em definição (**PD-41** — código: resposta MIT a registrar; **PD-42** — assets: resposta CC0 a registrar).
- **Histórico Git:** manter o atual (PD-48). Publicação/visibilidade é ação do criador.

# 2. Build

| Item | Estado |
|---|---|
| Plataforma de build | Windows x64 (PRODUCT_DEFINITION §11.2) |
| Engine | Godot 4.7.2 Stable (ADR-001) |
| `export_presets.cfg` | **AUSENTE** (AK-083) — criar quando a exportação for configurada (versionável, ver `.gitignore`) |
| Ícone do executável | Pendente (AK-083) |
| Textos de licença no build | Verificar inclusão na exportação (AK-091 — a Godot não exporta .txt por padrão) |

# 3. Requisitos de sistema (WS-013 — três categorias)

| Categoria | Requisito |
|---|---|
| **Definidos** | Windows 10 22H2 ou superior (ADR-011 — Windows 7/8/8.1 não suportados) |
| **Estimados** | GPU compatível com OpenGL 3.3 (renderizador Compatibility — ADR-003/Q19); meta 60 FPS (PRODUCT_DEFINITION §11.3, PROPOSED) |
| **Testados** | *(vazio — validação em hardware real pendente, O24)* |

A página pública do site deve diferenciar as três categorias (**WS-013** — `release/WEBSITE.md`). O site chegou a anunciar Intel HD 4000 e Windows 7 — corrigir quando a página for montada.

# 4. Antes de cada release

1. Rever `THIRD_PARTY_LICENSES.md` integralmente (atribuições e licenças dos packs em uso).
2. Verificar se o build exportado inclui os textos de licença (AK-091).
3. Executar a bateria completa (`TEST_PLAN.md` §2.1).
4. Revisar proveniência dos assets classes C/D do `ASSET_REGISTRY.md` (nada de proveniência desconhecida redistribuída — PD-12/30/31).
5. Versionamento semântico de builds (PR17/Q23).

# 5. Pendências abertas (referência)

- **PD-41** licença do código (resposta do criador: MIT — registrar) · **PD-42** licença dos assets (resposta: CC0 — registrar) · **PD-43** stack/hospedagem/domínio do site · **PD-44** modelo (gratuito — registrado) · **PD-45** data/gatilho de publicação (canais já existem e são públicos) · **PD-48** histórico Git (manter).
- **AK-083** export presets/ícone · **AK-091** licenças no build · **O24** validação em hardware real · **WS-013** página de requisitos do site.
