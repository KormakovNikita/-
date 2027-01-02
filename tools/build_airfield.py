"""Build abandoned airfield structures for DEAD ALTITUDE.

Run:
  blender --background --python tools/build_airfield.py
"""

import math
import os

import bpy
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "assets", "models", "airfield")


def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(name, color, metallic=0.0, roughness=0.8):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    bsdf = material.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    return material


def box(name, loc, size, material, rot=(0.0, 0.0, 0.0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    obj.data.materials.append(material)
    return obj


def cyl(name, loc, radius, depth, material, rot=(0.0, 0.0, 0.0), verts=12):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot
    )
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(material)
    return obj


def export(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
    )
    print("wrote", path)


def build_dispatcher():
    clear()
    concrete = mat("concrete", (0.34, 0.33, 0.30), 0.0, 0.9)
    corrugated = mat("corrugated", (0.28, 0.22, 0.16), 0.35, 0.62)
    rust = mat("rust", (0.32, 0.16, 0.08), 0.45, 0.7)
    dark = mat("dark", (0.05, 0.05, 0.045), 0.1, 0.7)
    glass = mat("glass", (0.12, 0.16, 0.15), 0.0, 0.15)

    box("Floor", (0, 0, 0.08), (7.2, 5.4, 0.16), concrete)
    box("WallBack", (0, 2.62, 1.7), (7.2, 0.16, 3.1), corrugated)
    box("WallLeft", (-3.52, 0, 1.7), (0.16, 5.4, 3.1), corrugated)
    box("WallRight", (3.52, 0, 1.7), (0.16, 5.4, 3.1), corrugated)
    box("WallFrontL", (-2.15, -2.62, 1.7), (2.9, 0.16, 3.1), corrugated)
    box("WallFrontR", (2.35, -2.62, 1.7), (2.5, 0.16, 3.1), corrugated)
    box("DoorHole", (0.15, -2.62, 1.15), (1.15, 0.08, 2.2), dark)
    box("WindowL", (-2.1, -2.68, 1.85), (1.3, 0.06, 0.9), glass)
    box("WindowR", (2.2, -2.68, 1.85), (1.1, 0.06, 0.9), glass)
    box("Roof", (0.1, 0.05, 3.38), (7.6, 5.8, 0.14), rust, rot=(0.0, math.radians(6.0), math.radians(-3.0)))
    box("RoofPatch", (-1.6, 0.8, 3.52), (2.2, 1.6, 0.06), corrugated, rot=(0.0, math.radians(6.0), 0.2))
    box("Step", (0.15, -3.15, 0.12), (1.6, 0.7, 0.24), concrete)
    box("Sign", (0.1, -2.78, 2.85), (2.4, 0.06, 0.42), rust)
    cyl("Mast", (2.6, 1.8, 5.1), 0.06, 3.4, rust, verts=8)
    box("Antenna", (2.6, 1.8, 6.7), (1.4, 0.05, 0.05), rust)
    export(os.path.join(OUT, "dispatcher_shack.glb"))


def build_shed():
    clear()
    concrete = mat("concrete", (0.32, 0.31, 0.28), 0.0, 0.92)
    corrugated = mat("corrugated", (0.26, 0.24, 0.2), 0.4, 0.58)
    rust = mat("rust", (0.30, 0.15, 0.07), 0.5, 0.66)
    dark = mat("dark", (0.04, 0.04, 0.038), 0.05, 0.75)
    box("Floor", (0, 0, 0.06), (4.4, 3.6, 0.12), concrete)
    box("WallBack", (0, 1.72, 1.35), (4.4, 0.12, 2.5), corrugated)
    box("WallLeft", (-2.14, 0, 1.35), (0.12, 3.6, 2.5), corrugated)
    box("WallRight", (2.14, 0.2, 1.35), (0.12, 3.2, 2.5), corrugated)
    box("WallFrontL", (-1.35, -1.72, 1.35), (1.7, 0.12, 2.5), corrugated)
    box("Door", (0.7, -1.72, 1.05), (1.3, 0.06, 2.0), dark)
    box("Roof", (0, 0, 2.68), (4.8, 4.0, 0.1), rust, rot=(math.radians(4.0), 0.0, 0.0))
    box("Vent", (1.3, 0.4, 2.9), (0.5, 0.5, 0.35), rust)
    export(os.path.join(OUT, "utility_shed.glb"))


def build_fuel_shelter():
    clear()
    concrete = mat("concrete", (0.30, 0.29, 0.26), 0.0, 0.9)
    rust = mat("rust", (0.28, 0.14, 0.07), 0.55, 0.6)
    corrugated = mat("corrugated", (0.24, 0.2, 0.14), 0.4, 0.55)
    box("Pad", (0, 0, 0.05), (8.5, 5.2, 0.1), concrete)
    for x in (-3.6, 3.6):
        for y in (-2.0, 2.0):
            cyl("Post", (x, y, 1.7), 0.09, 3.4, rust, verts=8)
    box("Roof", (0, 0, 3.45), (8.8, 5.6, 0.1), corrugated, rot=(0.0, math.radians(5.0), 0.0))
    box("Beam", (0, 0, 3.15), (8.2, 0.12, 0.16), rust)
    export(os.path.join(OUT, "fuel_shelter.glb"))


def build_bowser():
    clear()
    rust = mat("rust", (0.34, 0.16, 0.08), 0.4, 0.62)
    tank = mat("tank", (0.22, 0.24, 0.18), 0.25, 0.55)
    rubber = mat("rubber", (0.04, 0.04, 0.04), 0.0, 0.85)
    dark = mat("dark", (0.08, 0.08, 0.07), 0.3, 0.5)
    box("Chassis", (0, 0, 0.55), (2.2, 5.4, 0.28), rust)
    cyl("Tank", (0, -0.2, 1.45), 0.85, 3.6, tank, rot=(math.radians(90.0), 0.0, 0.0), verts=16)
    box("Cab", (0, 2.15, 1.25), (1.9, 1.3, 1.3), rust)
    box("Glass", (0, 2.72, 1.45), (1.5, 0.06, 0.55), dark)
    for x, y in ((-0.95, 1.7), (0.95, 1.7), (-0.95, -1.6), (0.95, -1.6)):
        cyl("Wheel", (x, y, 0.42), 0.42, 0.28, rubber, rot=(0.0, math.radians(90.0), 0.0), verts=12)
    cyl("Hose", (0.7, -2.3, 0.9), 0.06, 1.4, dark, rot=(math.radians(70.0), 0.0, 0.0), verts=8)
    export(os.path.join(OUT, "fuel_bowser.glb"))


def build_mast():
    clear()
    rust = mat("rust", (0.30, 0.16, 0.09), 0.55, 0.5)
    dark = mat("dark", (0.08, 0.08, 0.07), 0.4, 0.45)
    concrete = mat("concrete", (0.32, 0.31, 0.28), 0.0, 0.9)
    box("Foot", (0, 0, 0.15), (2.4, 2.4, 0.3), concrete)
    height = 16.0
    for i, z in enumerate([1.2, 4.2, 7.2, 10.2, 13.2]):
        span = 1.5 - i * 0.16
        for sx, sy in ((-1, -1), (-1, 1), (1, -1), (1, 1)):
            cyl("Leg", (sx * span * 0.45, sy * span * 0.45, z), 0.05, 3.0, rust, verts=6)
        box("BraceX", (0, 0, z + 1.2), (span, 0.05, 0.05), dark)
        box("BraceY", (0, 0, z + 1.2), (0.05, span, 0.05), dark)
    cyl("Tip", (0, 0, height), 0.04, 2.2, rust, verts=6)
    box("Dish", (0.7, 0, 12.4), (0.08, 1.1, 1.1), dark)
    export(os.path.join(OUT, "radio_mast.glb"))


def build_ruin():
    clear()
    concrete = mat("concrete", (0.30, 0.29, 0.26), 0.0, 0.92)
    corrugated = mat("corrugated", (0.25, 0.2, 0.15), 0.4, 0.6)
    rust = mat("rust", (0.32, 0.15, 0.07), 0.5, 0.64)
    box("Slab", (0, 0, 0.08), (14.0, 10.0, 0.16), concrete)
    box("WallBack", (0, 4.8, 2.2), (14.0, 0.22, 4.2), corrugated)
    box("WallLeft", (-6.9, 0.4, 2.0), (0.22, 9.0, 3.8), corrugated)
    box("WallRightBroken", (6.9, -1.5, 1.4), (0.22, 5.2, 2.6), rust)
    box("FallenRoof", (1.5, -1.2, 0.7), (8.0, 4.5, 0.12), rust, rot=(math.radians(18.0), math.radians(-8.0), 0.3))
    box("RubbleA", (-3.2, -2.4, 0.45), (2.2, 1.4, 0.7), concrete, rot=(0.2, 0.1, 0.4))
    box("RubbleB", (3.4, 1.6, 0.35), (1.6, 1.8, 0.5), corrugated, rot=(-0.15, 0.2, -0.5))
    export(os.path.join(OUT, "ruined_hangar.glb"))


def build_container():
    clear()
    rust = mat("rust", (0.28, 0.18, 0.1), 0.35, 0.68)
    dark = mat("dark", (0.07, 0.07, 0.06), 0.2, 0.6)
    box("Body", (0, 0, 1.3), (2.4, 6.0, 2.5), rust)
    box("Door", (0, 3.02, 1.3), (2.2, 0.08, 2.3), dark)
    box("Rib", (1.22, 0, 1.3), (0.06, 5.8, 2.3), rust)
    export(os.path.join(OUT, "rust_container.glb"))


if __name__ == "__main__":
    build_dispatcher()
    build_shed()
    build_fuel_shelter()
    build_bowser()
    build_mast()
    build_ruin()
    build_container()
