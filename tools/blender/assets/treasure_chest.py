"""Baú interativo — SUBSTITUIÇÃO do treasure_chest.glb (PD-30, checklist 6.10).
Modelo por script (PR19/lib_ak) no cel shading Wind Waker (G39), paleta do
guia (ASSET_PIPELINE Parte I: madeiras + metal). GEOMETRIA DIVIDIDA:
base (estática) + tampa (arco de caixas com ORIGEM NA DOBRADIÇA — a cena
chest_model.tscn posiciona o nó ChestLid no eixo e chest.gd anima em X).

Uso:
    blender --background --python tools/blender/assets/treasure_chest.py -- <dir_saida>

Exporta: treasure_chest_base.obj/.mtl + treasure_chest_lid.obj/.mtl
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

MADEIRA_ESCURA = "#6E4B30"
MADEIRA_CLARA = "#C89B62"
METAL = "#D9A53F"
INTERIOR = "#3A2A1C"

# Dimensões (metros): corpo 0,86 × 0,52 × 0,42; tampa: arco r=0,26.
BODY_W, BODY_D, BODY_H = 0.86, 0.52, 0.42
HINGE = (0.0, BODY_D / 2.0, BODY_H)  # eixo da dobradiça (traseira-topo)
LID_R = BODY_D / 2.0

W = BODY_W
def _build_base() -> list:
    parts = []
    parts.append(ak.add_box("ChestBody", (W, BODY_D, BODY_H), (0, 0, BODY_H / 2), ak.mat("ChestWoodDark", MADEIRA_ESCURA)))
    parts.append(ak.add_box("ChestInner", (W - 0.08, BODY_D - 0.08, 0.06), (0, 0, BODY_H - 0.02), ak.mat("ChestInterior", INTERIOR)))
    # faixas de metal verticais
    parts.append(ak.add_box("ChestBandL", (0.08, BODY_D + 0.02, BODY_H + 0.02), (-0.28, 0, BODY_H / 2), ak.mat("ChestMetal", METAL)))
    parts.append(ak.add_box("ChestBandR", (0.08, BODY_D + 0.02, BODY_H + 0.02), (0.28, 0, BODY_H / 2), ak.mat("ChestMetal", METAL)))
    # rodapé + tábua frontal clara
    parts.append(ak.add_box("ChestFoot", (W + 0.02, BODY_D + 0.02, 0.05), (0, 0, 0.025), ak.mat("ChestWoodLight", MADEIRA_CLARA)))
    parts.append(ak.add_box("ChestFront", (W - 0.20, 0.02, 0.20), (0, -BODY_D / 2 - 0.005, 0.22), ak.mat("ChestWoodLight", MADEIRA_CLARA)))
    for o in parts:
        ak.bevel(o, 0.008)
    return parts

def _build_lid() -> list:
    """Arco de caixas com origem na DOBRADIÇA (0,0,0) — tampa abre em X."""
    parts = []
    segs = 7
    thick = 0.10
    metal_idx = {1, 5}
    for i in range(segs):
        theta = math.pi * (i + 0.5) / segs
        cy = -LID_R * math.cos(theta)
        cz = LID_R * math.sin(theta)
        rot_x = math.pi / 2 - theta
        mat = ak.mat("ChestMetal", METAL) if i in metal_idx else ak.mat("ChestWoodDark2", MADEIRA_ESCURA)
        seg = ak.add_box("ChestLidSeg%d" % i, (W, 0.14, thick), (0, cy, cz), mat)
        seg.rotation_euler.x = rot_x
        parts.append(seg)
    # hasp (tranca da frente, na borda frontal do arco)
    hasp = ak.add_box("ChestHasp", (0.12, 0.05, 0.16), (0, -LID_R - 0.02, 0.02), ak.mat("ChestMetal", METAL))
    parts.append(hasp)
    for o in parts:
        ak.bevel(o, 0.008)
    return parts

def _export_only(build_fn, out_name: str) -> str:
    ak.reset_scene()
    build_fn()
    out_base = os.path.join(out_dir, out_name)
    final = ak.export_glb(out_base)  # nome mantido; grava OBJ+MTL
    return final

os.makedirs(out_dir, exist_ok=True)
f1 = _export_only(_build_base, "treasure_chest_base")
f2 = _export_only(_build_lid, "treasure_chest_lid")
print("CHEST BASE:", f1)
print("CHEST LID :", f2, "(origem na dobradiça)")
print("CHEST OK")
