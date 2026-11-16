"""Exporta a Espada Comum (weapon_common_sword) para glTF/GLB.

Piloto do fluxo de modelagem por script (PR19 — Blender headless):
    blender --background --python tools/blender/export_common_sword.py -- <saida.glb>

Modelo construído ao longo do +Y do Blender (punho na origem, ponta em
y≈0.95); na exportação glTF (Y-up) a lâmina fica apontando para −Z, que é
o eixo da espada procedural no WeaponPivot do player (G31 — estilizado,
geometria limpa; material metálico flat).
"""

import math
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
out_path = argv[0] if argv else "common_sword.glb"


def material(name: str, color, metallic: float, roughness: float):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    return mat


STEEL = material("SwordSteel", (0.72, 0.75, 0.80), 0.7, 0.3)
GOLD = material("SwordGold", (0.8, 0.64, 0.24), 0.8, 0.35)
LEATHER = material("SwordLeather", (0.28, 0.22, 0.18), 0.0, 0.8)


def link(obj):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.scene.collection.objects.link(obj)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    return obj


# Punho (couro) + castão — origem = ponto onde a mão segura.
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_cylinder_add(radius=0.024, depth=0.15,
                                    location=(0.0, 0.06, 0.0),
                                    rotation=(math.pi / 2, 0.0, 0.0))
grip = link(bpy.context.object)
grip.name = "Grip"
grip.data.materials.append(LEATHER)

bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.032, location=(0.0, -0.015, 0.0),
                                     segments=16, ring_count=8)
pommel = link(bpy.context.object)
pommel.name = "Pommel"
pommel.data.materials.append(GOLD)

# Guarda (dourada) — barra transversal.
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.155, 0.0))
guard = link(bpy.context.object)
guard.name = "Guard"
guard.scale = (0.17, 0.03, 0.06)
guard.data.materials.append(GOLD)

# Lâmina (aço) — corpo reto + ponta cônica.
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 0.50, 0.0))
blade = link(bpy.context.object)
blade.name = "Blade"
blade.scale = (0.06, 0.62, 0.02)
blade.data.materials.append(STEEL)

bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_cone_add(radius1=0.03, radius2=0.0, depth=0.16,
                                location=(0.0, 0.905, 0.0),
                                rotation=(math.pi / 2, 0.0, 0.0))
tip = link(bpy.context.object)
tip.name = "Tip"
tip.data.materials.append(STEEL)

# Exporta somente os objetos da espada.
bpy.ops.object.select_all(action="DESELECT")
for obj in bpy.context.scene.collection.objects:
    if obj.name in {"Grip", "Pommel", "Guard", "Blade", "Tip"}:
        obj.select_set(True)
bpy.ops.export_scene.gltf(filepath=out_path, export_format="GLB",
                          use_selection=True, export_yup=True)
print("ESPADA EXPORTADA:", out_path)
