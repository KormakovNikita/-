import bpy
import bmesh
from mathutils import Vector

SRC = "/workspace/assets/models/light_aircraft_open.glb"
DST = "/workspace/assets/models/light_aircraft_open.glb"

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
obj = [o for o in bpy.data.objects if o.type == "MESH" and o.name == "Airframe"][0]
bpy.context.view_layer.objects.active = obj
obj.select_set(True)

mesh = obj.data
bm = bmesh.new()
bm.from_mesh(mesh)
bm.verts.ensure_lookup_table()

# Drop the broken fin shards floating above the tail.
doomed = []
for v in bm.verts:
    w = obj.matrix_world @ v.co
    if w.y < -4.85 and abs(w.x) < 0.22 and w.z > 3.02:
        doomed.append(v)
print("removed fin shards", len(doomed))
bmesh.ops.delete(bm, geom=doomed, context="VERTS")
bm.to_mesh(mesh)
bm.free()
mesh.update()

# Rebuild a simple weathered vertical stabilizer and rudder.
fin = bpy.data.meshes.new("TailFin")
fin_obj = bpy.data.objects.new("TailFin", fin)
bpy.context.collection.objects.link(fin_obj)
bm = bmesh.new()

def add_fin(y0, y1, z0, z1, half_t, sweep):
    # y grows toward the nose in this mesh? Tail is negative Y, so the fin
    # leading edge is the less-negative end.
    verts = []
    profile = [
        (y0, z0),
        (y1, z0),
        (y1 - sweep, z1),
        (y0 - sweep * 0.35, z1),
    ]
    for x in (-half_t, half_t):
        for y, z in profile:
            verts.append(bm.verts.new((x, y, z)))
    bm.verts.ensure_lookup_table()
    faces = [
        (0, 1, 2, 3),
        (4, 7, 6, 5),
        (0, 4, 5, 1),
        (1, 5, 6, 2),
        (2, 6, 7, 3),
        (3, 7, 4, 0),
    ]
    for f in faces:
        bm.faces.new([verts[i] for i in f])

# Main fin, then a slightly inset rudder so the tail reads as a control surface.
add_fin(-4.28, -5.12, 2.28, 3.68, 0.04, 0.34)
add_fin(-5.04, -5.22, 2.34, 3.58, 0.03, 0.0)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(fin)
bm.free()

mat = bpy.data.materials.new("TailFinPaint")
mat.use_nodes = True
bsdf = mat.node_tree.nodes.get("Principled BSDF")
if bsdf:
    bsdf.inputs["Base Color"].default_value = (0.62, 0.52, 0.38, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.62
fin.materials.append(mat)

bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
fin_obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.object.join()

bpy.ops.export_scene.gltf(
    filepath=DST,
    export_format="GLB",
    use_selection=False,
    export_apply=True,
)
print("exported", DST)
