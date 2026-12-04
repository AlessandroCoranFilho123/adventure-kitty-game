"""Biblioteca comum do pipeline de assets Adventure Kitty (PR19 — Blender 5.3).

Uso pelos scripts em tools/blender/assets/<id>.py:

    import sys, os
    sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    import lib_ak as ak

    ak.reset_scene()
    stone = ak.mat("StoneBase", "#9AA3A6")
    ... primitivas ...
    ak.validate([...checklist...])
    ak.export_glb(out_path)
    ak.render_review(out_dir, subject_objects, scale_ref=True)

Gotchas Blender 5.3 (ver docs/asset_production/ASSET_PIPELINE.md, Parte III):
  - bpy.context.object/active_object NÃO existem → view_layer.objects.active.
  - read_factory_settings(use_empty=True) remove TODO o bpy.data → chamar
    ANTES de criar materiais (reset_scene faz isso).
  - Export glTF é INSTÁVEL no 5.3 (addon quebrado em algumas versões) —
    export_glb tenta glb e cai no fallback OBJ+MTL se falhar.
"""

from __future__ import annotations

import colorsys
import os
import sys
from typing import Callable, Iterable

import bpy
from mathutils import Vector

GODOT_M_PER_UNIT = 1.0  # 1 unidade Blender = 1 m (escala do jogo — G14)


