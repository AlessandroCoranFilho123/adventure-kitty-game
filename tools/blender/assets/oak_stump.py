"""Toco oco de carvalho — SUBSTITUIÇÃO do hollow_veteran_oak_stump.glb (PD-30).
lib_ak/PR19, cel shading G39, paleta do guia (madeiras). Pivô no chão.

Uso: blender --background --python tools/blender/assets/oak_stump.py -- <dir_saida>
Exporta: oak_stump.obj/.mtl
"""

from __future__ import annotations

import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = os.path.abspath(argv[0]) if len(argv) > 0 else os.path.abspath("assets/environment/props")

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

CASCA = "#6E4B30"
CASCA_CLARA = "#7E5A3A"
OCO = "#241A12"
CORTE = "#C89B62"

ak.reset_scene()
m_casca = ak.mat("StumpBark", CASCA)
m_clara = ak.mat("StumpBarkLight", CASCA_CLARA)
m_oco = ak.mat("StumpHollow", OCO, roughness=1.0)
m_corte = ak.mat("StumpCut", CORTE)

parts = []
# corpo
parts.append(ak.add_cyl("StumpBody", 0.34, 0.52, 10, (0, 0, 0.26), m_casca))
# aro de corte no topo (mais claro) + oco escuro rebaixado
parts.append(ak.add_cyl("StumpRim", 0.355, 0.05, 10, (0, 0, 0.50), m_corte))
parts.append(ak.add_cyl("StumpHole", 0.25, 0.06, 8, (0, 0, 0.475), m_oco))
# raízes em leque (5 caixas ao redor da base)
for i in range(4):
    ang = 2 * math.pi * i / 5 + 0.4
    rx, ry = 0.30 * math.cos(ang), 0.30 * math.sin(ang)
    root = ak.add_box("StumpRoot%d" % i, (0.14, 0.22, 0.16), (rx, ry, 0.08), m_clara)
    root.rotation_euler.z = -ang
    parts.append(root)

for o in parts:
    ak.bevel(o, 0.012)
joined = ak.join_all(parts, "OakStump")
bpy.ops.object.shade_flat()

import bmesh  # noqa: E402
bm = bmesh.new()
bm.from_mesh(joined.data)
zmin = min(v.co.z for v in bm.verts)
bm.free()
tris = ak.tri_count(joined)
ok = ak.validate([
    ("origem no chão", abs(zmin) < 0.03, "zmin=%.3f" % zmin),
    ("triângulos ≤ 600", tris <= 600, str(tris)),
])

os.makedirs(out_dir, exist_ok=True)
final = ak.export_glb(os.path.join(out_dir, "oak_stump"))
print("STUMP", "OK" if ok else "COM FALHAS", "->", final)
