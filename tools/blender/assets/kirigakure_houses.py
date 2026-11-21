"""ASSET Fase 4: as casas de Kirigakure (A-08/N33 — 10 casas, 3 variantes
machiya) reconstruídas do zero com TEXTURAS do kit Pixel Fantasy (CC0 —
crops em assets/environment/props/house_*.png). Frente −Z, pivô na base,
colisores Godot-side ajustados ao corpo (correção N33: os assemblies tinham
colisão longe da estrutura).

Uso (COM janela):
    blender --python tools/blender/assets/kirigakure_houses.py -- <dir_revista>

Gera: house_worker/house_shop/house_grande .obj/.mtl + fotos por variante.
O MTL referencia as texturas pelo NOME (mesmo diretório do OBJ no Godot:
assets/environment/props/house_*.png).
"""

from __future__ import annotations

import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/houses")

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

ROOF_ANGLE = math.radians(26.0)


def build_house(name: str, w: float, d: float, wall_h: float, door_w: float,
                door_x: float, windows: list[float]) -> dict:
    """Machiya: piso + 4 paredes (frente de madeira com porta/janelas,
    lados/back em reboco), gtelado com oitões retos e telhado de telhas.
    Frente = +Y do Blender (→ −Z do Godot). Pivô na base (z=0)."""
    ak.reset_scene()

    m_wood = ak.mat("HouseWood", "#8a6238", roughness=0.85,
                    texture="house_wall_wood.png")
    m_plaster = ak.mat("HousePlaster", "#c9bfa8", roughness=0.9,
                       texture="house_wall_plaster.png")
    m_roof = ak.mat("HouseRoof", "#596266", roughness=0.9,
                    texture="house_roof_tiles.png")
    m_beam = ak.mat("HouseBeam", "#5e4530", roughness=0.9,
                    texture="house_beam_wood.png")

    parts = []
    t = 0.12  # espessura das paredes

    # Piso (sala tábuas) — levemente mais largo que as paredes.
    parts.append(ak.add_box(name + "_Floor", (w + 0.3, d + 0.3, 0.16),
                            (0.0, 0.0, 0.08), m_beam))

    # Parede frontal (+Y): dois segmentos + verga sobre a porta.
    side = (w - door_w) / 2.0
    seg_w = side - t
    parts.append(ak.add_box(name + "_FrontL", (seg_w, t, wall_h),
                            (-(door_w / 2.0 + seg_w / 2.0), d / 2.0 - t / 2.0,
                             wall_h / 2.0), m_wood))
    parts.append(ak.add_box(name + "_FrontR", (seg_w, t, wall_h),
                            (door_w / 2.0 + seg_w / 2.0, d / 2.0 - t / 2.0,
                             wall_h / 2.0), m_wood))
    parts.append(ak.add_box(name + "_FrontTop", (door_w, t, wall_h - 2.05),
                            (door_x, d / 2.0 - t / 2.0,
                             2.05 + (wall_h - 2.05) / 2.0), m_wood))
    # Porta (painel escuro no vão).
    parts.append(ak.add_box(name + "_Door", (door_w, t * 0.6, 2.05),
                            (door_x, d / 2.0 - t / 2.0, 2.05 / 2.0), m_beam))

    # Janelas (painéis escuros na parede frontal).
    for i, wx in enumerate(windows):
        parts.append(ak.add_box(name + "_Window%d" % (i + 1),
                                (0.8, t * 0.5, 0.62),
                                (wx, d / 2.0 - t / 2.0, 1.62), m_beam))

    # Paredes traseira e laterais (reboco).
    parts.append(ak.add_box(name + "_Back", (w, t, wall_h),
                            (0.0, -d / 2.0 + t / 2.0, wall_h / 2.0), m_plaster))
    parts.append(ak.add_box(name + "_SideL", (t, d - 2 * t, wall_h),
                            (-w / 2.0 + t / 2.0, 0.0, wall_h / 2.0),
                            m_plaster))
    parts.append(ak.add_box(name + "_SideR", (t, d - 2 * t, wall_h),
                            (w / 2.0 - t / 2.0, 0.0, wall_h / 2.0), m_plaster))
    # Oitões (penas retangulares — os taludes do telhado cobrem por fora).
    gable_h = (d / 2.0 + 0.45) * math.tan(ROOF_ANGLE)
    for side in (-1.0, 1.0):
        parts.append(ak.add_box(name + "_Gable%d" % (2 if side < 0 else 1),
                                (t, d - 2 * t, gable_h),
                                (side * (w / 2.0 - t / 2.0), 0.0,
                                 wall_h + gable_h / 2.0), m_plaster))

    # Telhado: 2 taludes de telhas + cumeeira (overhang 0.45 no fundo/frontal
    # e 0.45 nas laterais). Correção do criador (21/11/2026): cada talude vai
    # da CUMEEIRA (y=0) até o beiral (y=±slope_run) e desce PARA FORA — o
    # sinal antigo (+side) inclinava o beiral para cima (telhado em "V"
    # invertido) e o centro ficava além do beiral.
    slope_run = d / 2.0 + 0.45
    slope_len = math.sqrt(slope_run ** 2 + gable_h ** 2)
    slope_mid_z = wall_h + gable_h / 2.0
    for side in (-1.0, 1.0):
        bpy.ops.mesh.primitive_cube_add(size=1.0,
                                        location=(0.0,
                                                  side * slope_run / 2.0,
                                                  slope_mid_z + 0.05))
        slab = bpy.context.view_layer.objects.active
        slab.name = name + "_Roof%d" % (2 if side < 0 else 1)
        slab.scale = (w + 0.9, slope_len + 0.1, 0.09)
        slab.rotation_euler = (-side * ROOF_ANGLE, 0.0, 0.0)
        slab.data.materials.append(m_roof)
        parts.append(slab)
    parts.append(ak.add_box(name + "_Ridge", (w + 0.9, 0.30, 0.14),
                            (0.0, 0.0, wall_h + gable_h + 0.16), m_beam))

    house = ak.join_all(parts, name)
    bpy.ops.object.shade_flat()

    import bmesh  # noqa: E402
    bm = bmesh.new()
    bm.from_mesh(house.data)
    zmin = min(v.co.z for v in bm.verts)
    zmax = max(v.co.z for v in bm.verts)
    xs = [v.co.x for v in bm.verts]
    bm.free()
    total_h = zmax - zmin
    width = max(xs) - min(xs)
    tris = ak.tri_count(house)

    palette = {"HouseWood", "HousePlaster", "HouseRoof", "HouseBeam",
               "ScaleRef"}
    used = {slot.material.name for slot in house.material_slots}
    checks = [
        ("largura alvo %.1f m" % w, abs(width - (w + 0.9)) < 0.1,
         f"{width:.2f} m"),
        ("altura total 3,1–3,8 m", 3.1 <= total_h <= 3.8, f"{total_h:.2f} m"),
        ("pivô na base", abs(zmin) < 0.02, f"zmin={zmin:.3f}"),
        ("triângulos ≤ 3000", tris <= 3000, f"{tris} tris"),
        ("materiais com textura", used.issubset(palette), str(sorted(used))),
        ("nome prefixado", house.name == name, house.name),
    ]
    ok = ak.validate(checks)
    return {"mesh": house, "ok": ok, "tris": tris, "height": total_h}


