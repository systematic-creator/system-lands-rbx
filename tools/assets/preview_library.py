"""Renders preview tiles of library models without changing them.

blender -b --python tools/assets/preview_library.py -- <out dir> <model.fbx>[::<texture.png>] ...
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import meshkit, render

args = sys.argv[sys.argv.index("--") + 1:]
out = os.path.abspath(args[0])
os.makedirs(out, exist_ok=True)
report = {}
for a in args[1:]:
    path, _, texture = a.partition("::")
    name = os.path.splitext(os.path.basename(path))[0]
    meshkit.clear()
    bpy.ops.import_scene.fbx(filepath=path)
    render.setup()
    meshes = [o for o in bpy.data.objects if o.type == "MESH" and not o.parent_bone.startswith("Weapon")]
    img = bpy.data.images.load(texture) if texture else None
    for m in {m for o in meshes for m in o.data.materials if m}:
        bsdf = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if not bsdf:
            continue
        bsdf.inputs["Roughness"].default_value = 0.9
        bsdf.inputs["Metallic"].default_value = 0
        bsdf.inputs["Alpha"].default_value = 1
        if img:
            t = m.node_tree.nodes.new("ShaderNodeTexImage")
            t.image = img
            m.node_tree.links.new(t.outputs["Color"], bsdf.inputs["Base Color"])
    for o in bpy.data.objects:
        if o.type == "ARMATURE":
            idle = next((x for x in bpy.data.actions if x.name.split("|")[-1] == "Idle"), None)
            if idle:
                o.animation_data.action = idle
                bpy.context.scene.frame_set(int(idle.frame_range[0]))
    report[name] = sum(meshkit.tris(o) for o in meshes)
    render.tile(meshes, os.path.join(out, name + ".png"), pitch=8 if img else 20)
with open(os.path.join(out, "library.json"), "w") as f:
    json.dump(report, f, indent=1)
print("LIB", report)
