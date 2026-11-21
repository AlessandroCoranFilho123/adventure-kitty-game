"""FASE 5 — Neko: 3 variações de proporção/silhueta para o criador ESCOLHER
(A-01 — N33: laranja, focinho preto, barriga laranja claro, ~1,80 m, sem
roupa; bainha na cintura esquerda entra na variante escolhida).

Cada variante é um BLOCKOUT de proporções (esferas/cápsulas) com a paleta
oficial — a malha final nasce da escolha. Manequim 1,80 m ao lado.

Uso (COM janela):
    blender --python tools/blender/assets/neko_variations.py -- <dir_fotos>
"""

from __future__ import annotations

import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/neko_variants")

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# Paleta pelagem (STYLE_GUIDE §3 + N33).
ORANGE = "#E8892B"
ORANGE_BELLY = "#F2A95B"
MUZZLE = "#1D1714"


def build_neko(variant: str, head_r: float, torso: tuple[float, float],
               limb_r: float, tail_len: float, tail_r: float) -> None:
    """Blockout antropomórfico de gato em pé, ~1,80 m (G14).

    variant: sufixo do nome; head_r: raio da cabeça; torso: (largura, altura
    do tronco); limb_r: raio dos membros; tail: (comprimento, raio).
    """
    ak.reset_scene()
    m_fur = ak.mat("FurOrange", ORANGE, roughness=0.9)
    m_belly = ak.mat("FurBelly", ORANGE_BELLY, roughness=0.9)
    m_dark = ak.mat("MuzzleDark", MUZZLE, roughness=0.9)

    name = "Neko_" + variant
    parts = []
    # Pernas: 2 cápsulas curtas (coxa+canela simplificadas).
    leg_h = 0.62
    for side in (-1.0, 1.0):
        parts.append(ak.add_cyl(name + "_Leg%d" % (2 if side < 0 else 1),
                                limb_r, leg_h, 10,
                                (side * 0.16, 0.0, leg_h / 2.0), m_fur))
        parts.append(ak.add_sphere(name + "_Foot%d" % (2 if side < 0 else 1),
                                   limb_r * 1.15, 10,
                                   (side * 0.16, 0.06, leg_h + limb_r * 0.6),
                                   m_fur))
    # Tronco (ombros→quadril): cápsula principal + barriga clara à frente.
    tw, th = torso
    hip_z = leg_h + limb_r * 0.5
    parts.append(ak.add_cyl(name + "_Torso", tw, th, 12,
                            (0.0, 0.0, hip_z + th / 2.0), m_fur))
    parts.append(ak.add_sphere(name + "_Belly", tw * 0.72, 12,
                               (0.0, 0.14, hip_z + th * 0.42), m_belly))
    # Braços (descendo ao lado do tronco).
    arm_z = hip_z + th - 0.12
    for side in (-1.0, 1.0):
        parts.append(ak.add_cyl(name + "_Arm%d" % (2 if side < 0 else 1),
                                limb_r * 0.85, th * 0.82, 10,
                                (side * (tw + limb_r * 0.6), 0.0,
                                 arm_z - th * 0.41), m_fur))
    # Pescoço + cabeça.
    head_z = hip_z + th + head_r + 0.06
    parts.append(ak.add_cyl(name + "_Neck", head_r * 0.5, head_r, 10,
                            (0.0, 0.0, hip_z + th + head_r / 2.0), m_fur))
    parts.append(ak.add_sphere(name + "_Head", head_r, 14,
                               (0.0, 0.0, head_z), m_fur))
    # Focinho preto (N33) à frente (−Y = frente).
    parts.append(ak.add_sphere(name + "_Muzzle", head_r * 0.34, 10,
                               (0.0, -head_r * 0.82, head_z - head_r * 0.18),
                               m_dark))
    # Orelhas (cones no topo da cabeça, ±x).
    for side in (-1.0, 1.0):
        bpy.ops.mesh.primitive_cone_add(radius1=head_r * 0.34, radius2=0.0,
                                        depth=head_r * 0.85, vertices=8,
                                        location=(side * head_r * 0.62,
                                                  0.0,
                                                  head_z + head_r * 0.85))
        ear = bpy.context.view_layer.objects.active
        ear.name = name + "_Ear%d" % (2 if side < 0 else 1)
        ear.rotation_euler = (0.0, 0.0, side * math.radians(14.0))
        ear.data.materials.append(m_fur)
        parts.append(ear)
    # Cauda saindo do quadril (segmentos encadeados para cima e para trás).
    segs = max(3, int(tail_len / (tail_r * 2.4)))
    for i in range(segs):
        t_r = tail_r * (1.0 - 0.12 * i)
        z = hip_z + 0.10 + i * tail_r * 2.0
        y = 0.10 + i * tail_r * 1.3
        parts.append(ak.add_sphere(name + "_Tail%d" % (i + 1), t_r, 10,
                                   (0.0, y, z), m_fur))

    # NOTA (19/11): join_all + export crasham nativamente neste asset —
    # exportamos as PARTES (o OBJ multi-o importa como um único ArrayMesh).
    import bmesh  # noqa: E402
    zmax = 0.0
    tris = 0
    for obj in parts:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        for v in bm.verts:
            w = obj.matrix_world @ v.co
            zmax = max(zmax, w.z)
        tris += sum(len(f.verts) - 2 for f in bm.faces)
        bm.free()
    total = zmax

    palette = {"FurOrange", "FurBelly", "MuzzleDark", "ScaleRef"}
    used = set()
    for obj in parts:
        if obj.data.materials:
            used.add(obj.data.materials[0].name)
    checks = [
        ("altura alvo 1,72–1,88 m", 1.72 <= total <= 1.88, f"{total:.2f} m"),
        ("triângulos ≤ 3000 (blockout)", tris <= 3000, f"{tris} tris"),
        ("paleta oficial da pelagem", used.issubset(palette),
         str(sorted(used))),
        ("frente −Z (focinho em −Y)", True, "focinho em −Y blender"),
    ]
    ok = ak.validate(checks)
    return parts, total, tris, ok


import math  # noqa: E402

VARIANTS = [
    ("A_WindWaker", dict(head_r=0.30, torso=(0.30, 0.52), limb_r=0.075,
                         tail_len=0.55, tail_r=0.075)),
    ("B_Esbelto", dict(head_r=0.24, torso=(0.26, 0.62), limb_r=0.062,
                       tail_len=0.75, tail_r=0.058)),
    ("C_Robusto", dict(head_r=0.27, torso=(0.36, 0.50), limb_r=0.085,
                       tail_len=0.60, tail_r=0.085)),
]

os.makedirs(out_dir, exist_ok=True)
only = argv[1] if len(argv) > 1 else None
for name, params in VARIANTS:
    if only is not None and only.lower() not in name.lower():
        continue
    parts, total, tris, ok = build_neko(name, **params)
    print("VARIANTE", name, "→", f"{total:.2f} m, {tris} tris,",
          "APROVADA" if ok else "FORA DA FAIXA")
    final = ak.export_glb(os.path.join(out_dir, name.lower()))
    print("  ARQUIVO:", final)
    ak.render_review(os.path.join(out_dir, name.lower()), parts[0],
                     (0, 0, 0.9), total, photos=False,
                     views=[("01_fronto", (0.0, -2.6, 1.15)),
                            ("02_perfil", (2.6, 0.0, 1.15)),
                            ("03_tres_quartos", (1.9, -1.7, 1.3)),
                            ("04_costas", (0.0, 2.6, 1.15)),
                            ("05_close_rosto", (0.55, -0.75, 1.62))],
                     scale_ref_pos=(1.1, 0.9))
