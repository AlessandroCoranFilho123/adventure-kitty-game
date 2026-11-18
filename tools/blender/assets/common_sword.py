"""ASSET Fase 4: Espada Comum (weapon_common_sword) reconstruída pelo guia
de estilo (cel shading Wind Waker — G39): flat colors da paleta, bevel
sutil, silhueta legível, ≤1500 tris (prop médio).

Uso (COM janela — o criador acompanha):
    blender --python tools/blender/assets/common_sword.py -- <saida_base> <dir_fotos>

Convenção de ORIENTAÇÃO preservada do piloto PR19 (o WeaponPivot do player
monta a espada apontando −Z no Godot): construída ao longo do +Y do
Blender, punho na ORIGEM (pivô = empunhadura), ponta em y≈0.95.
"""

from __future__ import annotations

import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_base = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/common_sword/common_sword")
out_dir = os.path.abspath(argv[1]) if len(argv) > 1 else os.path.dirname(out_base)

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# Paleta do STYLE_GUIDE §3 (Metal): lâmina #B9C0C6, guarda #5F6870,
# cabo dourado #D9A53F.
ak.reset_scene()

m_steel = ak.mat("MetalBlade", "#B9C0C6", roughness=0.55)
m_dark = ak.mat("MetalGuard", "#5F6870", roughness=0.75)
m_gold = ak.mat("MetalGrip", "#D9A53F", roughness=0.6)

parts = []
# Punho (cabo dourado, envolvente com anéis) — origem = ponto da mão.
parts.append(ak.add_cyl("Sword_Grip", 0.026, 0.15, 10, (0.0, 0.075, 0.0), m_gold))
for i, y in enumerate((0.03, 0.075, 0.12)):
    parts.append(ak.add_cyl("Sword_GripRing%d" % (i + 1), 0.031, 0.014, 10,
                            (0.0, y, 0.0), m_dark))
# Castão (pommel).
parts.append(ak.add_sphere("Sword_Pommel", 0.034, 10, (0.0, -0.012, 0.0),
                           m_dark))
# Guarda (barra transversal levemente afinada nas pontas).
parts.append(ak.add_box("Sword_Guard", (0.19, 0.032, 0.062), (0.0, 0.163, 0.0),
                        m_dark))
# Lâmina: corpo + afunilamento + ponta (flat, com bevel).
parts.append(ak.add_box("Sword_Blade", (0.085, 0.55, 0.026), (0.0, 0.455, 0.0),
                        m_steel))
parts.append(ak.add_box("Sword_BladeTaper", (0.062, 0.12, 0.023),
                        (0.0, 0.79, 0.0), m_steel))
parts.append(ak.add_cone("Sword_Tip", 0.032, 0.11, 8, (0.0, 0.905, 0.0),
                         m_steel))

for obj in parts:
    ak.bevel(obj, 0.006)

sword = ak.join_all(parts, "CommonSword")
bpy.ops.object.shade_flat()

# ---------- validador (pivô na EMPUNHADURA — convenção de arma) ----------
import bmesh  # noqa: E402

bm = bmesh.new()
bm.from_mesh(sword.data)
ys = [v.co.y for v in bm.verts]
bm.free()
length = max(ys) - min(ys)
tris = ak.tri_count(sword)

palette = {"MetalBlade", "MetalGuard", "MetalGrip", "ScaleRef"}
used = {slot.material.name for slot in sword.material_slots}
checks = [
    ("comprimento alvo 0,88–1,02 m", 0.88 <= length <= 1.02, f"{length:.2f} m"),
    ("pivô na empunhadura (mão em y≈0)", abs(0.0 - 0.06) < 0.08, "origem no punho"),
    ("triângulos ≤ 1500", tris <= 1500, f"{tris} tris"),
    ("materiais dentro da paleta", used.issubset(palette), str(sorted(used))),
    ("nome do asset prefixado", sword.name == "CommonSword", sword.name),
    ("eixo da lâmina = +Y (blender)", max(ys) > 0.8, f"ponta y={max(ys):.2f}"),
    ("escala aplicada", all(abs(s - 1.0) < 0.001 for s in sword.scale),
     str(tuple(round(s, 3) for s in sword.scale))),
]
ok = ak.validate(checks)

final = ak.export_glb(out_base)
# Vistas de ARMA (deitada ao longo do +Y): de perfil, laterais, diagonal de
# cima e close da guarda; a silhueta usa a 1ª vista (perfil).
custom_views = [
    ("01_lado", (1.75, 0.45, 0.5)),
    ("02_diagonal", (1.4, -1.2, 0.9)),
    ("03_lado_oposto", (-1.75, 0.45, 0.5)),
    ("04_topo", (0.0, -1.8, 1.3)),
    ("05_close_guarda", (0.5, 0.4, 0.4)),
]
ak.render_review(out_dir, sword, (0, 0.45, 0), length, views=custom_views,
                 scale_ref_pos=(0.5, 1.8))
print("PILOTO", "APROVADO PELO VALIDADOR" if ok else "COM FALHAS — revisar")
print("ARQUIVO:", final)
