"""Constrói o SANTUÁRIO ao norte de Kirigakure (terraço, colunas, muros com
os vãos das portas e altar do boss) e exporta OBJ+MTL manualmente.

Uso (COM JANELA para o criador assistir):
    blender --python tools/blender/build_sabu_sanctuary.py -- <saida_base> <foto1.png> <foto2.png>

Gera <saida_base>.obj + <saida_base>.mtl (Godot importa como Mesh; os
colisores são Godot-side no kirigakure_environment.tscn).

Mapeamento: Blender (x, y, z) -> Godot (x, z, -y). O santuário fica em
Godot z -86..-110 => Blender y +86..+110; altura = z do Blender.
"""

import math
import sys
import time

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
out_base = argv[0] if len(argv) > 0 else "sabu_sanctuary"
photo_entrance = argv[1] if len(argv) > 1 else "santuario_entrada.png"
photo_altar = argv[2] if len(argv) > 2 else "santuario_altar.png"

# Limpa a cena default ANTES de criar qualquer material/objeto.
bpy.ops.wm.read_factory_settings(use_empty=True)

STONE = (0.45, 0.44, 0.42)
STONE_DARK = (0.38, 0.37, 0.35)
GOLD_TRIM = (0.72, 0.58, 0.26)

MATS = {
    "SanctStone": STONE,
    "SanctStoneDark": STONE_DARK,
    "SanctGold": GOLD_TRIM,
}


def pause() -> None:
    time.sleep(0.25)
    bpy.context.view_layer.update()


def link(obj):
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    return obj


def material(name, color):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.85
    return mat


for name, color in MATS.items():
    material(name, color)


# Terraplano (terraço elevado 0.6 m) — Godot z -86..-110 => Blender y 86..110.
BOXES = [
    ("Terrace", (20.0, 24.0, 0.7), (0.0, 98.0, 0.25), "SanctStone"),
    # RampWalk de entrada (sube 0.6 ao longo de 3 m) — rotacionada depois.
    ("TerraceRamp", (2.2, 3.4, 0.35), (0.0, 84.9, 0.22), "SanctStoneDark"),
    # Perímetro: fundo + laterais + frente com vão de entrada (x -2..2).
    ("Wall_Back", (20.0, 0.4, 4.9), (0.0, 109.8, 3.05), "SanctStoneDark"),
    ("Wall_SideW", (0.4, 24.0, 4.9), (-9.8, 98.0, 3.05), "SanctStone"),
    ("Wall_SideE", (0.4, 24.0, 4.9), (9.8, 98.0, 3.05), "SanctStone"),
    ("Wall_FrontL", (8.0, 0.4, 4.9), (-6.0, 86.2, 3.05), "SanctStone"),
    ("Wall_FrontR", (8.0, 0.4, 4.9), (6.0, 86.2, 3.05), "SanctStone"),
    ("Wall_FrontTop", (4.0, 0.4, 1.7), (0.0, 86.2, 4.65), "SanctStoneDark"),
    # Muro interno 1 (porta 2 — vão x -1.1..1.1) + verga.
    ("Wall_Inner1L", (8.9, 0.4, 4.9), (-5.55, 96.0, 3.05), "SanctStone"),
    ("Wall_Inner1R", (8.9, 0.4, 4.9), (5.55, 96.0, 3.05), "SanctStone"),
    ("Wall_Inner1Top", (2.2, 0.4, 2.1), (0.0, 96.0, 4.45), "SanctStoneDark"),
    # Muro interno 2 (porta do boss — vão x -1.1..1.1) + verga.
    ("Wall_Inner2L", (8.9, 0.4, 4.9), (-5.55, 104.0, 3.05), "SanctStone"),
    ("Wall_Inner2R", (8.9, 0.4, 4.9), (5.55, 104.0, 3.05), "SanctStone"),
    ("Wall_Inner2Top", (2.2, 0.4, 2.1), (0.0, 104.0, 4.45), "SanctStoneDark"),
    # Altar do boss (sala final).
    ("BossAltar", (3.0, 1.2, 1.1), (0.0, 108.2, 1.15), "SanctStoneDark"),
    ("BossAltarTrim", (3.4, 0.24, 1.3), (0.0, 108.2, 0.72), "SanctGold"),
]

for name, size, loc, mat in BOXES:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.view_layer.objects.active
    obj.name = name
    obj.scale = size
    obj.data.materials.append(bpy.data.materials[mat])
    link(obj)
    pause()

# RampWalk inclinado (sobe 0.6 em 3 m => ângulo ~0.197 rad).
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.0, 85.1, 0.28))
ramp = bpy.context.view_layer.objects.active
ramp.name = "Terrace_Ramp"
ramp.scale = (2.2, 3.15, 0.3)
ramp.rotation_euler = (math.radians(11.3), 0.0, 0.0)
ramp.data.materials.append(bpy.data.materials["SanctStoneDark"])
link(ramp)
pause()

# Colunas (2 na entrada, 4 no pátio interno).
for i, (cx, cy) in enumerate([(-8.6, 88.5), (8.6, 88.5), (-8.6, 95.0),
                              (8.6, 95.0), (-8.6, 103.0), (8.6, 103.0)]):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.mesh.primitive_cylinder_add(radius=0.55, depth=4.9,
                                        location=(cx, cy, 3.05))
    column = bpy.context.view_layer.objects.active
    column.name = "Column%d" % (i + 1)
    column.data.materials.append(bpy.data.materials["SanctStone"])
    link(column)
    pause()

