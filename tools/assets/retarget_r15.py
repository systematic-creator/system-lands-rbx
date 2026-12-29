"""Test conversion of a Quaternius rigged character to the 15-part R15 layout.

blender -b --python tools/assets/retarget_r15.py -- <character.fbx> <texture.png> <out dir> [action]

Lowers the arms from the T-pose, splits the mesh into 15 rigid R15 parts by bone weight,
builds an R15 armature, and transfers one animation onto it. Writes an FBX of the parts,
the transferred rotations as JSON, and preview tiles.
"""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils import Matrix, Vector
import meshkit, render

# R15 part -> (parent part, source bone that drives it, source bones merged into it)
MAP = {
    "LowerTorso": (None, "Hips", ["Body", "Hips", "Root"]),
    "UpperTorso": ("LowerTorso", "Torso", ["Abdomen", "Torso", "Shoulder.L", "Shoulder.R"]),
    "Head": ("UpperTorso", "Head", ["Neck", "Head"]),
}
for side, s in (("Left", "L"), ("Right", "R")):
    MAP.update({
        side + "UpperArm": ("UpperTorso", "UpperArm." + s, ["UpperArm." + s]),
        side + "LowerArm": (side + "UpperArm", "LowerArm." + s, ["LowerArm." + s]),
        side + "Hand": (side + "LowerArm", "Fist." + s, [b + "." + s for b in ("Fist", "Fist1", "Fist2", "Thumb1", "Thumb2")]),
        side + "UpperLeg": ("LowerTorso", "UpperLeg." + s, ["UpperLeg." + s]),
        side + "LowerLeg": (side + "UpperLeg", "LowerLeg." + s, ["LowerLeg." + s]),
        side + "Foot": (side + "LowerLeg", "Foot." + s, ["Foot." + s]),
    })
PART_OF = {b: p for p, (_, _, bs) in MAP.items() for b in bs}
HEIGHT = 5.4


def load(fbx, texture):
    meshkit.clear()
    bpy.ops.import_scene.fbx(filepath=fbx)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    img = bpy.data.images.load(texture)
    meshes = []
    for o in list(bpy.data.objects):
        if o.type != "MESH":
            continue
        if o.parent_type == "BONE" and o.parent_bone.startswith("Weapon"):
            bpy.data.objects.remove(o)
            continue
        meshes.append(o)
        for m in o.data.materials:
            nt = m.node_tree
            bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
            tex = nt.nodes.new("ShaderNodeTexImage")
            tex.image = img
            nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
            bsdf.inputs["Roughness"].default_value = 0.9
            bsdf.inputs["Alpha"].default_value = 1
            bsdf.inputs["Metallic"].default_value = 0
    return arm, meshes


def rest(arm):
    if arm.animation_data:
        arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis = Matrix()
    bpy.context.view_layer.update()


def lower_arms(arm):
    for s, sign in (("L", 1), ("R", -1)):
        pb = arm.pose.bones["UpperArm." + s]
        head = pb.head.copy()
        pb.matrix = Matrix.Translation(head) @ Matrix.Rotation(math.radians(82 * sign), 4, "Y") @ Matrix.Translation(-head) @ pb.matrix
        bpy.context.view_layer.update()


def world(arm, bone):
    return arm.matrix_world @ arm.pose.bones[bone].matrix


def owner(o, poly):
    if o.parent_type == "BONE":
        return PART_OF.get(o.parent_bone, "UpperTorso")
    score = {}
    for vi in poly.vertices:
        for g in o.data.vertices[vi].groups:
            p = PART_OF.get(o.vertex_groups[g.group].name)
            if p:
                score[p] = score.get(p, 0) + g.weight
    return max(score, key=score.get) if score else "UpperTorso"


