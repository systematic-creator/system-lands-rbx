"""Procedural low-poly assets for the first batch. Each returns a list of Blender objects."""
import json, math, os
import bpy
from meshkit import Mesh

HERE = os.path.dirname(os.path.abspath(__file__))
LEAVES = ("leaf", "leaf_dark")


def tree_oak(m):
    m.loft("bark", [(0, 1.5, 1.5), (0.8, 1.0, 1.0), (4, 0.8, 0.8), (8, 0.6, 0.6)], n=6)
    m.beam("bark", (0, 0, 5), (2.4, 0.4, 8), 0.6)
    m.beam("bark", (0, 0, 5.5), (-2.2, -0.6, 8.2), 0.6)
    m.blob(LEAVES, (0, 0, 10.5), (4.2, 4.0, 3.4), sub=2)
    m.blob(LEAVES, (2.8, 0.5, 9.2), (2.6, 2.5, 2.2), sub=2)
    m.blob(LEAVES, (-2.7, -0.7, 9.4), (2.6, 2.4, 2.2), sub=2)
    m.blob(("leaf_light", "leaf"), (0.4, 0.3, 13), (2.4, 2.3, 1.8), sub=1)


def tree_pine(m):
    m.cyl("bark", (0, 0, 0), 0.9, 0.5, 5, n=6)
    for i, (z, r, h) in enumerate([(3, 4.2, 5), (6, 3.4, 4.6), (9, 2.6, 4.2), (11.8, 1.7, 3.8)]):
        m.cyl("pine" if i % 2 == 0 else "leaf_dark", (0, 0, z), r, 0, h, n=8, rot=(0, 0, i * 17))


def bush(m):
    m.blob(LEAVES, (0, 0, 1.2), (1.7, 1.5, 1.4), sub=2, floor=0)
    m.blob(LEAVES, (1.2, 0.3, 0.9), (1.1, 1.0, 1.0), sub=1, floor=0)
    m.blob(LEAVES, (-1.1, -0.2, 0.9), (1.1, 1.0, 1.0), sub=1, floor=0)
    for i in range(9):
        a = i * 2.4
        e = 0.15 + (i % 3) * 0.35
        m.blob("berry", (1.75 * math.cos(a) * math.cos(e), 1.55 * math.sin(a) * math.cos(e), 1.2 + 1.45 * math.sin(e)),
               (0.24, 0.24, 0.24), jitter=0)


def rock(seed_size):
    def make(m):
        x, y, z = seed_size
        m.blob(("stone_light", "stone"), (0, 0, z * 0.55), (x, y, z), jitter=0.16, sub=2, floor=0)
        m.blob(("stone", "stone_dark"), (x * 0.85, -y * 0.4, z * 0.2), (x * 0.4, y * 0.4, z * 0.4), jitter=0.2, floor=0)
    return make


def crate(m):
    s = 3.0
    m.box("plank", (0, 0, s / 2), (s - 0.2, s - 0.2, s - 0.2))
    h, t = s / 2 - 0.15, 0.36
    for a in (-h, h):
        for b in (-h, h):
            m.box("timber_dark", (a, b, s / 2), (t, t, s))
            m.box("timber_dark", (0, a, s / 2 + b), (s - 0.5, t - 0.04, t - 0.04))
            m.box("timber_dark", (a, 0, s / 2 + b), (t - 0.04, s - 0.5, t - 0.04))
    for k in (-1, 1):
        m.box("timber", (0, k * 1.42, s / 2), (3.3, 0.14, 0.34), rot=(0, 45 * k, 0))
        m.box("timber", (k * 1.42, 0, s / 2), (0.14, 3.3, 0.34), rot=(45 * k, 0, 0))


def campfire(m):
    m.cyl("shadow", (0, 0, 0), 1.5, 1.4, 0.1, n=10)
    for i in range(8):
        a = i * 2 * math.pi / 8
        m.blob(("stone", "stone_dark"), (1.7 * math.cos(a), 1.7 * math.sin(a), 0.25), (0.56, 0.45, 0.38), floor=0)
    for i in range(4):
        a = i * math.pi / 2 + 0.4
        m.beam("bark", (1.2 * math.cos(a), 1.2 * math.sin(a), 0.2), (0, 0, 1.3), 0.36)
    m.cyl("ember", (0, 0, 0.1), 0.8, 0.5, 0.3, n=6)
    m.cyl("flame", (0, 0, 0.4), 0.8, 0, 2.3, n=5)
    m.cyl("flame_core", (0.15, -0.45, 0.4), 0.45, 0, 1.5, n=5)
    m.cyl("flame", (-0.4, 0.3, 0.4), 0.4, 0, 1.5, n=5, rot=(0, -15, 0))


