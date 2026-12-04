"""ASSET-PILOTO do guia de estilo (Fase 2): lanterna de pedra japonesa
(ishidōrō) no cel shading Wind Waker (G39) — Kirigakure (M5).

Uso (COM janela — o criador acompanha):
    blender --python tools/blender/assets/stone_lantern.py -- <saida_base> <dir_fotos>

Geometria por hexágonos (6 lados) — silhueta legível, ≤600 tris.
Escala: metros (1 unidade = 1 m); pivô/origem na BASE (z=0); altura alvo 1,45 m.
"""

from __future__ import annotations

import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
# Caminhos ABSOLUTOS — o Blender resolve filepath de render relativo à
# pasta do .blend (inexistente em factory-empty), não ao CWD.
out_base = os.path.abspath(argv[0]) if len(argv) > 0 else os.path.abspath("build/blender_review/stone_lantern/stone_lantern")
out_dir = os.path.abspath(argv[1]) if len(argv) > 1 else os.path.dirname(out_base)

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# Paleta do guia (ASSET_PIPELINE.md Parte I — pedra, WW: tons quentes dessaturados).
STONE_BASE = "#A8B0B2"   # corpo
STONE_DARK = "#6E777A"   # pedestal/coluna
STONE_ROOF = "#596266"   # telhado
WINDOW = "#232B2E"       # fogo da lanterna (escuro)

ak.reset_scene()

m_base = ak.mat("StoneBase", STONE_BASE)
m_dark = ak.mat("StoneDark", STONE_DARK)
m_roof = ak.mat("StoneRoof", STONE_ROOF)
m_window = ak.mat("WindowGlow", WINDOW, roughness=1.0)

parts = []
# kiso — base hexagonal em 2 degraus (silhueta mais assentada)
parts.append(ak.add_cyl("Lantern_Base", 0.36, 0.10, 6, (0, 0, 0.05), m_dark))
parts.append(ak.add_cyl("Lantern_BaseTop", 0.28, 0.10, 6, (0, 0, 0.15), m_dark))
# sao — coluna (engrossada: 0.115 parecia espeto)
parts.append(ak.add_cyl("Lantern_Column", 0.14, 0.58, 6, (0, 0, 0.49), m_dark))
# chudai — plataforma da câmara
parts.append(ak.add_cyl("Lantern_MidPlate", 0.32, 0.10, 6, (0, 0, 0.83), m_base))
# hibukuro — câmara de luz (hexágono, um pouco maior)
parts.append(ak.add_cyl("Lantern_Chamber", 0.24, 0.26, 6, (0, 0, 1.01), m_base))
# janelas em 4 faces (leitura do fogo de qualquer ângulo)
ak.add_box("Lantern_WindowF", (0.17, 0.02, 0.15), (0, 0.198, 1.01), m_window)
ak.add_box("Lantern_WindowB", (0.17, 0.02, 0.15), (0, -0.198, 1.01), m_window)
ak.add_box("Lantern_WindowL", (0.02, 0.17, 0.15), (-0.198, 0, 1.01), m_window)
ak.add_box("Lantern_WindowR", (0.02, 0.17, 0.15), (0.198, 0, 1.01), m_window)
# kasa — telhado com aba (anel na base) + cone mais alto
parts.append(ak.add_cyl("Lantern_RoofEdge", 0.47, 0.07, 6, (0, 0, 1.19), m_roof))
parts.append(ak.add_cone("Lantern_Roof", 0.42, 0.28, 6, (0, 0, 1.36), m_roof))
# houju — florão
parts.append(ak.add_sphere("Lantern_Finial", 0.09, 6, (0, 0, 1.54), m_base))

for obj in parts:
    ak.bevel(obj, 0.014)

lantern = ak.join_all(parts, "StoneLantern")
bpy.ops.object.shade_flat()

# ----- validador (FASE 3) -----
import bmesh  # noqa: E402

bm = bmesh.new()
bm.from_mesh(lantern.data)
zmin = min(v.co.z for v in bm.verts)
zmax = max(v.co.z for v in bm.verts)
bm.free()
height = zmax - zmin
tris = ak.tri_count(lantern)

palette = {"StoneBase", "StoneDark", "StoneRoof", "WindowGlow", "ScaleRef"}
used = {slot.material.name for slot in lantern.material_slots}
checks = [
    ("altura alvo 1,40–1,70 m", 1.40 <= height <= 1.70, f"{height:.2f} m"),
    ("origem na base (z mínimo ~0)", abs(zmin) < 0.02, f"zmin={zmin:.3f}"),
    ("triângulos ≤ 600", tris <= 600, f"{tris} tris"),
    ("materiais dentro da paleta do guia", used.issubset(palette), str(sorted(used))),
    ("nome do asset prefixado", lantern.name.startswith("StoneLantern"), lantern.name),
    ("escala aplicada", all(abs(s - 1.0) < 0.001 for s in lantern.scale),
     str(tuple(round(s, 3) for s in lantern.scale))),
]
ok = ak.validate(checks)

# ----- export + revisão visual -----
final = ak.export_glb(out_base)
ak.render_review(out_dir, lantern, (0, 0, 0), height)
print("PILOTO", "APROVADO PELO VALIDADOR" if ok else "COM FALHAS — revisar")
print("ARQUIVO:", final)
