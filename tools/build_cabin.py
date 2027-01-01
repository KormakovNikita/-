#!/usr/bin/env python3
"""Build the open-door airframe and a finished walk-in cabin in aircraft-local metres."""

import math
from pathlib import Path

import bpy
import bmesh
from mathutils import Matrix, Vector

ROOT = Path("/workspace")
GAUGES = ROOT / "assets/textures/gauges"
OUT_PLANE = ROOT / "assets/models/light_aircraft_open.glb"
OUT_CABIN = ROOT / "assets/models/cabin_interior.glb"
PREVIEW = Path("/tmp/cabin_preview")


def godot_from_imported(v: Vector) -> Vector:
    return Vector((-5.6 * v.x, 5.6 * v.z + 2.05, 5.6 * v.y + 0.2))


def blender_from_godot(g) -> Vector:
    return Vector((g[0], -g[2], g[1]))


def clear() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def material(name, color, metallic=0.0, roughness=0.55, emission=None, alpha=1.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission is not None:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 1.2
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
        mat.blend_method = "BLEND"
    return mat


def link(obj) -> None:
    bpy.context.scene.collection.objects.link(obj)


def apply_mat(obj, mat) -> None:
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def select_only(obj) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def apply_scale(obj) -> None:
    select_only(obj)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)


def bevel(obj, width=0.01, segments=2) -> None:
    select_only(obj)
    mod = obj.modifiers.new("Bevel", "BEVEL")
    mod.width = width
    mod.segments = segments
    mod.limit_method = "ANGLE"
    bpy.ops.object.modifier_apply(modifier="Bevel")


def soft_box(name, center, size, mat, parent=None, round_edge=0.02):
    obj = box(name, center, size, mat, parent, 0.0)
    select_only(obj)
    mod = obj.modifiers.new("Soft", "BEVEL")
    mod.width = min(round_edge, min(size) * 0.42)
    mod.segments = 4
    mod.limit_method = "ANGLE"
    bpy.ops.object.modifier_apply(modifier="Soft")
    return obj