def house(m):
    w, d, h = 12, 10, 7
    m.box("stone_dark", (0, 0, 0.5), (w + 0.6, d + 0.6, 1))
    m.box("plaster", (0, 0, 1 + h / 2), (w, d, h))
    for x in (-w / 2, w / 2):
        for y in (-d / 2, d / 2):
            m.box("timber_dark", (x, y, 1 + h / 2), (0.7, 0.7, h))
    for z in (1.2, 1 + h - 0.2):
        m.box("timber", (0, 0, z), (w + 0.4, d + 0.4, 0.5))
    for x in (-1.8, 1.8):
        m.box("timber", (x, -d / 2, 1 + h / 2), (0.45, 0.4, h))
    m.box("timber_dark", (0, -d / 2 - 0.05, 3.5), (3, 0.3, 5))
    m.box("iron", (0.9, -d / 2 - 0.25, 3.4), (0.25, 0.15, 0.4))
    for x in (-3.9, 3.9):
        m.box("timber", (x, -d / 2 - 0.05, 4.8), (2.2, 0.3, 2.2))
        m.box("shadow", (x, -d / 2 - 0.12, 4.8), (1.6, 0.3, 1.6))
    for x in (-w / 2, w / 2):
        m.beam("timber", (x, -d / 2 + 0.4, 1.5), (x, 0, 7.6), 0.4)
        m.beam("timber", (x, d / 2 - 0.4, 1.5), (x, 0, 7.6), 0.4)
    # Gable and roof, running along x.
    m.loft("plaster", [(0, w / 2 * 1.414, d / 2 * 1.414), (4.2, w / 2 * 1.414, 0.05)], n=4, at=(0, 0, 1 + h))
    run, rise = d / 2 + 1.2, 4.6
    ang = math.degrees(math.atan2(rise, d / 2))
    length = math.hypot(run, rise * run / (d / 2))
    for k in (-1, 1):
        cz = 1 + h + rise - (rise * run / (d / 2)) / 2 + 0.2
        m.box("thatch", (0, k * run / 2, cz), (w + 2, length, 0.7), rot=(-k * ang, 0, 0))
        m.box("thatch_dark", (0, k * run * 0.75, 1 + h + rise - rise * 1.5 * run / d + 0.55), (w + 2.1, 0.8, 0.5), rot=(-k * ang, 0, 0))
    m.box("timber_dark", (0, 0, 1 + h + rise + 0.3), (w + 2.4, 0.8, 0.7))
    m.box("stone", (3.5, 2.2, 11), (1.6, 1.6, 5))
    m.box("stone_dark", (3.5, 2.2, 13.6), (2, 2, 0.5))


def wall(m):
    m.box("stone_dark", (0, 0, 0.5), (8, 1.4, 1))
    m.box("plaster", (0, 0, 4.5), (7.8, 0.8, 6.9))
    for x in (-3.7, 0, 3.7):
        m.box("timber_dark", (x, 0, 4.5), (0.6, 1.1, 7))
    for z in (1.3, 4.5, 7.7):
        m.box("timber", (0, 0, z), (7.9, 1.0, 0.55))
    for k in (-1, 1):
        m.box("timber", (k * 1.85, 0, 2.9), (4.2, 0.92, 0.45), rot=(0, k * 40, 0))


def knife(m):
    m.cyl("bark", (0, 0, 0), 0.13, 0.12, 0.7, n=6)
    for z in (0.5, 0.62, 0.74):
        m.cyl("cord", (0, 0, z), 0.17, 0.17, 0.09, n=6)
    m.loft("flint", [(0, 0.14, 0.07), (0.3, 0.26, 0.09), (0.7, 0.18, 0.07), (1.05, 0.01, 0.01)],
           n=4, turn=0, at=(0, 0, 0.75))


def sword(m):
    m.blob("brass", (0, 0, 0.12), (0.16, 0.16, 0.16), jitter=0)
    m.cyl("leather", (0, 0, 0.2), 0.1, 0.1, 0.7, n=6)
    m.box("brass", (0, 0, 0.98), (1.0, 0.24, 0.18))
    m.loft("steel", [(0, 0.2, 0.06), (1.9, 0.16, 0.05), (2.4, 0.01, 0.01)], n=4, turn=0, at=(0, 0, 1.05))
    m.box("steel_dark", (0, 0, 1.9), (0.07, 0.11, 1.6))


