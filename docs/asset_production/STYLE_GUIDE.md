# Adventure Kitty — Style Guide 3D (Fase 2 — pipeline de assets)

> **Projeto:** Adventure Kitty
> **Documento:** guia de estilo visual 3D — linguagem, paleta, materiais, orçamentos, convenções
> **Versão:** 1.1 CONFIRMED — 17/11/2026 — **APROVADO pelo criador** (respostas às perguntas §10: paleta ✓, outline 0,008–0,012 m ✓ "por enquanto perfeito", orçamentos ✓ "considere suficiente/adequado — o jogo não deve ser pesado; otimização futura com pensamento desde o começo", Blockbench adotado ✓, caminho `assets/environment/props/` confirmado ✓)
> **Base canon:** G39 (cel shading Wind Waker — oficial), G31, G14 (Neko ≈1,80 m), M5 (Japão), ART_BIBLE §2/§6, CHARACTERS (N33)
> **Piloto:** lanterna de pedra (`tools/blender/assets/stone_lantern.py`) — prova do guia
> **Companheiros:** DIAGNOSTICO_VISUAL.md, ASSET_BACKLOG.md, BLENDER_PIPELINE.md

---

# 1. Linguagem visual (G39 — cel shading Wind Waker)

**Status: CONFIRMED pelo G39/G40; parâmetros VALIDADOS no playtest (G44/38 — PD-38)**

- **Toon shading em 2 bandas** (luz direta: banda clara / banda de sombra) — sem gradientes suaves; a transição é desenhada, não difusa.
- **Outline (contorno de tinta)** em toda silhueta interna/externa relevante — cor de tinta quente escura, largura proporcional ao tamanho do asset.
- **Cores saturadas e quentes**, chapadas por material (flat base color); volume vem do contorno + bandas, NÃO de texturas realistas ou AO.
- **Geometria simples e legível** (G31): formas grandes primeiro, detalhe só onde a câmera third-person enxerga (ART_BIBLE §2 — leitura de combate acima de tudo).
- **Proporções estilizadas SEM chibi** — escala humana (G14): Neko ≈1,80 m; Sabu ≈1,75 m (N33).
- **Referência de leitura:** The Legend of Zelda: The Wind Waker (referência de TÉCNICA — não copiar conteúdo).

# 2. Escala e unidades

- **1 unidade Blender = 1 m** (import Godot 1:1).
- Neko ≈1,80 m (G14); Sabu ≈1,75 m; portas ~2,1 m; casas ~3–4 m de pé-direito visual.
- Manequim de referência de escala: 1,80 m (cinza neutro) nas fotos de revisão (`render_review` do `lib_ak.py`).

# 3. Paleta (hex por categoria) — CONFIRMED (G40)

Paleta-base Wind Waker-like: saturadas, quentes, harmonizadas; tons de sombra quentes (nunca azuis mortos). Ajuste fino por playtest visual.

| Categoria | Base | Escura (sombra/estrutura) | Notas |
|---|---|---|---|
| **Pedra** (lanternas, santuário) | `#A8B0B2` | `#6E777A` / telhado `#596266` | tons dessaturados frios-quentes |
| **Madeira clara** (casas, móveis) | `#C89B62` | `#8A6238` | machiya |
| **Madeira escura** (vigas, cajado) | `#6E4B30` | `#4A3220` | |
| **Tecido/roxo** (manto do Sabu) | `#7C4FA0` | `#553472` | acento = verde da cinta |
| **Verde (cinta/acentos)** | `#5FA05A` | `#3E7A3C` | cor de destaque ao lado do roxo (N33) |
| **Metal** (espada, próteses de Ryco) | `#B9C0C6` | `#5F6870` | espada: cabo `#D9A53F` (dourado) |
| **Pelagem Neko** | `#E8892B` | barriga `#F2A95B` (N33: laranja pouco mais claro) | focinho **preto** `#1D1714` |
| **Pelagem Sabu** | `#26232B` | `#3A3642` | gato preto |
| **Pelagem Ryco** | `#3D5FA8` | `#2A4478` | azul; próteses metal |
| **Vermelho sagrado** (torii, santuário) | `#C43A31` | `#8A241E` | N33: torii vermelho |
| **Vegetação** | `#5E9E4E` | `#3E7A3C` | harmonizar com packs Quaternius |
| **Água** | `#3F7FB5` | `#2A5C8A` | opaca estilizada (protótipo) |
| **Portal de sachê** | `#1A2C6E` | bordas `#4C63C4` (N33: oval, azul escuro, bordas claras) | |
| **Tinta (outline)** | `#2A1F1C` | — | contorno quente escuro |

Regras: um asset usa **1–3** dessas cores; nunca cor fora da paleta sem registrar aqui; a cor de sombra NÃO é derivada automaticamente — usa a coluna "Escura" correspondente no toon ramp.

# 4. Materiais