# Toque dourado: ornamento no altar + braseiros na entrada.
bpy.ops.object.select_all(action="DESELECT")
bpy.ops.mesh.primitive_torus_add(major_segments=24, minor_segments=10,
                                 major_radius=0.55, minor_radius=0.09,
                                 location=(0.0, 108.2, 1.85))
trim = bpy.context.view_layer.objects.active
trim.name = "AltarTrim"
trim.rotation_euler = (math.radians(90), 0.0, 0.0)
trim.data.materials.append(bpy.data.materials["SanctGold"])
link(trim)
pause()

bpy.ops.object.light_add(type="SUN")
sun = bpy.context.view_layer.objects.active
sun.data.energy = 3.0
sun.name = "Sun"
sun.rotation_euler = (0.9, 0.0, 0.5)
pause()

bpy.ops.object.light_add(type="AREA", location=(0.0, 96.0, 5.4))
area = bpy.context.view_layer.objects.active
area.data.energy = 320.0
area.data.size = 12.0
area.rotation_euler = (0.0, 0.0, 0.0)
pause()


def aim_camera(name, location, target):
    from mathutils import Vector

    bpy.ops.object.camera_add(location=location)
    cam = bpy.context.view_layer.objects.active
    cam.name = name
    direction = (Vector(target) - Vector(location)).normalized()
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    pause()
    return cam


# Luzes de verificação DENTRO das câmaras (não são exportadas — o OBJ
# exporta somente os BOXES de parede/terraço).
for light_pos in [(0.0, 92.0, 4.6), (0.0, 100.0, 4.6), (0.0, 107.0, 4.6)]:
    bpy.ops.object.light_add(type="POINT", location=light_pos)
    point = bpy.context.view_layer.objects.active
    point.data.energy = 900.0
    point.data.shadow_soft_size = 1.5
    link(point)
pause()

cam_entrance = aim_camera("CamEntrance", (0.0, 88.8, 3.4), (0.0, 1.6, 96.5))
cam_altar = aim_camera("CamAltar", (2.6, 99.5, 2.0), (0.0, 1.3, 108.2))

scene = bpy.context.scene
scene.camera = cam_entrance
scene.render.resolution_x = 960
scene.render.resolution_y = 540
scene.render.filepath = photo_entrance
bpy.ops.render.render(write_still=True)
print("FOTO ENTRADA:", photo_entrance)

scene.camera = cam_altar
scene.render.filepath = photo_altar
bpy.ops.render.render(write_still=True)
print("FOTO ALTAR:", photo_altar)


# Exporta OBJ+MTL manual (mesmo writer do pipeline; eixos convertidos).
obj_path = out_base + ".obj"
mtl_name = out_base.rsplit("/", 1)[-1] + ".mtl"

with open(obj_path, "w", encoding="utf-8") as obj_file, \
        open(out_base + ".mtl", "w", encoding="utf-8") as mtl_file:
    obj_file.write("# Adventure Kitty — santuário do boss (G36/G38)\n")
    obj_file.write("mtllib " + mtl_name + "\n")
    mtl_file.write("# Adventure Kitty — santuário do boss (G36/G38)\n")
    for mat_name, color in MATS.items():
        mtl_file.write("newmtl %s\nKd %.3f %.3f %.3f\n" % (
            mat_name, color[0], color[1], color[2]))
    vertex = 0
    for name, size, loc, mat_name in BOXES:
        sx, sy, sz = size
        cx, cy, cz = loc
        hx, hy, hz = sx / 2.0, sy / 2.0, sz / 2.0
        corners_b = [
            (cx - hx, cy - hy, cz - hz), (cx + hx, cy - hy, cz - hz),
            (cx + hx, cy + hy, cz - hz), (cx - hx, cy + hy, cz - hz),
            (cx - hx, cy - hy, cz + hz), (cx + hx, cy - hy, cz + hz),
            (cx + hx, cy + hy, cz + hz), (cx - hx, cy + hy, cz + hz),
        ]
        # Blender -> Godot: (x, y, z)_B -> (x, z, -y)_G
        corners = [(c[0], c[2], -c[1]) for c in corners_b]
        quads = [
            (1, 2, 3, 4),   # -Z_godot... winding CW visto de fora (Godot)
            (5, 6, 7, 8),
            (1, 2, 6, 5),
            (4, 3, 7, 8),
            (2, 3, 7, 6),
            (1, 5, 8, 4),
        ]
        obj_file.write("o " + name + "\n")
        obj_file.write("usemtl " + mat_name + "\n")
        for corner in corners:
            vertex += 1
            obj_file.write("v %.4f %.4f %.4f\n" % corner)
        for quad in quads:
            a, b, c, d = quad
            obj_file.write("f %d %d %d %d\n" % (
                vertex - 8 + a, vertex - 8 + b,
                vertex - 8 + c, vertex - 8 + d))
    print("CASCA EXPORTADA:", obj_path)

print("BLENDER PRONTO — janela aberta para o criador orbitar.")