ASSETS = [
    ("mdl_env_tree_oak", "Oak tree", "tree", tree_oak),
    ("mdl_env_tree_pine", "Pine tree", "tree", tree_pine),
    ("mdl_env_bush_berry", "Berry bush", "bush", bush),
    ("mdl_env_rock_large", "Large rock", "prop", rock((2.2, 1.8, 1.8))),
    ("mdl_env_rock_flat", "Flat rock", "prop", rock((2.0, 1.5, 0.7))),
    ("mdl_env_rock_tall", "Standing rock", "prop", rock((1.0, 0.9, 2.2))),
    ("mdl_prop_crate", "Crate", "prop", crate),
    ("mdl_prop_campfire", "Campfire", "prop", campfire),
    ("mdl_prop_house_timber", "Timber house", "building", house),
    ("mdl_prop_wall_timber", "Timber wall", "building", wall),
    ("mdl_wpn_stone_knife", "Stone knife", "weapon", knife),
    ("mdl_wpn_short_sword", "Short sword", "weapon", sword),
]
BUDGET = {"prop": 300, "weapon": 300, "bush": 400, "tree": 800, "building": 1500, "character": 2500}


def build(key, fn, mat):
    m = Mesh(sum(map(ord, key)))
    fn(m)
    return [m.obj(key, mat)]


# Profiles for body parts: (height 0..1, width scale, depth scale).
SHAPES = {
    "UpperTorso": [(0, 0.86, 0.9), (0.55, 1.0, 1.0), (0.88, 1.02, 0.95), (1, 0.8, 0.75)],
    "LowerTorso": [(0, 0.85, 0.85), (0.4, 1.0, 1.0), (1, 0.95, 0.95)],
    "Head": [(0, 0.6, 0.62), (0.2, 0.92, 0.95), (0.7, 1.0, 1.0), (0.92, 0.85, 0.85), (1, 0.55, 0.55)],
    "UpperArm": [(0, 0.85, 0.85), (0.8, 1.05, 1.05), (1, 0.8, 0.8)],
    "LowerArm": [(0, 0.8, 0.8), (1, 1.0, 1.0)],
    "Hand": [(0, 0.75, 0.8), (0.4, 1.05, 1.05), (1, 0.85, 0.9)],
    "UpperLeg": [(0, 0.85, 0.85), (1, 1.05, 1.05)],
    "LowerLeg": [(0, 0.8, 0.8), (0.7, 1.0, 1.0), (1, 0.95, 0.95)],
    "Foot": [(0, 1.0, 1.0), (0.5, 1.0, 0.95), (1, 0.85, 0.65)],
}
TINTS = {"skin": (0.75, 0.51, 0.30), "top": (0.045, 0.155, 0.58), "bottom": (0.19, 0.09, 0.038), "boots": (0.048, 0.03, 0.02)}


def body_role(name):
    if name == "Head" or "Hand" in name or "LowerArm" in name:
        return "skin"
    if name == "UpperTorso" or "UpperArm" in name:
        return "top"
    return "boots" if "Foot" in name else "bottom"


def body():
    """One rigid mesh per R15 part, fitted to the layout in shared/core/rigdef.luau."""
    with open(os.path.join(HERE, "r15_layout.json")) as f:
        layout = json.load(f)
    mats = {}
    for role, c in TINTS.items():
        mt = bpy.data.materials.new("sl_" + role)
        mt.use_nodes = True
        mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*c, 1)
        mt.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
        mats[role] = mt
    objs = []
    k = 1 / math.cos(math.pi / 8)
    for p in layout:
        shape = SHAPES[p["name"].replace("Left", "").replace("Right", "")]
        m = Mesh()
        rings = [((t - 0.5) * p["h"], p["w"] / 2 * a * k, p["d"] / 2 * b * k, (1 - b) * p["d"] * 0.4) for t, a, b in shape]
        m.loft("stone", rings, n=8)
        o = m.obj(p["name"], mats[body_role(p["name"])])
        # Roblox (x, y, z) with front -Z becomes Blender (-x, z, y) with front -Y.
        o.location = (-p["x"], p["z"], p["y"])
        objs.append(o)
    return objs