- **1–3 materiais por asset** (base + detalhe + acento). Nomeados `CategoriaPapel` (ex.: `StoneBase`, `StoneDark`, `WindowGlow`).
- **Flat base color** + roughness 0.85–1.0; **sem texturas procedurais** no protótipo. Texturas pixel (futuro, Blockbench — pendente de aprovação) entram como exceção registrada.
- **Shader toon (Godot):** `assets/shaders/toon.gdshader` (ramp em bandas sobre `ALBEDO` do material) + `assets/shaders/outline.gdshader` como **next pass** (inverted hull, `cull_front`, largura 0,008–0,012 m para props). O glb carrega as cores da paleta; o shader não inventa cor.
- **Emissivos** (janela da lanterna, portal): `WindowGlow`-style material escuro/quente; luz real só onde a cena precisa (diagnóstico).

# 5. Orçamentos de triângulos (CONFIRMED — aprovados pelo criador; otimização pensada desde o começo)

| Classe | Teto | Exemplos |
|---|---|---|
| Prop pequeno | **≤ 600** | lanterna, frasco, pergaminto, castiçal |
| Prop médio | **≤ 1 500** | baú, porta, banco, espada detalhada |
| Cenário grande | **≤ 3 000** | casa (por módulo), torii, trecho de ponte |
| Personagem | **≤ 8 000** | Neko/Sabu/Ryco (rigged, Fase 5) |
| Inimigo (blockout→final) | ≤ 4 000 | catálogo B |

Câmera third-person mantém os assets a ~2–15 m — densidade média, silhueta > microdetalhe.

# 6. Convenções

- **Nomes:** asset `stone_lantern.glb` (snake_case); nós internos `PascalCase` com prefixo do asset (`Lantern_Base`, `Lantern_Roof`); materiais `CategoriaPapel`.
- **Local:** props de Kirigakure em `assets/environment/props/` (padrão ASSET_REGISTRY — o caminho genérico `assets/models/` do PROMPT foi substituído pela estrutura existente; registrado como desvio consciente).
- **Orientação:** frente do asset/personagem = **−Z** (padrão Godot/facing do SKILL.md); Y-up.
- **Pivô/origem:** props = **base** (z mínimo = 0); personagens = chão entre os pés; armas = ponto de empunhadura; portas = dobradiça.
- **Transforms aplicadas** no export (`export_apply=True`); escala 100%.
- **Silhueta antes de detalhe:** o validador inclui foto `06_silhueta` (forma em cor sólida) — se a silhueta não identifica o objeto a 10 m, refazer a forma.

# 7. Regras de legibilidade de combate (ART_BIBLE §2 — inegociáveis)

- Inimigo nunca se confunde com cenário: contraste de silhueta + cor de outline própria.
- Telegraph (windup "!", pose) legível com lock-on ativo a ~8 m.
- Neko legível em qualquer fundo do reino 1 (laranja vs. verdes/pedras ✓).
- Densidade visual nunca prejudica leitura (ART_BIBLE §8.3).

# 8. Pipeline de um asset (Fase 4 — resumo operacional)

1. `tools/blender/assets/<id>.py` (reprodutível, roda do zero).
2. Rodar COM janela → validador (altura/origem/tris/paleta/nome/escala) → fotos (4 ângulos + close + silhueta + escala com manequim 1,80 m).
3. Agent revisa as fotos contra o checklist; itera (≤8 vezes) — PARAR e relatar se travar.
4. Export glb → `assets/environment/props/` → `godot --headless --path . --import` sem erros → registro no ASSET_REGISTRY (origem: script do projeto) → commit.
5. Integração em cena = lote separado (Fase 6) com bateria completa.

# 9. Piloto: lanterna de pedra (prova do guia)

- Script: `tools/blender/assets/stone_lantern.py`; lib: `tools/blender/lib_ak.py`.
- Fotos em `build/blender_review/stone_lantern/` (01_fronto…05_close + 06_silhueta + manequim 1,80 m).
- Validador: altura, origem na base, triângulos ≤600, paleta, nome, escala — resultado no log do Blender e no relatório da rodada.
- Prova do toon em Godot: `assets/shaders/toon.gdshader` + `outline.gdshader` aplicados ao glb em cena de teste com screenshot (`build/captures/pilot/`).

# 10. Em aberto (perguntas para a aprovação)

1. Paleta §3 — os hexes propostos agradam como base? (ajuste fino é esperado)
2. Outline: largura padrão 0,008–0,012 m para props — aprova? Personagens usam outline mais fino?
3. Orçamentos §5 — teto de personagem 8k tris suficiente/adequado?
4. ~~Texturas pixel via Blockbench: adotar como exceção registrada?~~ **RESOLVIDO (17/11):** Blockbench INSTALADO pelo criador e liberado ("pode usar quando quiser") — fluxo em `docs/BLOCKBENCH_PIPELINE.md`.
5. ~~Caminho `assets/models/` do PROMPT × estrutura existente?~~ **RESOLVIDO (17/11):** estrutura existente `assets/environment/props/` CONFIRMADA ("foi erro do prompt mesmo").
