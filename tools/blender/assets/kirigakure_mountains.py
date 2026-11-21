"""G47 item 2: montanhas de Kirigakure — modelos TRABALHADOS no estilo
cel shading Wind Waker (G39) com a paleta da carta ilustrada do criador
(map.html): rocha #7b8c79, grama #91aa6e, neve #f0ead1, contorno #465448.
3 variantes (A cume duplo, B pico alto, C serra baixa), silhueta irregular
(picos deslocados/rotacionados), pivô na base, frente −Z. Ordem das partes
define os slots de material do OBJ: 0 = grama, 1 = rocha, 2 = neve.

Uso (COM janela):
    blender --python tools/blender/assets/kirigakure_mountains.py -- <dir_revista>

Gera: mountain_a/b/c .obj/.mtl + fotos por variante.
"""

from __future__ import annotations

import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/mountains")

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# Paleta da carta ilustrada (map.html do criador).
COL_ROCK = "#7b8c79"
COL_GRASS = "#91aa6e"
COL_SNOW = "#f0ead1"

ROCK_SEGS = 9


def _cone(name: str, radius: float, height: float, location, material,
          rot_z: float = 0.0, rot_x: float = 0.0) -> bpy.types.Object:
    cone = ak.add_cone(name, radius, height, ROCK_SEGS, location, material)
    cone.rotation_euler = (rot_x, 0.0, rot_z)
    return cone


def _build_variant(name: str, spec: dict) -> dict:
    """Montanha trabalhada: saia de grama + corpo rochoso em 2–3 picos
    deslocados + neve no(s) pico(s). Alturas em unidades de raio-base 1."""
    ak.reset_scene()
    m_grass = ak.mat("MountainGrass", COL_GRASS, roughness=1.0)
    m_rock = ak.mat("MountainRock", COL_ROCK, roughness=1.0)
    m_snow = ak.mat("MountainSnow", COL_SNOW, roughness=1.0)

    parts = []  # ordem = slots do OBJ: grama(0), rocha(1), neve(2)

    # Saia de grama na base (anel achatado — transição com o terreno).
    parts.append(_cone(name + "_GrassSkirt", 1.0, spec["grass_h"],
                       (0.0, 0.0, spec["grass_h"] / 2.0), m_grass))

    # Corpo rochoso: pico principal + ombros deslocados (silhueta irregular).
    rock_parts = []
    rock_parts.append(_cone(name + "_PeakMain", spec["main_r"],
                            spec["main_h"],
                            (spec["main_x"], spec["main_y"],
                             spec["main_h"] / 2.0), m_rock,
                            rot_z=spec.get("main_rot", 0.0)))
    for i, shoulder in enumerate(spec["shoulders"]):
        rock_parts.append(_cone("%s_Shoulder%d" % (name, i + 1),
                                shoulder["r"], shoulder["h"],
                                (shoulder["x"], shoulder["y"],
                                 shoulder["h"] / 2.0), m_rock,
                                rot_z=shoulder.get("rot", 0.0)))
    parts.extend(rock_parts)

    # Neve nos picos indicados (cones pequenos sobre os tocos superiores).
    snow_parts = []
    for i, cap in enumerate(spec["snowcaps"]):
        snow_parts.append(_cone("%s_Snow%d" % (name, i + 1),
                                cap["r"], cap["h"],
                                (cap["x"], cap["y"], cap["z"] + cap["h"] / 2.0),
                                m_snow, rot_z=cap.get("rot", 0.0)))
    parts.extend(snow_parts)

    mountain = ak.join_all(parts, name)
    bpy.ops.object.shade_flat()

    import bmesh  # noqa: E402
    bm = bmesh.new()
    bm.from_mesh(mountain.data)
    zmin = min(v.co.z for v in bm.verts)
    zmax = max(v.co.z for v in bm.verts)
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    bm.free()
    total_h = zmax - zmin
    width = max(xs) - min(xs)
    depth = max(ys) - min(ys)
    tris = ak.tri_count(mountain)

    palette = {"MountainGrass", "MountainRock", "MountainSnow", "ScaleRef"}
    used = {slot.material.name for slot in mountain.material_slots}
    checks = [
        ("largura ≈ 2×raio-base", 1.7 <= width <= 2.3, f"{width:.2f}"),
        ("altura na faixa da variante", spec["h_min"] <= total_h <= spec["h_max"],
         f"{total_h:.2f}"),
        ("pivô na base", abs(zmin) < 0.02, f"zmin={zmin:.3f}"),
        ("triângulos ≤ 3000", tris <= 3000, f"{tris} tris"),
        ("materiais da paleta", used.issubset(palette), str(sorted(used))),
        ("slots grama/rocha(+neve se houver)",
         len(mountain.material_slots) == (3 if spec["snowcaps"] else 2),
         str(len(mountain.material_slots))),
        ("nome prefixado", mountain.name == name, mountain.name),
    ]
    ok = ak.validate(checks)
    return {"mesh": mountain, "ok": ok, "tris": tris, "height": total_h,
            "width": width, "depth": depth}


# Variantes (raio-base 1 — o tscn escala por montanha).
VARIANTS = [
    ("MountainA", dict(
        grass_h=0.22, main_r=0.72, main_h=1.55, main_x=-0.06, main_y=0.0,
        main_rot=0.05,
        shoulders=[{"r": 0.52, "h": 0.95, "x": 0.52, "y": 0.10, "rot": -0.06}],
        snowcaps=[{"r": 0.30, "h": 0.38, "x": -0.06, "y": 0.0, "z": 1.14}],
        h_min=1.5, h_max=1.9)),
    ("MountainB", dict(
        grass_h=0.20, main_r=0.62, main_h=2.05, main_x=0.0, main_y=-0.05,
        main_rot=0.0,
        shoulders=[{"r": 0.46, "h": 0.85, "x": -0.58, "y": 0.12, "rot": 0.08},
                   {"r": 0.40, "h": 0.62, "x": 0.48, "y": -0.02, "rot": -0.05}],
        snowcaps=[{"r": 0.26, "h": 0.42, "x": 0.0, "y": -0.05, "z": 1.58}],
        h_min=1.9, h_max=2.4)),
    ("MountainC", dict(
        grass_h=0.30, main_r=0.85, main_h=0.95, main_x=0.10, main_y=0.06,
        main_rot=0.04,
        shoulders=[{"r": 0.60, "h": 0.70, "x": -0.42, "y": -0.10, "rot": -0.07},
                   {"r": 0.50, "h": 0.62, "x": 0.28, "y": 0.34, "rot": 0.06}],
        snowcaps=[],
        h_min=0.9, h_max=1.3)),
]

os.makedirs(out_dir, exist_ok=True)
all_ok = True
for name, spec in VARIANTS:
    result = _build_variant(name, spec)
    all_ok = all_ok and result["ok"]
    final = ak.export_glb(os.path.join(out_dir, name.lower()))
    ak.render_review(os.path.join(out_dir, name.lower()), result["mesh"],
                     (0, 0, result["height"] * 0.55), result["height"],
                     views=[("01_fronto", (0.0, -3.4, result["height"] * 0.62)),
                            ("02_diagonal", (2.8, -2.6, result["height"] * 0.7)),
                            ("03_lado", (3.4, 0.0, result["height"] * 0.5))],
                     scale_ref_pos=(1.6, 0.8), photos=False)
    print(name, "APROVADO" if result["ok"] else "COM FALHAS", "|", final)
print("MONTANHAS:", "TODAS APROVADAS" if all_ok else "HÁ FALHAS")