# ---------------------------------------------------------------- cena ----
def reset_scene() -> None:
    """Cena vazia com luz de estudo — chamar ANTES de criar materiais."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.object.light_add(type="SUN", location=(4.0, -4.0, 8.0))
    sun = bpy.context.view_layer.objects.active
    sun.data.energy = 3.0
    sun.rotation_euler = (0.7, 0.0, 0.6)
    bpy.ops.object.light_add(type="SUN", location=(-6.0, 6.0, 6.0))
    fill = bpy.context.view_layer.objects.active
    fill.data.energy = 1.2
    fill.rotation_euler = (1.0, 0.0, -1.2)


def active() -> bpy.types.Object:
    return bpy.context.view_layer.objects.active


# ------------------------------------------------------------ materiais ----
def _hex_to_rgb(hex_color: str) -> tuple[float, float, float]:
    h = hex_color.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def mat(name: str, hex_color: str, roughness: float = 0.9,
        texture: str | None = None) -> bpy.types.Material:
    """Material flat do guia (base_color + roughness alta).  =
    arquivo de imagem (mesmo diretório do OBJ exportado) — o writer OBJ
    escreve map_Kd para ele (casas com texturas — N33)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    r, g, b = _hex_to_rgb(hex_color)
    bsdf.inputs["Base Color"].default_value = (r, g, b, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    if texture:
        m["_ak_texture"] = texture
    return m


# ----------------------------------------------------------- primitivas ----
def _finish(obj: bpy.types.Object, name: str, material: bpy.types.Material,
            location: tuple[float, float, float]) -> bpy.types.Object:
    obj.name = name
    obj.data.name = name
    obj.location = location
    obj.data.materials.append(material)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    return obj


def add_cyl(name: str, radius: float, height: float, segments: int,
            location: tuple[float, float, float],
            material: bpy.types.Material) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cylinder_add(radius=radius, depth=height,
                                        vertices=segments, location=location)
    return _finish(active(), name, material, location)


def add_box(name: str, size: tuple[float, float, float],
            location: tuple[float, float, float],
            material: bpy.types.Material) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = active()
    obj.scale = size
    # location/rotation=False: assar SÓ a escala — o apply do 5.3 também
    # assa a localização (default True) e _finish() re-seta obj.location,
    # o que dobrava a posição de cada peça no join_all.
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _finish(obj, name, material, location)


def add_sphere(name: str, radius: float, segments: int,
               location: tuple[float, float, float],
               material: bpy.types.Material) -> bpy.types.Object:
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, segments=segments,
                                         ring_count=max(4, segments // 2),
                                         location=location)
    bpy.ops.object.shade_smooth()
    return _finish(active(), name, material, location)


def add_cone(name: str, radius_bottom: float, height: float, segments: int,
             location: tuple[float, float, float],
             material: bpy.types.Material) -> bpy.types.Object:
    bpy.ops.mesh.primitive_cone_add(radius1=radius_bottom, radius2=0.0,
                                    depth=height, vertices=segments,
                                    location=location)
    return _finish(active(), name, material, location)


def bevel(obj: bpy.types.Object, width: float = 0.01, segments: int = 1) -> None:
    """Bevel sutil — quebra a dureza das arestas no toon shading."""
    mod = obj.modifiers.new("Bevel", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.limit_method = "ANGLE"
    mod.angle_limit = 0.5


def join_all(objects: Iterable[bpy.types.Object], name: str) -> bpy.types.Object:
    """Junta tudo num objeto único nomeado via bmesh (SEM operadores — o
    bpy.ops.object.join falha sem contexto de janela 3D no 5.3). Avalia
    modificadores (bevel) via depsgraph."""
    import bmesh
    # Blender 5.3: matrix_world só reflete scale/rotation_euler após um
    # update do view_layer — sem isto, objetos com transformação crua
    # (taludes do telhado) juntam com a matriz vencida.
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    mats: list[bpy.types.Material] = []
    bm = bmesh.new()
    for o in objects:
        oe = o.evaluated_get(deps)
        me = oe.to_mesh()
        tmp = bmesh.new()
        tmp.from_mesh(me)
        tmp.transform(o.matrix_world)
        for f in tmp.faces:
            src = f.material_index
            m = o.data.materials[src] if src < len(o.data.materials) else None
            if m is not None and m not in mats:
                mats.append(m)
            f.material_index = mats.index(m) if m in mats else 0
        holder = bpy.data.meshes.new("tmp_" + o.name)
        tmp.to_mesh(holder)
        bm.from_mesh(holder)
        tmp.free()
        bpy.data.meshes.remove(holder)
        oe.to_mesh_clear()
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    for m in mats:
        mesh.materials.append(m)
    bpy.context.scene.collection.objects.link(obj)
    # Remove as peças-fonte (sem isto o OBJ sai com a geometria DUPLICADA:
    # as partes originais + a cópia unida).
    for o in objects:
        bpy.data.objects.remove(o, do_unlink=True)
    return obj


# ---------------------------------------------------------- verificação ----
def validate(checks: list[tuple[str, bool, str]]) -> bool:
    """Recebe [(descrição, ok, detalhe)] — imprime e devolve o veredito."""
    ok_all = True
    print("=== VALIDACAO DO ASSET ===")
    for desc, ok, detail in checks:
        status = "OK " if ok else "FAIL"
        print(f"  [{status}] {desc}" + (f" — {detail}" if detail else ""))
        ok_all = ok_all and ok
    print("=== VALIDACAO:", "PASS" if ok_all else "FAIL", "===")
    return ok_all


def tri_count(obj: bpy.types.Object) -> int:
    """Triângulos reais (quads/ngons contabilizados como triangulados)."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    count = sum(len(f.verts) - 2 for f in bm.faces)
    bm.free()
    return count


# ---------------------------------------------------------------- export ----
def export_glb(out_base: str) -> str:
    """Exporta OBJ+MTL (o writer próprio — o addon glTF do 5.3 quebra o
    PROCESSO com segfault em cenas com UV, além do AttributeError já
    conhecido; nome mantido por compatibilidade com os scripts)."""
    os.makedirs(os.path.dirname(os.path.abspath(out_base)), exist_ok=True)
    _export_obj(out_base)
    return out_base + ".obj"


def _export_obj(out_base: str) -> None:
    """Writer OBJ manual — eixos Blender (x,y,z) → Godot (x,z,-y).
    Escreve UVs (vt) por face (escala: 1 repetição de textura ≈ 1,5 m) e
    map_Kd para materiais com "_ak_texture" (texturas ao lado do OBJ).
    G47: multi-material CORRETO — um newmtl por slot (MTL) e `usemtl`
    reagrupando as faces por material no OBJ (antes: só o material[0] era
    escrito e objetos unidos colapsavam para a primeira textura)."""
    import bmesh
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    with open(out_base + ".obj", "w", encoding="utf-8") as fo, \
            open(out_base + ".mtl", "w", encoding="utf-8") as fm:
        base_name = os.path.basename(out_base)
        fo.write("# Adventure Kitty — export fallback OBJ (lib_ak)\n")
        fo.write("mtllib %s.mtl\n" % base_name)
        fm.write("# Adventure Kitty — export fallback OBJ (lib_ak)\n")
        vertex = 0
        vt = 0
        written_mats: set[str] = set()
        for obj in meshes:
            for slot_mat in obj.data.materials:
                if slot_mat is None or slot_mat.name in written_mats:
                    continue
                written_mats.add(slot_mat.name)
                fm.write("newmtl %s\n" % slot_mat.name)
                col = slot_mat.diffuse_color
                fm.write("Kd %.3f %.3f %.3f\n" % (col[0], col[1], col[2]))
                tex = slot_mat.get("_ak_texture")
                if tex:
                    fm.write("map_Kd %s\n" % tex)
        for obj in meshes:
            fo.write("o %s\n" % obj.name)
            bm = bmesh.new()
            bm.from_mesh(obj.data)
            bm.faces.ensure_lookup_table()
            uv_layer = bm.loops.layers.uv.active
            vts: list[tuple[float, float]] = []
            face_groups: list[tuple[str, list[str]]] = []
            face_uv_ids: list[list[int]] = []
            for face in bm.faces:
                loops = face.loops
                pts = [l.vert.co for l in loops]
                xs = [v.x for v in pts]
                ys = [v.y for v in pts]
                zs = [v.z for v in pts]
                dims = sorted((max(xs) - min(xs), max(ys) - min(ys),
                               max(zs) - min(zs)), reverse=True)
                scale = max(dims[0], 0.25) / 1.5
                ids = []
                for l in loops:
                    if uv_layer is not None:
                        u, v = l[uv_layer].uv
                    else:
                        u, v = 0.0, 0.0
                    pair = (round(u * scale, 4), round(v * scale, 4))
                    if pair not in vts:
                        vts.append(pair)
                    ids.append(vts.index(pair) + 1)
                face_uv_ids.append(ids)
            for u, v in vts:
                vt += 1
                fo.write("vt %.4f %.4f\n" % (u, v))
            for v in bm.verts:
                vertex += 1
                w = obj.matrix_world @ v.co
                fo.write("v %.4f %.4f %.4f\n" % (w.x, w.z, -w.y))
            # Faces reagrupadas por material (ordem de primeira aparição).
            group_order: list[str] = []
            groups: dict[str, list[str]] = {}
            for face, ui in zip(bm.faces, face_uv_ids):
                slot_mat = obj.data.materials[face.material_index] \
                        if face.material_index < len(obj.data.materials) else None
                mat_name = slot_mat.name if slot_mat else "None"
                if mat_name not in groups:
                    groups[mat_name] = []
                    group_order.append(mat_name)
                ids = "".join(" %d/%d" % (vertex - len(bm.verts) + fv.index + 1,
                                          vt - len(vts) + u_i)
                              for fv, u_i in zip(face.verts, ui))
                groups[mat_name].append("f%s\n" % ids)
            for mat_name in group_order:
                fo.write("usemtl %s\n" % mat_name)
                fo.writelines(groups[mat_name])
            bm.free()



# ------------------------------------------------------- revisão visual ----
def _aim(name: str, location: tuple[float, float, float], target: Vector) -> None:
    bpy.ops.object.camera_add(location=location)
    cam = active()
    cam.name = name
    cam.data.lens = 40
    cam.rotation_euler = (target - Vector(location)).normalized() \
            .to_track_quat("-Z", "Y").to_euler()


def render_review(out_dir: str, subject: bpy.types.Object,
                  center: tuple[float, float, float], height: float,
                  silhouette: bool = True, scale_ref: bool = True,
                  views: list | None = None,
                  scale_ref_pos: tuple[float, float, float] | None = None,
                  photos: bool = True) -> None:
    """Fotos de revisão: 4 ângulos + close + silhueta + contexto de escala.

    out_dir/build/blender_review/<asset>/; centro/altura do asset em metros.
    `views` (opcional) = [(nome, câmera, alvo)] — para objetos NÃO verticais
    (armas deitadas ao longo do +Y); o padrão serve para props verticais.
    """
    if not photos:
        print('FOTOS: puladas (photos=False)')
        return
    os.makedirs(out_dir, exist_ok=True)
    scene = bpy.context.scene
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    cx, cy, cz = center

    # Contexto de escala: manequim de 1,80 m (Neko — G14) ao lado.
    if scale_ref:
        rx, ry = (scale_ref_pos or (cx + 1.3, cy + 0.4))[:2]
        ref_mat = mat("ScaleRef", "#C8C0B4")
        add_cyl("RefBody", 0.22, 1.45, 12, (rx, ry, 0.725), ref_mat)
        add_sphere("RefHead", 0.14, 10, (rx, ry, 1.58), ref_mat)

    default_target = (cx, cy, cz + height * 0.45)
    if views is None:
        views = [
            ("01_fronto", (cx, cy - 3.1, cz + height * 0.55), default_target),
            ("02_diagonal", (cx + 2.4, cy - 2.0, cz + height * 0.6),
             default_target),
            ("03_lado", (cx + 3.0, cy, cz + height * 0.5), default_target),
            ("04_tras", (cx, cy + 2.6, cz + height * 0.55), default_target),
            ("05_close", (cx + 0.9, cy - 1.0, cz + height * 0.72),
             default_target),
        ]
    for shot, loc, tgt in views:
        _aim("Cam" + shot, loc, Vector(tgt))
        scene.camera = active()
        scene.render.filepath = os.path.join(out_dir, shot + ".png")
        bpy.ops.render.render(write_still=True)
        print("FOTO:", shot)

    if silhouette:
        # Vista de silhueta: tudo emissivo cor sólida (leitura da forma).
        ink = bpy.data.materials.new("Silhouette")
        ink.use_nodes = True
        nt = ink.node_tree
        for n in list(nt.nodes):
            nt.nodes.remove(n)
        outn = nt.nodes.new("ShaderNodeOutputMaterial")
        em = nt.nodes.new("ShaderNodeEmission")
        em.inputs["Color"].default_value = (0.92, 0.92, 0.90, 1.0)
        em.inputs["Strength"].default_value = 1.0
        nt.links.new(em.outputs[0], outn.inputs[0])
        saved = []
        for o in bpy.context.scene.objects:
            if o.type == "MESH":
                saved.append((o, o.material_slots[0].material
                              if o.material_slots else None))
                for slot in o.material_slots:
                    slot.material = ink
        _aim("CamSil", views[0][1], Vector(views[0][2]))
        scene.camera = active()
        scene.render.filepath = os.path.join(out_dir, "06_silhueta.png")
        bpy.ops.render.render(write_still=True)
        print("FOTO: 06_silhueta")
        for o, m in saved:  # restaura materiais
            for slot in o.material_slots:
                slot.material = m
