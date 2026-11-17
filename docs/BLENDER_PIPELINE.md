# Adventure Kitty — Blender → Godot Pipeline (PR19)

> **Projeto:** Adventure Kitty
> **Documento:** processo de modelagem por script (Blender 5.3 headless) e integração Godot 4.7.2
> **Versão:** 1.0 — 16/11/2026
> **Status:** CONFIRMED para props/hard-surface (PR19 — piloto Espada Comum; santuário e casca da casa de Sabu no mesmo fluxo). Orgânico/personagens seguem modelagem própria (Q20).
> **Referências:** DECISIONS.md (PR19/Q20/G38), ASSET_REGISTRY §2, AGENTS.md (regra do Blender com janela)

---

# 1. Objetivo

Documentar TODO o processo para que qualquer sessão futura (agente ou criador) modele um prop, exporte para `assets/` e integre no Godot **sem redescobrir os gotchas** — cada item abaixo custou tempo real de depuração.

Fluxo em uma linha: **script Python versionado** (`tools/blender/`) → **Blender 5.3 headless COM janela** → **OBJ+MTL ou glb** em `assets/environment/props/` → **Godot importa** (OBJ como Mesh; glb como PackedScene) → colisores/lógica no Godot-side.

# 2. Setup do ambiente

- **Blender:** `C:\Program Files\Blender Foundation\Blender 5.3` (instalado pelo criador; 5.3 → Git Bash: `/c/Program Files/Blender Foundation/Blender 5.3/blender.exe`).
- **Executar COM JANELA** (o criador acompanha em tempo real — regra do AGENTS.md): o script roda igual, mas sem `--background`. Ao final, a janela fica aberta para orbitar.
  ```bash
  "/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" \
      --python tools/blender/build_sabu_sanctuary.py \
      -- assets/environment/props/sabu_sanctuary build/sanctuary_entrada.png build/sanctuary_altar.png
  ```
  Tudo após `--` vai para `sys.argv[sys.argv.index("--") + 1:]` no script (caminho de saída + fotos de conferência).
- **Headless puro** (sem conferência visual): adicionar `--background` no lugar da janela.
- Os **fotos EEVEE** (render de câmeras posicionadas pelo script) servem de conferência — olhar as PNGs antes de integrar no Godot.

# 3. Gotchas do Blender 5.3 (API atual)

1. **`bpy.context.object` / `bpy.context.active_object` NÃO existem** no 5.3. Usar `bpy.context.view_layer.objects.active` após o `primitive_*_add` (que já linka o objeto na coleção).
2. **`read_factory_settings(use_empty=True)` apaga TUDO do `bpy.data`** — rodar ANTES de criar qualquer material/objeto, nunca depois.
3. **Operadores de luz:** `bpy.ops.object.light_add(type="SUN")` — não existe `light_sun_add`; e o kwarg `energy=` no operador falha (energia se define depois: `obj.data.energy = ...`).
4. **O addon de exportação glTF do 5.3 é INSTÁVEL** — funcionou no piloto da espada (`bpy.ops.export_scene.gltf(..., export_format="GLB")`), mas nas sessões seguintes falhou (`export.py` linha 24 usa `context.active_object`, removido da API). **Fallback: exportar OBJ+MTL manualmente** (writer próprio — ver §4). Se o glTF falhar numa sessão, não perca tempo: vá direto para o writer OBJ; quando a upstream corrigir, migrar tudo para glb (single file, eixos do Godot).
5. **Eixos:** Blender (x, y, z) → Godot (x, z, −y). O OBJ exportado direto vem em coordenadas CRUAS do Blender (o exportador não converte) — a conversão é feita no writer, por vértice: `godot = (x, z, -y)`.

# 4. Writer OBJ+MTL manual (padrão do projeto)

Os scripts do projeto (`export_common_sword.py`, `build_sabu_house.py`, `build_sabu_sanctuary.py`) compartilham o mesmo padrão:

