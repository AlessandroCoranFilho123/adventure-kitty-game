"""Constrói a casca da casa de Sabu (paredes com porta e janela REAIS),
mostra ao vivo no Blender (o criador assiste), renderiza fotos de
conferência e EXPORTA OBJ+MTL manualmente (sem operadores — funciona em
qualquer versão; o addon glTF do 5.3 está quebrado).

Uso (COM JANELA para o criador assistir):
    blender --python tools/blender/build_sabu_house.py -- <saida_base> <foto1.png> <foto2.png>

Gera <saida_base>.obj + <saida_base>.mtl em assets/environment/props/
(saida_base = sabu_house_shell). Mapeamento de eixos: Blender (x, y, z) ->
Godot (x, z, -y): constrói-se com y+ = fundo da casa (porta/janela) para
que essa parede caia em z = -4 no Godot. Altura = eixo z do Blender.

NOTAS de API (Blender 5.3): `bpy.context.object/active_object` não existem
mais — usar `bpy.context.view_layer.objects.active`; `read_factory_settings`
remove tudo do bpy.data, então roda antes de criar materiais/objetos; o
addon glTF do 5.3 está quebrado (usa membros removidos do Context) — por
isso a exportação OBJ é escrita manualmente.
"""

import sys
import time

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
out_base = argv[0] if len(argv) > 0 else "sabu_house_shell"
photo_door = argv[1] if len(argv) > 1 else "casa_porta.png"
photo_int = argv[2] if len(argv) > 2 else "casa_interior.png"

# Limpa a cena default ANTES de criar qualquer material/objeto.
bpy.ops.wm.read_factory_settings(use_empty=True)

MATS = {
    "WallBack": (0.5, 0.4, 0.28),
    "WallSide": (0.46, 0.36, 0.25),
    "WallFront": (0.46, 0.36, 0.25),
    "DoorFrame": (0.24, 0.17, 0.12),
    "Threshold": (0.35, 0.28, 0.2),
}

# Casca: [nome, (sx, sy, sz), (x, y, z), material]
BOXES = [
    ("Back_L", (1.1, 0.2, 3.0), (-4.45, 4.0, 1.5), "WallBack"),
    ("Back_R1", (0.4, 0.2, 3.0), (-2.9, 4.0, 1.5), "WallBack"),
    ("Back_R2", (6.1, 0.2, 3.0), (1.95, 4.0, 1.5), "WallBack"),
    ("Back_TopDoor", (0.8, 0.2, 0.8), (-3.5, 4.0, 2.6), "WallBack"),
    ("Back_BelowWin", (1.6, 0.2, 1.1), (-1.9, 4.0, 0.55), "WallBack"),
    ("Back_AboveWin", (1.6, 0.2, 0.7), (-1.9, 4.0, 2.65), "WallBack"),
    ("Wall_L", (0.2, 8.0, 3.0), (-5.0, 0.0, 1.5), "WallSide"),
    ("Wall_R", (0.2, 8.0, 3.0), (5.0, 0.0, 1.5), "WallSide"),
    ("Wall_Front", (10.0, 0.2, 3.0), (0.0, -4.0, 1.5), "WallFront"),
    ("Frame_JambL", (0.12, 0.34, 2.3), (-3.84, 4.0, 1.15), "DoorFrame"),
    ("Frame_JambR", (0.12, 0.34, 2.3), (-3.16, 4.0, 1.15), "DoorFrame"),
    ("Frame_Lintel", (0.92, 0.34, 0.14), (-3.5, 4.0, 2.27), "DoorFrame"),
    ("Door_Threshold", (0.9, 0.42, 0.08), (-3.5, 4.0, 0.04), "Threshold"),
]


def pause() -> None:
    """Deixa o criador ver a construção acontecer no viewport."""
    time.sleep(0.25)
    bpy.context.view_layer.update()


for mat_name, color in MATS.items():
    mat = bpy.data.materials.new(mat_name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.75


for name, size, loc, mat_name in BOXES:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.view_layer.objects.active
    obj.name = name
    obj.scale = size
    obj.data.materials.append(bpy.data.materials[mat_name])
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    pause()


# Luzes e câmeras para as fotos de conferência.
bpy.ops.object.light_add(type="SUN")
sun = bpy.context.view_layer.objects.active
sun.data.energy = 3.0
sun.name = "Sun"
sun.rotation_euler = (1.0, 0.0, 0.6)
pause()

bpy.ops.object.light_add(type="AREA", location=(1.5, 0.0, 2.9))
area = bpy.context.view_layer.objects.active
area.data.energy = 220.0
area.data.size = 4.0
area.rotation_euler = (0.4, 0.0, 0.0)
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


cam_door = aim_camera("CamDoor", (-1.0, -0.4, 1.7), (-3.5, 4.0, 1.1))
cam_int = aim_camera("CamInterior", (3.4, -3.2, 2.5), (-2.0, 3.2, 1.2))

scene = bpy.context.scene
scene.camera = cam_door
scene.render.resolution_x = 960
scene.render.resolution_y = 540
scene.render.filepath = photo_door
bpy.ops.render.render(write_still=True)
print("FOTO PORTA:", photo_door)

scene.camera = cam_int
scene.render.filepath = photo_int
bpy.ops.render.render(write_still=True)
print("FOTO INTERIOR:", photo_int)


# ---------------------------------------------------------------
# Exportação OBJ+MTL manual (13 caixas; winding canônico sem vn —
# o Godot calcula as normais do OBJ).
# ---------------------------------------------------------------

obj_path = out_base + ".obj"
mtl_name = out_base.rsplit("/", 1)[-1] + ".mtl"

with open(obj_path, "w", encoding="utf-8") as obj_file, \
        open(out_base + ".mtl", "w", encoding="utf-8") as mtl_file:
    obj_file.write("# Adventure Kitty — casca da casa de Sabu (G36)\n")
    obj_file.write("mtllib " + mtl_name + "\n")
    mtl_file.write("# Adventure Kitty — casca da casa de Sabu (G36)\n")
    for mat_name, color in MATS.items():
        mtl_file.write("newmtl %s\nKd %.3f %.3f %.3f\n" % (
            mat_name, color[0], color[1], color[2]))
    vertex = 0
    for name, size, loc, mat_name in BOXES:
        sx, sy, sz = size
        cx, cy, cz = loc
        hx, hy, hz = sx / 2.0, sy / 2.0, sz / 2.0
        # conversão de eixos Blender -> Godot: (x, y, z)_B -> (x, z, -y)_G
        corners_b = [
            (cx - hx, cy - hy, cz - hz), (cx + hx, cy - hy, cz - hz),
            (cx + hx, cy + hy, cz - hz), (cx - hx, cy + hy, cz - hz),
            (cx - hx, cy - hy, cz + hz), (cx + hx, cy - hy, cz + hz),
            (cx + hx, cy + hy, cz + hz), (cx - hx, cy + hy, cz + hz),
        ]
        corners = [(c[0], c[2], -c[1]) for c in corners_b]
        # quads com winding CLOCKWISE visto de fora (convenção de front
        # face do Godot 4) — visíveis por dentro da casa.
        quads = [
            (4, 3, 2, 1),   # -Z
            (8, 7, 6, 5),   # +Z
            (5, 6, 2, 1),   # -Y
            (8, 7, 3, 4),   # +Y
            (6, 7, 3, 2),   # +X
            (4, 8, 5, 1),   # -X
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