def box(name, center, size, mat, parent=None, round_edge=0.0):
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj.location = blender_from_godot(center)
    obj.scale = (size[0], size[2], size[1])
    apply_scale(obj)
    if round_edge > 0.0:
        bevel(obj, min(round_edge, min(size) * 0.35), 2)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def cylinder(name, center, radius, depth, mat, axis="y", parent=None, verts=28):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=verts, radius=radius, depth=depth, location=blender_from_godot(center)
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.data.name = name
    if axis == "z":
        obj.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    elif axis == "x":
        obj.rotation_euler = (0.0, math.radians(90.0), 0.0)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def torus(name, center, major, minor, mat, parent=None, axis="z"):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=40,
        minor_segments=12,
        location=blender_from_godot(center),
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.data.name = name
    if axis == "z":
        obj.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    elif axis == "x":
        obj.rotation_euler = (0.0, math.radians(90.0), 0.0)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def sphere(name, center, radius, mat, parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=20, ring_count=12, radius=radius, location=blender_from_godot(center)
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.data.name = name
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def empty(name, center, parent=None):
    obj = bpy.data.objects.new(name, None)
    link(obj)
    obj.location = blender_from_godot(center)
    obj.empty_display_size = 0.05
    parent_keep(obj, parent)
    return obj


def parent_keep(obj, parent) -> None:
    if parent is None:
        return
    obj.parent = parent
    obj.matrix_parent_inverse = parent.matrix_world.inverted()


def textured_disc(name, center, radius, image_path, parent):
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, radius=radius, segments=48)
    uv_layer = bm.loops.layers.uv.new("UVMap")
    for face in bm.faces:
        for loop in face.loops:
            co = loop.vert.co
            loop[uv_layer].uv = (0.5 + co.x / (radius * 2.0), 0.5 + co.y / (radius * 2.0))
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    obj.location = blender_from_godot(center)
    obj.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    mat = bpy.data.materials.new(name + "Mat")
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes["Principled BSDF"]
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(str(image_path))
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.35
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def textured_quad(name, center, size, image_path, parent, face="+z"):
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=0.5)
    uv_layer = bm.loops.layers.uv.new("UVMap")
    for face_bm in bm.faces:
        for loop in face_bm.loops:
            co = loop.vert.co
            loop[uv_layer].uv = (0.5 + co.x, co.y + 0.5)
    bm.to_mesh(mesh)
    bm.free()
    obj.location = blender_from_godot(center)
    obj.scale = (size[0], size[1], 1.0)
    if face == "+z":
        obj.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    elif face == "+y":
        obj.rotation_euler = (0.0, 0.0, 0.0)
    apply_scale(obj)
    mat = bpy.data.materials.new(name + "Mat")
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes["Principled BSDF"]
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(str(image_path))
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.4
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def rod(name, start, end, radius, mat, parent=None):
    start_b = blender_from_godot(start)
    end_b = blender_from_godot(end)
    direction = end_b - start_b
    length = max(direction.length, 0.001)
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=12, radius=radius, depth=length, location=(start_b + end_b) * 0.5
    )
    obj = bpy.context.active_object
    obj.name = name
    obj.data.name = name
    obj.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def plate(name, start, end, width, thick, mat, parent=None):
    start_b = blender_from_godot(start)
    end_b = blender_from_godot(end)
    direction = end_b - start_b
    length = max(direction.length, 0.001)
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj.location = (start_b + end_b) * 0.5
    obj.scale = (width, thick, length)
    obj.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
    apply_scale(obj)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def extruded_cheek(name, profile, z0, z1, mat, parent=None):
    """Closed stair cheek from a side profile of (x, y) points, extruded across z."""
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    ring_a = []
    ring_b = []
    for x, y in profile:
        ring_a.append(bm.verts.new(blender_from_godot((x, y, z0))))
        ring_b.append(bm.verts.new(blender_from_godot((x, y, z1))))
    bm.verts.ensure_lookup_table()
    count = len(profile)
    bm.faces.new(ring_a)
    bm.faces.new(list(reversed(ring_b)))
    for i in range(count):
        j = (i + 1) % count
        bm.faces.new((ring_a[i], ring_a[j], ring_b[j], ring_b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def cheek(name, start, end, thickness, height, mat, parent=None):
    """Solid stair cheek: length along the flight, height kept upright."""
    start_b = blender_from_godot(start)
    end_b = blender_from_godot(end)
    direction = end_b - start_b
    length = max(direction.length, 0.001)
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj.location = (start_b + end_b) * 0.5
    yaw = math.atan2(direction.y, direction.x)
    pitch = math.atan2(direction.z, math.hypot(direction.x, direction.y))
    obj.rotation_euler = (0.0, -pitch, yaw)
    obj.scale = (length, thickness, height)
    apply_scale(obj)
    bevel(obj, min(0.008, thickness * 0.3), 2)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def beam(name, start, end, thickness, mat, parent=None):
    start_b = blender_from_godot(start)
    end_b = blender_from_godot(end)
    direction = end_b - start_b
    length = direction.length
    mesh = bpy.data.meshes.new(name)
    obj = bpy.data.objects.new(name, mesh)
    link(obj)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj.location = (start_b + end_b) * 0.5
    obj.scale = (thickness, thickness, length)
    obj.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
    apply_scale(obj)
    apply_mat(obj, mat)
    parent_keep(obj, parent)
    return obj


def prepare_airframe():
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "assets/models/light_aircraft.glb"))
    mesh = [o for o in bpy.context.scene.objects if o.type == "MESH"][0]
    mesh.name = "Airframe"
    mesh.data.transform(mesh.matrix_world)
    mesh.matrix_world = Matrix.Identity(4)
    for vert in mesh.data.vertices:
        vert.co = blender_from_godot(godot_from_imported(vert.co))
    mesh.data.update()

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=blender_from_godot((0.86, 1.94, 0.42)))
    cutter = bpy.context.active_object
    cutter.name = "DoorCut"
    cutter.scale = (0.78, 0.9, 1.4)
    bpy.ops.object.transform_apply(scale=True)

    mod = mesh.modifiers.new("Door", "BOOLEAN")
    mod.operation = "DIFFERENCE"
    mod.solver = "EXACT"
    mod.object = cutter
    bpy.context.view_layer.objects.active = mesh
    bpy.ops.object.modifier_apply(modifier="Door")
    bpy.data.objects.remove(cutter, do_unlink=True)

    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    doomed = []
    for face in bm.faces:
        c = face.calc_center_median()
        gx, gy, gz = c.x, c.z, -c.y
        if 0.42 < gx < 1.15 and 1.22 < gy < 2.62 and 0.02 < gz < 0.84:
            doomed.append(face)
    bmesh.ops.delete(bm, geom=doomed, context="FACES")
    bm.to_mesh(mesh.data)
    bm.free()
    mesh.data.update()

    interior = material("FuselageInterior", (0.16, 0.17, 0.15), roughness=0.82)
    mesh.data.materials.append(interior)
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    bm.faces.ensure_lookup_table()
    bm.normal_update()
    for face in bm.faces:
        c = face.calc_center_median()
        gx, gy, gz = c.x, c.z, -c.y
        normal = face.normal
        ngx, ngy, ngz = normal.x, normal.z, -normal.y
        in_cabin = -0.72 < gx < 0.92 and 1.05 < gy < 2.85 and -0.85 < gz < 1.35
        inward = (gx > 0.05 and ngx < -0.15) or (gx < -0.05 and ngx > 0.15) or (gy > 2.2 and ngy < -0.2) or (gz > 0.7 and ngz < -0.15)
        if in_cabin and inward:
            face.material_index = 1
    bm.to_mesh(mesh.data)
    bm.free()
    mesh.data.update()
    return mesh


