"""Tronco caído — SUBSTITUIÇÃO do fallen_woodland_oak_log.glb (PD-30).
lib_ak/PR19, cel shading G39, paleta do guia (madeiras). Pivô no chão,
tronco deitado ao longo do X, comprimento ~1,7 m.

Uso: blender --background --python tools/blender/assets/fallen_log.py -- <dir_saida>
Exporta: fallen_log.obj/.mtl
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
CORTE = "#C89B62"

ak.reset_scene()
m_casca = ak.mat("LogBark", CASCA)
m_clara = ak.mat("LogBarkLight", CASCA_CLARA)
m_corte = ak.mat("LogCut", CORTE)

parts = []
# corpo: cilindro deitado ao longo do X (rotaciona Z→X), raio 0,26, len 1,7
body = ak.add_cyl("LogBody", 0.26, 1.7, 10, (0, 0, 0), m_casca)
body.rotation_euler.y = math.pi / 2
body.location = (0, 0, 0.26)
parts.append(body)
# anéis de corte nas pontas (cilindros mais claros, levemente maiores)
for sx in (-0.83, 0.83):
    cap = ak.add_cyl("LogCap%d" % int(sx * 100), 0.265, 0.05, 10, (sx, 0, 0), m_corte)
    cap.rotation_euler.y = math.pi / 2
    cap.location = (sx, 0, 0.26)
    parts.append(cap)
# galho residual (silhueta)
stub = ak.add_cyl("LogStub", 0.07, 0.34, 6, (0.18, 0, 0), m_clara)
stub.rotation_euler.z = math.radians(-35)
stub.location = (0.18, 0.10, 0.44)
parts.append(stub)
# achatamento de baixo (afunda levemente no chão — silhueta assentada)
flat = ak.add_box("LogFlat", (1.5, 0.30, 0.10), (0, 0, 0.051), m_casca)
parts.append(flat)

for o in parts:
    ak.bevel(o, 0.012)
joined = ak.join_all(parts, "FallenLog")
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
final = ak.export_glb(os.path.join(out_dir, "fallen_log"))
print("LOG", "OK" if ok else "COM FALHAS", "->", final)