- **Materiais:** `bpy.data.materials.new(nome)` + `use_nodes` + Base Color/Roughness — e o MESMO material é escrito no MTL (`newmtl` + `Kd R G B`).
- **Geometria por caixas** (props hard-surface): lista `BOXES = [(nome, (sx, sy, sz), (cx, cy, cz), material)]` → 8 vértices + 6 quads por caixa, escritos com winding **CW visto de fora** (convenção de front-face do Godot 4 — winding invertido = paredes invisíveis por dentro).
- **Formas curvas** (colunas = cilindros, anel = torus) são criadas via `primitive_*_add` para as FOTOS de conferência, mas a malha exportada contém só as caixas declaradas (o OBJ manual só sabe escrever quads).
- **Escala:** modelar em METROS na escala do jogo (Neko ≈ 1,80 m); o OBJ é unitless — o Godot importa 1:1.

# 5. Godot-side: importação e integração

| Tipo | Como o Godot importa | Uso |
|---|---|---|
| **.obj + .mtl** | **Mesh** (NÃO PackedScene!) | `MeshInstance3D` com `mesh = load("res://...obj")`; guardar com cast: `load(...) as Mesh` — `(load(...) as PackedScene).instantiate()` retorna null |
| **.glb/.gltf** | PackedScene | `(load(...) as PackedScene).instantiate()` — usado pela espada e mobília |

- **O OBJ NÃO TRAZ COLISÃO** — colisores são nós Godot (StaticBody3D + CollisionShape3D, normalmente BoxShape3D) montados no .tscn ou por código. Exemplo: `SanctuaryColliders` no `kirigakure_environment.tscn` (terraço, rampa rotacionada, muros com vãos de porta).
- **Materiais:** o MTL vira material embutido do Mesh (cores chapadas bastam para placeholders legíveis — G31).
- **Anexar lógica:** os nós interativos (portas do santuário, baús) são construídos por código no runtime (`sanctuary.gd` — Node3D + BoxMesh + StaticBody3D) — o mesh modelado é só visual.
- **Escala/posicionamento:** conferir contra as CONSTANTES de mundo do script Blender (o santuário documenta o mapeamento `Godot z −86..−110 ⇒ Blender y +86..+110` no cabeçalho).

# 6. Scripts existentes (referência de modelo)

| Script | Produz | Integração |
|---|---|---|
| `tools/blender/export_common_sword.py` | `common_sword.glb` (addon glTF funcionava no piloto) | WeaponPivot do player (meshes procedurais ocultas) |
| `tools/blender/build_sabu_house.py` | `sabu_house_shell.obj` | Casca da casa de Sabu (`house.gd`, colisores com vão da porta) |
| `tools/blender/build_sabu_sanctuary.py` | `sabu_sanctuary.obj` + 2 fotos EEVEE | Santuário G38 (`kirigakure_environment.tscn` + `sanctuary.gd`) |

# 7. Checklist para um NOVO prop

1. Copiar o script mais próximo como base (caixa-based para hard-surface).
2. `read_factory_settings(use_empty=True)` ANTES de materiais/objetos.
3. Modelar em metros, escala do jogo; listar materiais no dict `MATS`.
4. Rodar COM janela + fotos EEVEE; conferir as PNGs (formas, escala, winding).
5. Exportar OBJ+MTL (writer manual) direto em `assets/environment/props/`.
6. Godot: `MeshInstance3D` com `load(...) as Mesh` + colisores StaticBody3D explícitos.
7. Registrar no ASSET_REGISTRY §2 (proveniência: "gerado por script do projeto").
8. Validar: `godot --headless --path . --import` + suíte afetada + cena principal sem SCRIPT ERROR.

# 8. Veredito: projeto separado de conversão? (item 4 do lote)

**NÃO criar projeto separado de automação Blender↔Godot.** Justificativa:

- O pipeline inteiro hoje são **2 peças**: o writer OBJ (~60 linhas, já copiado entre 3 scripts) e a integração Godot (MeshInstance + colisores, ~10 linhas por prop). Não há "conversão" pesada para automatizar.
- O gargalo real (addon glTF quebrado no 5.3) é problema da upstream — corrigido na upstream, o glb elimina a única parte chata (writer manual) sem projeto novo.
- Um projeto separado adicionaria sincronização de paths/versionamento entre 2 repositórios — dívida maior que o benefício no escopo atual (props por script).
- Gatilho para reavaliar: se os props passarem a exigir UV/texture atlases ou rigging, ou se o writer crescer — aí extrair um `tools/blender/obj_writer.py` compartilhado (import comum), ainda dentro deste repositório.
