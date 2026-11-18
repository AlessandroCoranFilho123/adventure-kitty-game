"""ASSET Fase 4: Torii vermelho de Kirigakure (M5 — tema Japão; N33: cor
vermelha) no cel shading Wind Waker (G39). Prop de cenário (≤3000 tris),
pivô na BASE (z=0), frente −Z, altura ~3,6 m (portal de vila).

Uso (COM janela — o criador acompanha):
    blender --python tools/blender/assets/torii.py -- <saida_base> <dir_fotos>

Estrutura myōjin simplificada (WW): 2 pilares com leve inclinação interna,
kasagi (viga superior) + shimaki, nuki (viga inferior) e gakuzuka (poste
central), bases de pedra escura.
"""

from __future__ import annotations

import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_base = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/torii/torii")
out_dir = os.path.abspath(argv[1]) if len(argv) > 1 else os.path.dirname(out_base)

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# Paleta STYLE_GUIDE §3: vermelho sagrado + pedra escura.
ak.reset_scene()

m_red = ak.mat("SacredRed", "#C43A31", roughness=0.8)
m_red_dark = ak.mat("SacredRedDark", "#8A241E", roughness=0.85)
m_stone = ak.mat("StoneDark", "#596266", roughness=0.9)

parts = []
PILLAR_X = 1.05          # meia-distância entre pilares (base)
TILT = math.radians(2.2)  # inclinação interna tradicional (sutil)

# Daiwa — bases de pedra escura (proteção do pé do pilar).
for side in (-1.0, 1.0):
    parts.append(ak.add_cyl("Torii_Base%d" % (2 if side < 0 else 1),
                            0.34, 0.16, 12, (side * PILLAR_X, 0, 0.08), m_stone))
# Hashira — pilares (levemente inclinados para o centro).
for side in (-1.0, 1.0):
    bpy.ops.mesh.primitive_cylinder_add(radius=0.21, depth=3.3, vertices=12,
                                        location=(side * (PILLAR_X + 0.02),
                                                  0, 1.81))
    pillar = bpy.context.view_layer.objects.active
    pillar.name = "Torii_Pillar%d" % (2 if side < 0 else 1)
    pillar.rotation_euler = (0.0, side * TILT, 0.0)
    pillar.data.materials.append(m_red)
    parts.append(pillar)

# Nuki — viga inferior atravessando além dos pilares.
parts.append(ak.add_box("Torii_Nuki", (3.10, 0.24, 0.26), (0.0, 0, 2.42),
                        m_red))
# Shimaki — viga logo abaixo do kasagi.
parts.append(ak.add_box("Torii_Shimaki", (3.30, 0.30, 0.24), (0.0, 0, 3.26),
                        m_red_dark))
# Kasagi — viga superior com pontas levemente erguidas (3 caixas rotacionadas).
parts.append(ak.add_box("Torii_KasagiMid", (1.90, 0.34, 0.28), (0.0, 0, 3.52),
                        m_red))
for side in (-1.0, 1.0):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(side * 1.24, 0, 3.56))
    end = bpy.context.view_layer.objects.active
    end.name = "Torii_KasagiEnd%d" % (2 if side < 0 else 1)
    end.scale = (0.95, 0.34, 0.26)
    end.rotation_euler = (0.0, side * math.radians(-7.0), 0.0)
    end.data.materials.append(m_red)
    parts.append(end)
# Gakuzuka — poste central entre nuki e shimaki.
parts.append(ak.add_box("Torii_Gakuzuka", (0.18, 0.16, 0.70), (0.0, 0, 2.86),
                        m_red_dark))

for obj in parts:
    ak.bevel(obj, 0.015)

torii = ak.join_all(parts, "ToriiPortal")
bpy.ops.object.shade_flat()

# ---------- validador (pivô na base, portal de vila) ----------
import bmesh  # noqa: E402

bm = bmesh.new()
bm.from_mesh(torii.data)
zmin = min(v.co.z for v in bm.verts)
zmax = max(v.co.z for v in bm.verts)
xs = [v.co.x for v in bm.verts]
bm.free()
height = zmax - zmin
width = max(xs) - min(xs)
tris = ak.tri_count(torii)

palette = {"SacredRed", "SacredRedDark", "StoneDark", "ScaleRef"}
used = {slot.material.name for slot in torii.material_slots}
checks = [
    ("altura alvo 3,3–3,9 m", 3.3 <= height <= 3.9, f"{height:.2f} m"),
    ("largura do kasagi 3,0–3,7 m", 3.0 <= width <= 3.7, f"{width:.2f} m"),
    ("pivô na base (z mínimo ~0)", abs(zmin) < 0.03, f"zmin={zmin:.3f}"),
    ("triângulos ≤ 3000", tris <= 3000, f"{tris} tris"),
    ("materiais dentro da paleta", used.issubset(palette), str(sorted(used))),
    ("nome do asset prefixado", torii.name == "ToriiPortal", torii.name),
    ("escala aplicada", all(abs(s - 1.0) < 0.001 for s in torii.scale),
     str(tuple(round(s, 3) for s in torii.scale))),
]
ok = ak.validate(checks)

final = ak.export_glb(out_base)
# Vistas de PORTAL (largo): frente afastada, diagonal, de dentro, close do
# topo; manequim 1,80 m ao lado para escala. Silhueta usa a vista frontal.
custom_views = [
    ("01_fronto", (0.0, -4.9, 1.7)),
    ("02_diagonal", (3.2, -3.2, 2.2)),
    ("03_de_dentro", (0.0, 1.2, 1.6)),
    ("04_topo", (1.8, -1.8, 4.2)),
    ("05_close_topo", (1.5, -1.0, 3.7)),
]
ak.render_review(out_dir, torii, (0, 0, 1.55), height, views=custom_views,
                 scale_ref_pos=(2.3, 0.6))
print("PILOTO", "APROVADO PELO VALIDADOR" if ok else "COM FALHAS — revisar")
print("ARQUIVO:", final)
