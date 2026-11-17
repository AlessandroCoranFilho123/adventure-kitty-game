# Adventure Kitty — Blockbench → Godot Pipeline (texturização/acabamento)

> **Projeto:** Adventure Kitty
> **Documento:** processo de texturização e acabamento 2D sobre modelos 3D com Blockbench
> **Versão:** 1.0 — 17/11/2026
> **Status:** CONFIRMED pelo criador (instalado e liberado para uso — "pode usar quando quiser"); fluxo de trabalho em construção — este doc cresce a cada uso real
> **Instalação:** `C:\Users\Alessandro\AppData\Local\Programs\Blockbench`
> **Licença:** GPL-3.0, 100% gratuito (verificada 17/11/2026 — site oficial + GitHub JannisX11/blockbench; orçamento R$0 ✓)
> **Referências:** docs/BLENDER_PIPELINE.md (modelagem por script), STYLE_GUIDE.md (paleta/materiais), ART_BIBLE §7

---

# 1. Papel no pipeline (divisão com o Blender)

| Etapa | Ferramenta | Por quê |
|---|---|---|
| Modelagem por script (props hard-surface, cenário) | **Blender + Python** (`tools/blender/`) | reprodutível, versionado, headless |
| **Texturização pixel/low-poly + UV painting** | **Blockbench** | editor de textura pixel DIRETO sobre o modelo (o Blender é pesado para esse fluxo); pintura por face com a paleta do STYLE_GUIDE |
| Animação por bloco | Blockbench (se necessário) | animação por keyframes simples para props |
| Export final | Blockbench → **glb** (com textura embutida) | Godot importa como PackedScene |
| Shader toon/outline | Godot (`assets/shaders/`) | sempre Godot-side (G39) |

Divisão resumida: **Blender forma, Blockbench pinta, Godot ilumina** (toon + outline).

# 2. Como abrir/rodar

- **GUI** (padrão): iniciar o executável em `C:\Users\Alessandro\AppData\Local\Programs\Blockbench\Blockbench.exe` (o criador acompanha).
- **Abrir um modelo direto:** `Blockbench.exe <caminho\do\arquivo.glb|.obj|.bbmodel>`.
- **Automação:** o Blockbench expõe **plugin API em JavaScript** (scripts internos `Tools > Plugin`); ao contrário do Blender, NÃO há modo `--python` headless confiável para construir assets por código — usar a GUI para pintar/ajustar e registrar passos aqui. Se um dia houver necessidade de lote, escrever um plugin `.js` no diretório de plugins do Blockbench e documentar aqui.

# 3. Fluxo recomendado (Blender → Blockbench → Godot)

1. **Modelar no Blender por script** (lib_ak — geometria base, pivô na base, frente −Z, escala em metros).
2. **Exportar OBJ** para o Blockbench (`File > Import` aceita OBJ/glTF; o OBJ do writer do lib_ak entra limpo).
3. **Criar textura** no Blockbench: `Paint` mode → nova textura com a **paleta do STYLE_GUIDE §3** (colar os hexes); pintar por face (voxel/pixel look) OU por UV island.
   - Resolução sugerida (PROPOSED): props pequenos **64×64**, médios **128×128**, cenário **256×256** — pixel visível e leve (estética WW-ish + performance).
4. **Revisar** com a visualização de material/rotação; conferir silhueta com outline mental (o outline real é no Godot).
5. **Exportar glb** (File > Export > glTF) — textura embutida no arquivo; transform: Y-up ✓; o Blockbench aplica as transforms.
6. **Godot**: glb vira PackedScene; aplicar `toon.gdshader` + `outline.gdshader` (G39) como no piloto (`tests/pilot_toon_lantern.tscn` é o exemplo).
7. **Registrar** no ASSET_REGISTRY (origem: Blender script + Blockbench paint; ferramenta; licença; data) + fotos em `build/blender_review/` se houver revisão visual.

# 4. Gotchas (preencher conforme o uso real)

- *(nenhum ainda — primeira sessão de uso; registrar aqui cada trap para as próximas vezes)*

# 5. Checklist para um novo asset texturizado

1. [ ] Modelo base do Blender validado (lib_ak: altura/pivô/tris/paleta).
2. [ ] OBJ importado no Blockbench; textura nova com os hexes do guia.
3. [ ] Pintura revisada em rotação (4 ângulos + close).
4. [ ] Export glb para `assets/environment/props/`.
5. [ ] `godot --headless --path . --import` sem erros.
6. [ ] Toon/outline aplicado em cena de teste + screenshot (`build/captures/pilot/`).
7. [ ] ASSET_REGISTRY + commit.