def build_cabin():
    root = empty("CabinInterior", (0.0, 0.0, 0.0))
    cloth = material("SeatCloth", (0.42, 0.28, 0.18), roughness=0.74)
    cloth_dark = material("SeatDark", (0.2, 0.12, 0.08), roughness=0.68)
    leather = material("SeatWelt", (0.12, 0.08, 0.05), roughness=0.42)
    liner = material("Liner", (0.2, 0.21, 0.19), roughness=0.8)
    liner_dark = material("LinerDark", (0.11, 0.115, 0.105), roughness=0.74)
    paint = material("DoorPaint", (0.28, 0.29, 0.27), roughness=0.52)
    headliner = material("Headliner", (0.52, 0.5, 0.44), roughness=0.86)
    floor_mat = material("FloorMat", (0.07, 0.065, 0.055), roughness=0.9)
    carpet = material("Carpet", (0.18, 0.12, 0.08), roughness=0.94)
    metal = material("CabinMetal", (0.55, 0.53, 0.46), metallic=0.72, roughness=0.3)
    metal_dark = material("CabinMetalDark", (0.16, 0.16, 0.15), metallic=0.55, roughness=0.38)
    yoke_metal = material("YokeMetal", (0.28, 0.28, 0.26), metallic=0.7, roughness=0.32)
    panel = material("Panel", (0.045, 0.048, 0.046), metallic=0.18, roughness=0.5)
    panel_edge = material("PanelEdge", (0.1, 0.09, 0.075), metallic=0.42, roughness=0.34)
    glare = material("Glareshield", (0.03, 0.03, 0.028), roughness=0.78)
    rubber = material("Rubber", (0.035, 0.034, 0.032), roughness=0.88)
    brass = material("Brass", (0.7, 0.52, 0.24), metallic=0.84, roughness=0.24)
    cream = material("Needle", (0.92, 0.84, 0.58), metallic=0.1, roughness=0.36)
    needle_red = material("NeedleTip", (0.74, 0.12, 0.08), roughness=0.38)
    visor = material("Visor", (0.1, 0.11, 0.1), roughness=0.5, alpha=0.62)
    red = material("LampRed", (0.46, 0.07, 0.05), roughness=0.3, emission=(0.6, 0.06, 0.03))
    green = material("LampGreen", (0.07, 0.3, 0.1), roughness=0.3, emission=(0.08, 0.42, 0.12))
    amber = material("LampAmber", (0.46, 0.28, 0.05), roughness=0.3, emission=(0.58, 0.34, 0.06))
    glass = material("CabinGlass", (0.55, 0.68, 0.7), roughness=0.04, alpha=0.16)
    step_mat = material("Step", (0.045, 0.048, 0.046), metallic=0.18, roughness=0.7)
    tread = material("Tread", (0.09, 0.086, 0.074), roughness=0.82)
    rib = material("TreadRib", (0.16, 0.15, 0.12), roughness=0.62)
    belt = material("Belt", (0.07, 0.07, 0.065), roughness=0.6)
    white = material("Mark", (0.82, 0.78, 0.66), roughness=0.48)
    stringer = material("StairStringer", (0.2, 0.205, 0.19), metallic=0.42, roughness=0.4)
    rail_mat = material("StairRail", (0.46, 0.44, 0.38), metallic=0.72, roughness=0.28)

    # Cabin shell, kept inside the measured fuselage.
    box("Floor", (0.0, 1.175, 0.3), (1.18, 0.035, 1.58), floor_mat, root)
    box("Carpet", (0.0, 1.198, 0.34), (0.86, 0.012, 1.16), carpet, root)
    box("CarpetEdgeL", (-0.46, 1.2, 0.34), (0.03, 0.01, 1.16), leather, root)
    box("CarpetEdgeR", (0.46, 1.2, 0.34), (0.03, 0.01, 1.16), leather, root)
    box("SillTrim", (0.0, 1.21, 1.05), (1.12, 0.03, 0.05), metal_dark, root)
    box("LeftLower", (-0.6, 1.42, 0.28), (0.035, 0.42, 1.42), liner_dark, root, 0.006)
    box("LeftMapPocket", (-0.572, 1.5, 0.18), (0.02, 0.2, 0.28), liner, root, 0.004)
    box("LeftPocketLip", (-0.558, 1.58, 0.18), (0.012, 0.03, 0.26), leather, root, 0.002)
    cylinder("LeftGrab", (-0.55, 1.78, 0.42), 0.012, 0.22, metal, axis="z", parent=root, verts=14)
    box("LeftSill", (-0.575, 1.74, 0.22), (0.028, 0.045, 1.28), liner, root, 0.003)
    box("LeftHeader", (-0.575, 2.42, 0.22), (0.028, 0.1, 1.28), liner, root, 0.003)
    box("LeftPostA", (-0.575, 2.08, -0.38), (0.028, 0.62, 0.04), liner, root, 0.003)
    box("LeftPostB", (-0.575, 2.08, 0.82), (0.028, 0.62, 0.04), liner, root, 0.003)
    box("LeftKick", (-0.575, 1.28, 0.28), (0.02, 0.12, 1.36), leather, root)
    box("LeftPocket", (-0.56, 1.5, 0.55), (0.025, 0.18, 0.3), liner_dark, root, 0.004)
    box("RightLowerFront", (0.56, 1.42, -0.24), (0.045, 0.42, 0.4), liner, root, 0.006)
    box("RightLowerRear", (0.56, 1.42, 1.0), (0.045, 0.42, 0.24), liner, root, 0.006)
    box("RightSillFront", (0.545, 1.74, -0.3), (0.028, 0.045, 0.46), liner, root, 0.003)
    box("RightHeaderFront", (0.545, 2.42, -0.3), (0.028, 0.1, 0.46), liner, root, 0.003)
    box("RightUpperRear", (0.54, 2.1, 1.04), (0.035, 0.7, 0.26), liner, root, 0.004)
    box("RightDoorHeader", (0.52, 2.56, 0.42), (0.04, 0.14, 0.92), liner, root, 0.004)
    box("RearBulkhead", (0.0, 1.86, 1.08), (1.16, 1.28, 0.035), liner_dark, root)
    box("RearShelf", (0.0, 1.42, 1.02), (0.9, 0.03, 0.12), liner, root, 0.004)
    box("RearPocket", (0.0, 1.72, 1.05), (0.42, 0.22, 0.02), liner, root, 0.004)
    soft_box("Headliner", (0.0, 2.48, 0.22), (1.02, 0.028, 1.22), headliner, root, 0.008)
    box("HeadlinerRail", (0.0, 2.45, 0.22), (0.04, 0.02, 1.1), metal_dark, root)
    soft_box("VisorL", (-0.28, 2.42, -0.34), (0.28, 0.01, 0.1), visor, root, 0.004)
    soft_box("VisorR", (0.28, 2.42, -0.34), (0.28, 0.01, 0.1), visor, root, 0.004)
    box("VisorPivotL", (-0.28, 2.42, -0.4), (0.04, 0.02, 0.02), metal, root)
    box("VisorPivotR", (0.28, 2.42, -0.4), (0.04, 0.02, 0.02), metal, root)
    box("LeftPillar", (-0.58, 2.14, -0.42), (0.022, 0.72, 0.022), metal_dark, root, 0.002)
    box("RightPillar", (0.58, 2.14, -0.42), (0.022, 0.72, 0.022), metal_dark, root, 0.002)
    box("WindshieldHeader", (0.0, 2.50, -0.44), (1.12, 0.028, 0.03), metal_dark, root)
    box("GlareshieldL", (-0.02, 1.792, -0.268), (1.12, 0.018, 0.09), glare, root, 0.004)
    box("GlareshieldLip", (0.0, 1.778, -0.214), (1.1, 0.012, 0.018), panel_edge, root, 0.003)
    box("GlareshieldPad", (0.0, 1.768, -0.228), (1.02, 0.01, 0.04), rubber, root, 0.003)
    box("DashCompassWell", (-0.24, 1.792, -0.236), (0.14, 0.028, 0.04), panel, root, 0.003)
    for sx in (-0.52, -0.18, 0.18, 0.52):
        cylinder("DashScrew%d" % int((sx + 0.6) * 100), (sx, 1.748, -0.228), 0.0055, 0.008, brass, axis="z", parent=root, verts=10)
    soft_box("DashBody", (0.0, 1.505, -0.305), (1.16, 0.5, 0.11), panel, root, 0.01)
    box("DashBrow", (-0.18, 1.786, -0.232), (0.78, 0.024, 0.04), panel_edge, root, 0.004)
    box("DashCheekL", (-0.575, 1.52, -0.24), (0.028, 0.46, 0.05), panel_edge, root, 0.003)
    box("DashCheekR", (0.175, 1.52, -0.24), (0.022, 0.46, 0.05), panel_edge, root, 0.003)
    box("DashLower", (0.0, 1.245, -0.255), (1.16, 0.07, 0.07), panel_edge, root, 0.006)
    box("KneePadL", (-0.24, 1.268, -0.2), (0.22, 0.012, 0.016), rubber, root, 0.002)
    box("KneePadR", (0.26, 1.268, -0.2), (0.22, 0.012, 0.016), rubber, root, 0.002)
    box("PanelPlacard", (-0.28, 1.268, -0.228), (0.2, 0.024, 0.006), brass, root)

    box("LeftGlassFront", (-0.62, 2.08, -0.48), (0.012, 0.58, 0.4), glass, root)
    box("LeftGlassRear", (-0.61, 2.08, 0.28), (0.012, 0.58, 0.5), glass, root)
    box("RightGlassFront", (0.62, 2.08, -0.48), (0.012, 0.58, 0.4), glass, root)
    box("LeftWindowPost", (-0.6, 2.08, -0.1), (0.018, 0.6, 0.02), metal_dark, root)
    box("DoorSurroundL", (0.55, 1.92, -0.02), (0.05, 1.32, 0.06), liner_dark, root)
    box("DoorSurroundR", (0.55, 1.92, 0.86), (0.05, 1.32, 0.06), liner_dark, root)
    box("DoorSurroundTop", (0.55, 2.54, 0.42), (0.05, 0.06, 0.94), liner_dark, root)
    box("DoorSealL", (0.68, 1.92, -0.02), (0.028, 1.34, 0.035), rubber, root)
    box("DoorSealR", (0.68, 1.92, 0.86), (0.028, 1.34, 0.035), rubber, root)
    box("DoorSealTop", (0.68, 2.56, 0.42), (0.028, 0.035, 0.92), rubber, root)
    box("LeftWindowRail", (-0.6, 1.74, 0.08), (0.022, 0.022, 1.15), metal_dark, root)
    box("RightWindowRail", (0.6, 1.74, -0.28), (0.022, 0.022, 0.5), metal_dark, root)

    # Door frame and a leaf swung aft, clear of the step-in.
    box("DoorJambFront", (0.70, 1.92, 0.0), (0.05, 1.32, 0.05), metal_dark, root, 0.004)
    box("DoorJambRear", (0.70, 1.92, 0.84), (0.05, 1.32, 0.05), metal_dark, root, 0.004)
    box("DoorHeader", (0.70, 2.56, 0.42), (0.05, 0.05, 0.9), metal_dark, root, 0.004)
    box("DoorSill", (0.68, 1.22, 0.42), (0.16, 0.045, 0.88), metal_dark, root, 0.004)
    soft_box("DoorLeaf", (1.08, 1.92, 1.22), (0.055, 1.24, 0.72), paint, root, 0.01)
    box("DoorOuter", (1.112, 1.92, 1.22), (0.01, 1.18, 0.66), liner_dark, root, 0.004)
    box("DoorInner", (1.048, 1.78, 1.22), (0.012, 0.86, 0.6), liner_dark, root, 0.004)
    box("DoorSkin", (1.048, 1.52, 1.22), (0.012, 0.42, 0.54), liner, root, 0.003)
    box("DoorMap", (1.04, 1.62, 1.22), (0.008, 0.16, 0.22), leather, root, 0.003)
    box("DoorWindow", (1.112, 2.18, 1.22), (0.01, 0.38, 0.44), glass, root)
    box("DoorWindowFrame", (1.1, 2.18, 1.22), (0.02, 0.46, 0.52), metal_dark, root, 0.003)
    box("DoorEdge", (1.08, 1.92, 1.57), (0.058, 1.24, 0.03), metal_dark, root)
    box("DoorStripe", (1.114, 1.92, 1.22), (0.006, 0.028, 0.6), material("DoorStripe", (0.55, 0.14, 0.1), roughness=0.45), root)
    box("DoorHandle", (1.12, 1.76, 0.96), (0.024, 0.03, 0.12), brass, root, 0.004)
    box("DoorPocket", (1.05, 1.48, 1.22), (0.016, 0.16, 0.28), liner, root, 0.004)
    cylinder("DoorHingeA", (0.74, 2.28, 0.86), 0.016, 0.06, metal, axis="y", parent=root)
    cylinder("DoorHingeB", (0.74, 1.52, 0.86), 0.016, 0.06, metal, axis="y", parent=root)

    def seat(prefix, x):
        soft_box(prefix + "Pan", (x, 1.348, 0.54), (0.36, 0.064, 0.3), cloth, root, 0.022)
        soft_box(prefix + "BolsterL", (x - 0.168, 1.386, 0.54), (0.046, 0.07, 0.28), cloth_dark, root, 0.012)
        soft_box(prefix + "BolsterR", (x + 0.168, 1.386, 0.54), (0.046, 0.07, 0.28), cloth_dark, root, 0.012)
        soft_box(prefix + "Back", (x, 1.73, 0.655), (0.35, 0.48, 0.07), cloth, root, 0.022)
        soft_box(prefix + "Lumbar", (x, 1.57, 0.618), (0.26, 0.11, 0.036), cloth_dark, root, 0.012)
        soft_box(prefix + "BackWingL", (x - 0.168, 1.75, 0.628), (0.044, 0.38, 0.078), cloth_dark, root, 0.012)
        soft_box(prefix + "BackWingR", (x + 0.168, 1.75, 0.628), (0.044, 0.38, 0.078), cloth_dark, root, 0.012)
        cylinder(prefix + "HeadPostL", (x - 0.065, 1.995, 0.67), 0.009, 0.07, metal, axis="y", parent=root, verts=12)
        cylinder(prefix + "HeadPostR", (x + 0.065, 1.995, 0.67), 0.009, 0.07, metal, axis="y", parent=root, verts=12)
        soft_box(prefix + "Head", (x, 2.065, 0.672), (0.24, 0.12, 0.08), cloth_dark, root, 0.028)
        box(prefix + "Welt", (x, 1.382, 0.54), (0.28, 0.008, 0.22), leather, root)
        box(prefix + "Stitch", (x, 1.735, 0.616), (0.22, 0.34, 0.006), leather, root)
        for qi, qy in enumerate((1.62, 1.70, 1.78, 1.86)):
            box(prefix + "Quilt%d" % qi, (x, qy, 0.616), (0.24, 0.008, 0.008), leather, root)
        soft_box(prefix + "Shoulder", (x, 1.93, 0.64), (0.3, 0.06, 0.07), cloth_dark, root, 0.016)
        cylinder(prefix + "RailL", (x - 0.11, 1.275, 0.46), 0.011, 0.32, metal, axis="z", parent=root)
        cylinder(prefix + "RailR", (x + 0.11, 1.275, 0.46), 0.011, 0.32, metal, axis="z", parent=root)
        box(prefix + "Base", (x, 1.312, 0.47), (0.28, 0.06, 0.28), metal_dark, root, 0.006)
        box(prefix + "SkirtL", (x - 0.15, 1.28, 0.52), (0.03, 0.1, 0.26), cloth_dark, root, 0.004)
        box(prefix + "SkirtR", (x + 0.15, 1.28, 0.52), (0.03, 0.1, 0.26), cloth_dark, root, 0.004)
        box(prefix + "SkirtBack", (x, 1.3, 0.66), (0.28, 0.12, 0.03), cloth_dark, root, 0.004)
        box(prefix + "BeltL", (x - 0.1, 1.55, 0.5), (0.028, 0.26, 0.012), belt, root)
        box(prefix + "BeltR", (x + 0.1, 1.55, 0.5), (0.028, 0.26, 0.012), belt, root)
        box(prefix + "ShoulderL", (x - 0.075, 1.85, 0.6), (0.024, 0.2, 0.01), belt, root)
        box(prefix + "ShoulderR", (x + 0.075, 1.85, 0.6), (0.024, 0.2, 0.01), belt, root)
        box(prefix + "Buckle", (x, 1.455, 0.545), (0.046, 0.026, 0.018), brass, root, 0.003)

    seat("Pilot", -0.24)
    seat("Copilot", 0.26)
    soft_box("Armrest", (0.01, 1.46, 0.68), (0.09, 0.05, 0.22), cloth_dark, root, 0.014)

    # Airstair: one dark flight, closed risers, rails seated on the stringers.
    steps = [
        (1.96, -0.26),
        (1.62, 0.16),
        (1.30, 0.52),
        (1.02, 0.88),
        (0.80, 1.18),
    ]
    prev_back = 2.20
    prev_top = -0.64
    cheek_profile = [(2.22, -0.70), (2.22, -0.34)]
    for i, (x, y) in enumerate(steps):
        nose = x - 0.16
        rise = max(y - prev_top, 0.08)
        if i == 0:
            box("StepRiser%d" % i, (prev_back - 0.012, y - 0.028, 0.5), (0.02, 0.05, 0.42), stringer, root, 0.003)
        else:
            box("StepRiser%d" % i, (prev_back - 0.012, prev_top + rise * 0.5, 0.5), (0.018, rise - 0.02, 0.4), stringer, root, 0.003)
        box("StepTread%d" % i, ((nose + prev_back) * 0.5, y, 0.5), (prev_back - nose, 0.036, 0.42), tread, root, 0.004)
        box("StepNose%d" % i, (nose + 0.01, y + 0.016, 0.5), (0.018, 0.014, 0.44), brass, root)
        for rib_i, dz in enumerate((-0.14, -0.07, 0.0, 0.07, 0.14)):
            box("StepRib%d_%d" % (i, rib_i), ((nose + prev_back) * 0.5, y + 0.018, 0.5 + dz), (max(prev_back - nose - 0.06, 0.08), 0.005, 0.01), rib, root)
        cheek_profile.append((prev_back, y + 0.012))
        cheek_profile.append((nose, y + 0.012))
        prev_back = nose
        prev_top = y
    # Open sides: the flight reads as steps, with a stringer under the noses.
    for side, z in (("L", 0.252), ("R", 0.748)):
        rod("StairStringer" + side, (2.18, -0.56, z), (0.70, 1.16, z), 0.028, rail_mat, root)
        rod("StairStringerLow" + side, (2.16, -0.68, z), (0.74, 1.02, z), 0.018, stringer, root)
        for i, (x, y) in enumerate(steps):
            rod("StairDrop%s%d" % (side, i), (x - 0.08, y - 0.01, z), (x - 0.08, y - 0.12, z), 0.01, metal_dark, root)
    box("StairLanding", (0.68, 1.195, 0.5), (0.26, 0.03, 0.46), tread, root, 0.003)
    box("StairLandingNose", (0.56, 1.208, 0.5), (0.016, 0.014, 0.46), brass, root)
    rail_z = (0.248, 0.752)
    for side, z in enumerate(rail_z):
        tops = []
        mids = []
        for i, (x, y) in enumerate(steps):
            post_x = x - 0.04
            top = y + 0.74
            mid = y + 0.38
            tops.append((post_x, top, z))
            mids.append((post_x, mid, z))
            rod("RailPost%d_%d" % (side, i), (post_x, y + 0.01, z), (post_x, top, z), 0.018, rail_mat, root)
            sphere("RailJoint%d_%d" % (side, i), (post_x, top, z), 0.018, brass, root)
        for i in range(len(tops) - 1):
            rod("Handrail%d_%d" % (side, i), tops[i], tops[i + 1], 0.022, rail_mat, root)
            rod("Midrail%d_%d" % (side, i), mids[i], mids[i + 1], 0.012, rail_mat, root)
        rod("HandrailEnd%d" % side, tops[-1], (0.64, 1.96, z), 0.02, rail_mat, root)
        rod("MidrailEnd%d" % side, mids[-1], (0.64, 1.58, z), 0.012, rail_mat, root)
        rod("RailDoor%d" % side, (0.64, 1.22, z), (0.64, 1.96, z), 0.014, rail_mat, root)
        sphere("RailCap%d" % side, (0.64, 1.96, z), 0.016, brass, root)
        rod("RailFoot%d" % side, (2.14, -0.64, z), (2.14, 0.48, z), 0.014, rail_mat, root)
        sphere("RailFootCap%d" % side, (2.14, 0.48, z), 0.016, brass, root)
        rod("HandrailFoot%d" % side, (2.14, 0.48, z), tops[0], 0.017, rail_mat, root)
    rod("StairLegL", (2.04, -0.64, 0.30), (2.04, -0.28, 0.30), 0.016, rail_mat, root)
    rod("StairLegR", (2.04, -0.64, 0.70), (2.04, -0.28, 0.70), 0.016, rail_mat, root)
    box("StairFootL", (2.16, -0.66, 0.224), (0.16, 0.045, 0.08), metal_dark, root, 0.004)
    box("StairFootR", (2.16, -0.66, 0.776), (0.16, 0.045, 0.08), metal_dark, root, 0.004)
    box("StairPad", (2.12, -0.655, 0.5), (0.28, 0.028, 0.48), tread, root, 0.003)
    box("StairPadNose", (1.99, -0.644, 0.5), (0.014, 0.012, 0.48), brass, root)

    # Six-pack in front of the left seat, large enough to read from the eye point.
    gauges = [
        ("Airspeed", -0.46, 1.62),
        ("Attitude", -0.24, 1.62),
        ("Altitude", -0.02, 1.62),
        ("VSI", -0.46, 1.43),
        ("Fuel", -0.24, 1.43),
        ("RPM", -0.02, 1.43),
    ]
    for name, x, y in gauges:
        hub = empty("Gauge" + name, (x, y, -0.22), root)
        cylinder("Well" + name, (x, y, -0.238), 0.104, 0.028, metal_dark, axis="z", parent=root, verts=36)
        cylinder("Bezel" + name, (x, y, -0.214), 0.1, 0.014, metal, axis="z", parent=root, verts=40)
        cylinder("BezelLip" + name, (x, y, -0.204), 0.09, 0.005, brass, axis="z", parent=root, verts=40)
        textured_disc("Face" + name, (x, y, -0.198), 0.086, GAUGES / ("attitude.png" if name == "Attitude" else name.lower() + ".png"), hub)
        if name != "Attitude":
            needle = empty("Needle" + name, (x, y, -0.188), hub)
            box("NeedleShaft" + name, (x, y + 0.028, -0.188), (0.007, 0.05, 0.0035), cream, needle)
            box("NeedleTip" + name, (x, y + 0.052, -0.186), (0.009, 0.014, 0.0035), needle_red, needle)
            cylinder("NeedleCap" + name, (x, y, -0.184), 0.008, 0.006, brass, axis="z", parent=hub, verts=16)
        cylinder("GaugeGlass" + name, (x, y, -0.176), 0.084, 0.003, glass, axis="z", parent=hub, verts=36)

    # Switch plate. Master and starter stay on the coordinates the panel check looks at.
    box("SwitchPlate", (0.34, 1.5, -0.22), (0.3, 0.34, 0.016), metal_dark, root, 0.004)
    textured_quad("SwitchFace", (0.34, 1.5, -0.208), (0.28, 0.32), GAUGES / "switch_plate.png", root)
    master = empty("SwitchMaster", (0.265, 1.52, -0.186), root)
    cylinder("SwitchMasterBase", (0.265, 1.52, -0.202), 0.018, 0.01, metal_dark, axis="z", parent=master, verts=22)
    cylinder("SwitchMasterRing", (0.265, 1.52, -0.194), 0.012, 0.006, brass, axis="z", parent=master, verts=18)
    cylinder("SwitchMasterStem", (0.265, 1.538, -0.176), 0.0045, 0.028, metal, axis="y", parent=master, verts=12)
    cylinder("SwitchMasterLever", (0.265, 1.556, -0.17), 0.009, 0.022, rubber, axis="y", parent=master, verts=14)
    sphere("SwitchMasterTip", (0.265, 1.57, -0.168), 0.01, rubber, master)
    starter = empty("ButtonStarter", (0.415, 1.52, -0.186), root)
    cylinder("ButtonStarterGuard", (0.415, 1.52, -0.2), 0.024, 0.01, metal, axis="z", parent=starter, verts=28)
    cylinder("ButtonStarterWell", (0.415, 1.52, -0.192), 0.016, 0.008, metal_dark, axis="z", parent=starter, verts=22)
    cylinder("ButtonStarterCap", (0.415, 1.52, -0.18), 0.013, 0.014, red, axis="z", parent=starter, verts=24)
    cylinder("ButtonStarterDot", (0.415, 1.52, -0.172), 0.004, 0.003, white, axis="z", parent=starter, verts=12)
    for lamp_name, lamp_x, lamp_mat in (
        ("LampBus", 0.255, green),
        ("LampEngine", 0.34, amber),
        ("LampFuel", 0.425, red),
    ):
        cylinder(lamp_name + "Bezel", (lamp_x, 1.448, -0.2), 0.012, 0.006, brass, axis="z", parent=root, verts=16)
        cylinder(lamp_name + "Cap", (lamp_x, 1.448, -0.194), 0.007, 0.008, lamp_mat, axis="z", parent=root, verts=16)

    # Center pedestal, throttle quadrant and parking brake. Aft of the panel so the levers stay in the lower view.
    soft_box("Pedestal", (0.03, 1.318, 0.37), (0.28, 0.12, 0.40), panel, root, 0.012)
    box("PedestalSideL", (-0.12, 1.318, 0.37), (0.012, 0.1, 0.38), panel_edge, root)
    box("PedestalSideR", (0.18, 1.318, 0.37), (0.012, 0.1, 0.38), panel_edge, root)
    box("PedestalLip", (0.03, 1.378, 0.37), (0.26, 0.01, 0.38), brass, root, 0.002)
    box("QuadrantPlate", (0.03, 1.386, 0.372), (0.24, 0.012, 0.34), metal_dark, root, 0.003)
    textured_quad("QuadrantFace", (0.03, 1.394, 0.378), (0.16, 0.225), GAUGES / "quadrant.png", root, face="+y")
    box("ThrottleSlot", (-0.03, 1.394, 0.34), (0.016, 0.008, 0.13), rubber, root)
    throttle = empty("LeverThrottle", (-0.03, 1.394, 0.34), root)
    cylinder("LeverThrottleShaft", (-0.03, 1.442, 0.34), 0.006, 0.086, metal, axis="y", parent=throttle, verts=12)
    cylinder("LeverThrottleKnob", (-0.03, 1.498, 0.34), 0.02, 0.05, rubber, axis="y", parent=throttle, verts=20)
    cylinder("LeverThrottleCap", (-0.03, 1.524, 0.34), 0.012, 0.008, brass, axis="y", parent=throttle, verts=14)
    box("LeverThrottleMark", (-0.03, 1.524, 0.34), (0.006, 0.004, 0.016), white, throttle)
    box("LeverThrottleGate", (-0.03, 1.402, 0.34), (0.03, 0.01, 0.022), metal_dark, throttle, 0.002)
    brake = empty("LeverBrake", (0.09, 1.378, 0.43), root)
    box("LeverBrakeBase", (0.09, 1.372, 0.43), (0.028, 0.012, 0.03), metal_dark, brake)
    cylinder("LeverBrakeShaft", (0.09, 1.412, 0.43), 0.0045, 0.058, metal, axis="y", parent=brake, verts=12)
    cylinder("LeverBrakeKnob", (0.09, 1.446, 0.43), 0.012, 0.046, red, axis="x", parent=brake, verts=16)
    sphere("LeverBrakeEndL", (0.064, 1.446, 0.43), 0.012, red, brake)
    sphere("LeverBrakeEndR", (0.116, 1.446, 0.43), 0.012, red, brake)

    # Ram-horn yoke. The grips stay below the six-pack and read from the seat.
    def control_wheel(prefix, x, y, reach):
        hub = empty(prefix, (x, y, reach), root)
        face = reach + 0.02
        cylinder(prefix + "Column", (x, y - 0.02, reach - 0.17), 0.02, 0.26, metal_dark, axis="z", parent=hub, verts=22)
        cylinder(prefix + "Boot", (x, y - 0.008, reach - 0.055), 0.032, 0.06, rubber, axis="z", parent=hub, verts=18)
        cylinder(prefix + "Shaft", (x, y, reach - 0.012), 0.015, 0.055, yoke_metal, axis="z", parent=hub, verts=16)
        cylinder(prefix + "Collar", (x, y, reach + 0.012), 0.022, 0.014, brass, axis="z", parent=hub, verts=18)
        cylinder(prefix + "Hub", (x, y, face), 0.03, 0.018, metal_dark, axis="z", parent=hub, verts=28)
        cylinder(prefix + "HubRing", (x, y, face + 0.011), 0.017, 0.007, brass, axis="z", parent=hub, verts=20)
        torus(prefix + "Rim", (x, y - 0.012, face), 0.098, 0.013, yoke_metal, hub, axis="z")
        box(prefix + "SpokeL", (x - 0.046, y - 0.006, face), (0.054, 0.015, 0.013), yoke_metal, hub, 0.003)
        box(prefix + "SpokeR", (x + 0.046, y - 0.006, face), (0.054, 0.015, 0.013), yoke_metal, hub, 0.003)
        box(prefix + "SpokeD", (x, y - 0.054, face), (0.015, 0.048, 0.013), yoke_metal, hub, 0.003)
        for side, sx in (("L", -1.0), ("R", 1.0)):
            gx = x + sx * 0.1
            cylinder(prefix + "Grip" + side, (gx, y + 0.012, face + 0.016), 0.016, 0.092, rubber, axis="y", parent=hub, verts=18)
            sphere(prefix + "GripCap" + side, (gx, y + 0.058, face + 0.016), 0.017, rubber, hub)
            cylinder(prefix + "Horn" + side, (gx, y - 0.058, face + 0.012), 0.013, 0.034, rubber, axis="y", parent=hub, verts=14)
            rod(prefix + "HornJoin" + side, (x + sx * 0.08, y - 0.024, face), (gx, y - 0.042, face + 0.012), 0.01, yoke_metal, hub)
        cylinder(prefix + "Button", (x + 0.012, y + 0.006, face + 0.014), 0.005, 0.005, brass, axis="z", parent=hub, verts=14)
        return hub

    control_wheel("Yoke", -0.24, 1.275, 0.12)
    control_wheel("YokeCopilot", 0.32, 1.24, 0.12)

    # Rudder pedals on the floor ahead of the pilot.
    left_pedal = empty("PedalLeft", (-0.34, 1.24, -0.02), root)
    soft_box("PedalLeftPad", (-0.34, 1.30, -0.03), (0.1, 0.15, 0.024), rubber, left_pedal, 0.008)
    box("PedalLeftToe", (-0.34, 1.36, -0.03), (0.086, 0.018, 0.02), metal_dark, left_pedal, 0.002)
    box("PedalLeftArm", (-0.34, 1.24, 0.06), (0.016, 0.016, 0.14), metal_dark, left_pedal)
    cylinder("PedalLeftPivot", (-0.34, 1.23, 0.12), 0.012, 0.04, metal, axis="x", parent=left_pedal, verts=12)
    right_pedal = empty("PedalRight", (-0.14, 1.24, -0.02), root)
    soft_box("PedalRightPad", (-0.14, 1.30, -0.03), (0.1, 0.15, 0.024), rubber, right_pedal, 0.008)
    box("PedalRightToe", (-0.14, 1.36, -0.03), (0.086, 0.018, 0.02), metal_dark, right_pedal, 0.002)
    box("PedalRightArm", (-0.14, 1.24, 0.06), (0.016, 0.016, 0.14), metal_dark, right_pedal)
    cylinder("PedalRightPivot", (-0.14, 1.23, 0.12), 0.012, 0.04, metal, axis="x", parent=right_pedal, verts=12)
    box("PedalBar", (-0.24, 1.225, 0.12), (0.24, 0.016, 0.016), metal_dark, root)

    box("CabinLamp", (0.0, 2.45, 0.28), (0.14, 0.018, 0.06), brass, root, 0.004)
    box("CabinLampLens", (0.0, 2.438, 0.28), (0.1, 0.008, 0.04), white, root)
    compass = empty("Compass", (-0.24, 1.828, -0.2), root)
    cylinder("CompassMount", (-0.24, 1.8, -0.214), 0.012, 0.028, metal_dark, axis="y", parent=compass, verts=14)
    cylinder("CompassBowl", (-0.24, 1.828, -0.214), 0.058, 0.026, metal_dark, axis="z", parent=compass, verts=40)
    cylinder("CompassBezel", (-0.24, 1.828, -0.198), 0.062, 0.008, brass, axis="z", parent=compass, verts=40)
    textured_disc("CompassFace", (-0.24, 1.828, -0.192), 0.052, GAUGES / "compass.png", compass)
    box("CompassLubber", (-0.24, 1.878, -0.186), (0.004, 0.012, 0.003), brass, compass)
    cylinder("CompassGlass", (-0.24, 1.828, -0.186), 0.052, 0.003, glass, axis="z", parent=compass, verts=32)
    return root


