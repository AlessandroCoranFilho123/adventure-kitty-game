"""ASSET Fase 4: Cajado-bengala de Sabu (A-11 — N33: madeira simples com
ponta curvada em espiral; ~1,0 m de bengala) e Cinta com frasco (A-12 —
N33: verde, 1 frasco). Cel shading Wind Waker (G39), pivôs na base.

Uso (COM janela):
    blender --python tools/blender/assets/sabu_staff_sash.py -- <dir_revista>

Gera: sabu_staff.obj/.mtl e sabu_sash.obj/.mtl + fotos por asset.
"""

from __future__ import annotations

import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = os.path.abspath(argv[0]) if len(argv) > 0 \
        else os.path.abspath("build/blender_review/sabu_kit")

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import lib_ak as ak  # noqa: E402

# ============== CAJADO-BENGALA ==============
ak.reset_scene()

m_wood = ak.mat("WoodStaff", "#6E4B30", roughness=0.9)
m_wood_light = ak.mat("WoodStaffLight", "#8A6238", roughness=0.9)

parts = []
# Corpo (levemente afunilado: 2 cilindros).
parts.append(ak.add_cyl("Staff_Shaft", 0.028, 0.62, 8, (0.0, 0.0, 0.31),
                        m_wood))
parts.append(ak.add_cyl("Staff_ShaftTop", 0.024, 0.28, 8, (0.0, 0.0, 0.76),
                        m_wood))
# Base reforçada (bengala apoia no chão).
parts.append(ak.add_cyl("Staff_Foot", 0.036, 0.05, 8, (0.0, 0.0, 0.025),
                        m_wood_light))
# Ponta curvada em ESPIRAL (N33): anel no topo + meia-volta descendo.
bpy.ops.mesh.primitive_torus_add(major_radius=0.058, minor_radius=0.024,
                                 major_segments=12, minor_segments=6,
                                 location=(0.0, 0.030, 0.875))
curl_obj = bpy.context.view_layer.objects.active
curl_obj.name = "Staff_Curl"
curl_obj.rotation_euler = (math.pi / 2, 0.0, 0.0)
curl_obj.data.materials.append(m_wood)
parts.append(curl_obj)
inner = bpy.ops.mesh.primitive_torus_add(major_radius=0.034, minor_radius=0.022,
                                         major_segments=10, minor_segments=6,
                                         location=(0.0, 0.030, 0.78))
inner_obj = bpy.context.view_layer.objects.active
inner_obj.name = "Staff_CurlInner"
inner_obj.rotation_euler = (math.pi / 2, 0.0, 0.0)
inner_obj.data.materials.append(m_wood)
parts.append(inner_obj)

# SEM bevel: em prop pequeno o bevel é sub-pixel da câmera e duplica a
# geometria — a definição de aresta vem do outline do toon (G39).
staff = ak.join_all(parts, "SabuStaff")
bpy.ops.object.shade_flat()

import bmesh  # noqa: E402

bm = bmesh.new()
bm.from_mesh(staff.data)
zmin = min(v.co.z for v in bm.verts)
zmax = max(v.co.z for v in bm.verts)
bm.free()
height = zmax - zmin
tris = ak.tri_count(staff)

palette = {"WoodStaff", "WoodStaffLight", "ScaleRef"}
used = {slot.material.name for slot in staff.material_slots}
checks = [
    ("altura de bengala 0,95–1,15 m", 0.95 <= height <= 1.15, f"{height:.2f} m"),
    ("pivô na base (apoio no chão)", abs(zmin) < 0.02, f"zmin={zmin:.3f}"),
    ("triângulos ≤ 600", tris <= 600, f"{tris} tris"),
    ("materiais dentro da paleta", used.issubset(palette), str(sorted(used))),
    ("nome prefixado", staff.name == "SabuStaff", staff.name),
]
ok_staff = ak.validate(checks)
final_staff = ak.export_glb(os.path.join(out_dir, "sabu_staff"))
ak.render_review(os.path.join(out_dir, "staff"), staff, (0, 0, 0.5), height,
                 views=[("01_lado", (1.5, -0.9, 0.5), (0.0, 0.0, 0.5)),
                        ("02_diagonal", (1.2, -1.0, 0.95), (0.0, 0.0, 0.6)),
                        ("03_lado_oposto", (-1.5, -0.9, 0.5), (0.0, 0.0, 0.5)),
                        ("04_topo", (0.0, -1.3, 1.3), (0.0, 0.0, 0.6)),
                        ("05_close_curl", (0.45, -0.3, 0.95),
                         (0.0, 0.03, 0.87))],
                 scale_ref_pos=(0.6, 0.9))