VARIANTS = [
    ("HouseWorker", dict(w=3.6, d=2.8, wall_h=2.35, door_w=0.95, door_x=0.0,
                         windows=[1.15])),
    ("HouseShop", dict(w=4.2, d=3.0, wall_h=2.5, door_w=1.4, door_x=-0.45,
                       windows=[1.3, -1.45])),
    ("HouseGrande", dict(w=4.6, d=3.2, wall_h=2.5, door_w=1.0, door_x=-1.0,
                         windows=[0.95, 1.7])),
]

os.makedirs(out_dir, exist_ok=True)
all_ok = True
for name, params in VARIANTS:
    result = build_house(name, **params)
    all_ok = all_ok and result["ok"]
    final = ak.export_glb(os.path.join(out_dir, name.lower()))
    ak.render_review(os.path.join(out_dir, name.lower()), result["mesh"],
                     (0, 0, 1.55), result["height"],
                     views=[("01_fronto", (0.0, -5.6, 2.0)),
                            ("02_diagonal", (4.6, -4.2, 2.6)),
                            ("03_lado", (5.6, 0.0, 2.0)),
                            ("04_de_dentro", (0.0, 1.4, 1.6)),
                            ("05_close_porta", (1.2, 2.2, 1.5))],
                     scale_ref_pos=(3.1, 1.2), photos=False)
    print(name, "APROVADO" if result["ok"] else "COM FALHAS", "|", final)
print("CASAS:", "TODAS APROVADAS" if all_ok else "HÁ FALHAS")