def export_selected(path: Path, objects) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
        for child in obj.children_recursive:
            child.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
    )
    print("exported", path)


def setup_preview():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    scene.render.image_settings.file_format = "PNG"
    cam_data = bpy.data.cameras.new("PreviewCam")
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    link(cam)
    scene.camera = cam
    cam_data.lens = 28
    light_data = bpy.data.lights.new("Sun", "SUN")
    light_data.energy = 3.0
    light = bpy.data.objects.new("Sun", light_data)
    link(light)
    light.rotation_euler = (0.8, 0.15, 0.5)
    fill = bpy.data.lights.new("Fill", "AREA")
    fill.energy = 120.0
    fill_obj = bpy.data.objects.new("Fill", fill)
    link(fill_obj)
    fill_obj.location = blender_from_godot((0.0, 2.2, 0.35))
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.42, 0.5, 0.55, 1.0)
    return cam


def aim(cam, origin, target) -> None:
    cam.location = blender_from_godot(origin)
    direction = blender_from_godot(target) - cam.location
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def main() -> None:
    PREVIEW.mkdir(parents=True, exist_ok=True)
    clear()
    airframe = prepare_airframe()
    export_selected(OUT_PLANE, [airframe])

    clear()
    cabin = build_cabin()
    export_selected(OUT_CABIN, [cabin])

    clear()
    bpy.ops.import_scene.gltf(filepath=str(OUT_PLANE))
    bpy.ops.import_scene.gltf(filepath=str(OUT_CABIN))
    cam = setup_preview()
    shots = {
        "seat": ((-0.24, 1.63, 0.50), (-0.24, 1.42, -0.18)),
        "cabin": ((0.0, 2.28, 0.92), (-0.1, 1.55, -0.12)),
        "door": ((2.4, 1.55, -0.15), (0.2, 1.65, 0.4)),
        "panel": ((-0.24, 1.68, 0.08), (-0.24, 1.54, -0.24)),
        "stairs": ((3.4, 0.15, -1.15), (1.35, 0.25, 0.5)),
    }
    for name, (origin, target) in shots.items():
        aim(cam, origin, target)
        bpy.context.scene.render.filepath = str(PREVIEW / (name + ".png"))
        bpy.ops.render.render(write_still=True)
        print("preview", name)


if __name__ == "__main__":
    main()