def split(meshes, fit):
    dg = bpy.context.evaluated_depsgraph_get()
    bms = {p: bmesh.new() for p in MAP}
    uvs = {p: b.loops.layers.uv.new("UVMap") for p, b in bms.items()}
    mat = meshes[0].data.materials[0]
    for o in meshes:
        e = o.evaluated_get(dg)
        me = e.to_mesh()
        m = fit @ o.matrix_world
        cache = {}
        for poly in o.data.polygons:
            p = owner(o, poly)
            vs = []
            for vi in poly.vertices:
                if (p, vi) not in cache:
                    cache[(p, vi)] = bms[p].verts.new(m @ me.vertices[vi].co)
                vs.append(cache[(p, vi)])
            f = bms[p].faces.new(vs)
            for l, li in zip(f.loops, poly.loop_indices):
                l[uvs[p]].uv = me.uv_layers.active.data[li].uv
        e.to_mesh_clear()
    out = {}
    for p, b in bms.items():
        me = bpy.data.meshes.new(p)
        b.to_mesh(me)
        b.free()
        me.materials.append(mat)
        out[p] = bpy.data.objects.new(p, me)
        bpy.context.scene.collection.objects.link(out[p])
    return out


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
    fbx, texture, out = args[0], args[1], os.path.abspath(args[2])
    want = args[3] if len(args) > 3 else "Walk"
    os.makedirs(out, exist_ok=True)
    arm, meshes = load(fbx, texture)
    render.setup()
    action = next(a for a in bpy.data.actions if a.name.split("|")[-1] == want)
    f0, f1 = (int(v) for v in action.frame_range)
    show = f0 + (f1 - f0) // 4
    sc = bpy.context.scene
    arm.animation_data.action = action
    sc.frame_set(show)
    render.tile(meshes, os.path.join(out, "source.png"), pitch=8)

    rest(arm)
    lower_arms(arm)
    top = max((o.matrix_world @ v.co).z for o in meshes for v in o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices)
    k = HEIGHT / top
    fit = Matrix.Scale(k, 4)
    base = {p: world(arm, d) for p, (_, d, _) in MAP.items()}
    parts = split(meshes, fit)
    meshkit.export(list(parts.values()), os.path.join(out, "retargeted.fbx"))

    data = bpy.data.armatures.new("R15")
    rig = bpy.data.objects.new("R15", data)
    sc.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    for p, (parent, _, _) in MAP.items():
        b = data.edit_bones.new(p)
        b.head = fit @ base[p].translation
        b.tail = b.head + Vector((0, 0, 0.4))
        if parent:
            b.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for p, o in parts.items():
        g = o.vertex_groups.new(name=p)
        g.add(range(len(o.data.vertices)), 1.0, "REPLACE")
        o.modifiers.new("R15", "ARMATURE").object = rig

    # Carry each source bone's world-space change from the lowered-arm pose over to its R15 bone.
    arm.animation_data.action = action
    frames = []
    for fr in range(f0, f1 + 1):
        sc.frame_set(fr)
        target = {}
        for p, (_, d, _) in MAP.items():
            now = world(arm, d)
            delta = now.to_quaternion() @ base[p].to_quaternion().inverted()
            restm = data.bones[p].matrix_local
            target[p] = Matrix.Translation(fit @ now.translation) @ delta.to_matrix().to_4x4() @ restm.to_3x3().to_4x4()
        row = {}
        for p, (parent, _, _) in MAP.items():
            pb = rig.pose.bones[p]
            local = data.bones[p].matrix_local
            if parent:
                local = target[parent] @ data.bones[parent].matrix_local.inverted() @ local
            basis = local.inverted() @ target[p]
            pb.rotation_mode = "QUATERNION"
            pb.matrix_basis = basis
            pb.keyframe_insert("rotation_quaternion", frame=fr)
            pb.keyframe_insert("location", frame=fr)
            row[p] = [round(v, 4) for v in (*basis.to_quaternion(), *basis.translation)]
        frames.append(row)
    sc.frame_set(show)
    render.tile(list(parts.values()), os.path.join(out, "retargeted.png"), pitch=8)
    counts = {p: meshkit.tris(o) for p, o in parts.items()}
    with open(os.path.join(out, "retarget.json"), "w") as f:
        json.dump({"action": want, "tris": sum(counts.values()), "parts": counts, "frames": frames}, f)
    print("RETARGET", want, len(frames), sum(counts.values()), counts)


main()