print("CAJADO:", "APROVADO" if ok_staff else "COM FALHAS", "|", final_staff)

# ============== CINTA COM FRASCO ==============
ak.reset_scene()

m_green = ak.mat("SashGreen", "#5FA05A", roughness=0.85)
m_green_dark = ak.mat("SashGreenDark", "#3E7A3C", roughness=0.85)
m_potion = ak.mat("PotionGreen", "#7FC46A", roughness=0.4)
m_cork = ak.mat("Cork", "#8A6238", roughness=0.9)

parts = []
# Faixa da cinta (loop achatado, como pendurada).
bpy.ops.mesh.primitive_torus_add(major_radius=0.21, minor_radius=0.045,
                                 major_segments=14, minor_segments=6,
                                 location=(0.0, 0.0, 0.24))
band = bpy.context.view_layer.objects.active
band.name = "Sash_Band"
band.scale = (1.0, 0.45, 1.0)
band.data.materials.append(m_green)
parts.append(band)
# Dobra central (onde a cinta cruza) — faixa vertical escura.
parts.append(ak.add_box("Sash_Fold", (0.08, 0.13, 0.20), (0.0, 0.0, 0.20),
                        m_green_dark))
# Frasco único (verde — N33) pendurado na frente.
parts.append(ak.add_cyl("Sash_Bottle", 0.038, 0.10, 8, (0.0, -0.10, 0.10),
                        m_potion))
parts.append(ak.add_sphere("Sash_BottleBase", 0.038, 8, (0.0, -0.10, 0.045),
                           m_potion))
parts.append(ak.add_cyl("Sash_Cork", 0.016, 0.035, 6, (0.0, -0.10, 0.17),
                        m_cork))
# Alça do frasco (cordão curto).
parts.append(ak.add_cyl("Sash_String", 0.008, 0.09, 5, (0.0, -0.10, 0.19),
                        m_green_dark))

# Sem bevel (mesma razão do cajado).
sash = ak.join_all(parts, "SabuSash")
bpy.ops.object.shade_flat()

bm = bmesh.new()
bm.from_mesh(sash.data)
zmin = min(v.co.z for v in bm.verts)
zmax = max(v.co.z for v in bm.verts)
bm.free()
height = zmax - zmin
tris = ak.tri_count(sash)

palette = {"SashGreen", "SashGreenDark", "PotionGreen", "Cork", "ScaleRef"}
used = {slot.material.name for slot in sash.material_slots}
checks = [
    ("altura pendurada achatada 0,25–0,40 m", 0.25 <= height <= 0.40,
     f"{height:.2f} m"),
    ("pivô na base", abs(zmin) < 0.02, f"zmin={zmin:.3f}"),
    ("triângulos ≤ 600", tris <= 600, f"{tris} tris"),
    ("materiais dentro da paleta", used.issubset(palette), str(sorted(used))),
    ("nome prefixado", sash.name == "SabuSash", sash.name),
]
ok_sash = ak.validate(checks)
final_sash = ak.export_glb(os.path.join(out_dir, "sabu_sash"))
ak.render_review(os.path.join(out_dir, "sash"), sash, (0, 0, 0.22), height,
                 views=[("01_fronto", (0.0, -1.4, 0.26), (0.0, 0.0, 0.20)),
                        ("02_diagonal", (1.0, -1.0, 0.4), (0.0, 0.0, 0.20)),
                        ("03_lado", (1.4, 0.0, 0.24), (0.0, 0.0, 0.20)),
                        ("04_tras", (0.0, 1.4, 0.26), (0.0, 0.0, 0.20)),
                        ("05_close_frasco", (0.35, -0.55, 0.14),
                         (0.0, -0.10, 0.08))],
                 scale_ref_pos=(0.75, 1.2))
print("CINTA:", "APROVADA" if ok_sash else "COM FALHAS", "|", final_sash)
