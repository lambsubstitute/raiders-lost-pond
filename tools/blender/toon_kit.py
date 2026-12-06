"""Shared helpers for Raiders of the Lost Pond backgrounds: cel-shaded Blender rooms.

Each room script imports this and renders headless:

    /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/blender/kettle_pond.py

Look: clean cartoon. Flat colours with two or three light steps (Shader to RGB -> constant
colour ramp -> emission) and dark outlines from an inverted hull (flipped Solidify shell with a
back-face-culled ink material). Renders 1280x720 = game pixels, so the JSON written by
`project()` is already in game coordinates.
"""
import json
import math
import os
import random

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

W, H = 1280, 720
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "art", "renders")
INK = (0.07, 0.05, 0.06)


def lin(c):
    """Colours are written as sRGB (like a paint picker); emission wants linear."""
    return tuple(((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c)


# ---------------------------------------------------------------- scene ----
def reset_scene(samples=16):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scn = bpy.context.scene
    engines = {e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items}
    scn.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
    scn.render.resolution_x = W
    scn.render.resolution_y = H
    scn.render.resolution_percentage = 100
    scn.render.film_transparent = False
    scn.view_settings.view_transform = "Standard"
    scn.view_settings.look = "None"
    try:
        scn.eevee.taa_render_samples = samples
        scn.eevee.use_shadows = True
    except AttributeError:
        pass
    return scn


def world_color(top, horizon):
    """Flat two-tone sky gradient (screen-space), used only as the visible background."""
    w = bpy.data.worlds.new("Sky")
    bpy.context.scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (*lin(horizon), 1)
    ramp.color_ramp.elements[0].position = 0.35
    ramp.color_ramp.elements[1].color = (*lin(top), 1)
    ramp.color_ramp.elements[1].position = 1.0
    nt.links.new(tc.outputs["Window"], sep.inputs[0])
    nt.links.new(sep.outputs["Y"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = 1.0
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])


def camera(loc, look_at, lens=35):
    data = bpy.data.cameras.new("Cam")
    data.lens = lens
    cam = bpy.data.objects.new("Cam", data)
    bpy.context.scene.collection.objects.link(cam)
    cam.location = loc
    d = Vector(look_at) - Vector(loc)
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = cam
    return cam


def sun(rot_deg, energy=3.0, color=(1, 0.97, 0.9)):
    d = bpy.data.lights.new("Sun", "SUN")
    d.energy = energy
    d.color = color
    d.angle = math.radians(2)
    o = bpy.data.objects.new("Sun", d)
    bpy.context.scene.collection.objects.link(o)
    o.rotation_euler = tuple(math.radians(a) for a in rot_deg)
    return o


def point(loc, energy, color=(1, 1, 1), radius=0.2):
    d = bpy.data.lights.new("Pt", "POINT")
    d.energy = energy
    d.color = color
    d.shadow_soft_size = radius
    o = bpy.data.objects.new("Pt", d)
    bpy.context.scene.collection.objects.link(o)
    o.location = loc
    return o


# ------------------------------------------------------------ materials ----
_MATS = {}


def toon(name, color, shade=0.62, light=1.12, steps=3):
    """Cel material: diffuse lighting quantised into `steps` flat bands of `color`."""
    if name in _MATS:
        return _MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    diff.inputs["Color"].default_value = (1, 1, 1, 1)
    s2r = nt.nodes.new("ShaderNodeShaderToRGB")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    cr = ramp.color_ramp
    cr.interpolation = "CONSTANT"
    dark = lin(tuple(c * shade for c in color))
    lit = lin(tuple(min(1.0, c * light) for c in color))
    color = lin(color)
    cr.elements[0].position = 0.0
    cr.elements[0].color = (*dark, 1)
    cr.elements[1].position = 0.18
    cr.elements[1].color = (*color, 1)
    if steps >= 3:
        e = cr.elements.new(0.6)
        e.color = (*lit, 1)
    emit = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(diff.outputs[0], s2r.inputs[0])
    nt.links.new(s2r.outputs["Color"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], emit.inputs["Color"])
    nt.links.new(emit.outputs[0], out.inputs["Surface"])
    m.diffuse_color = (*color, 1)
    _MATS[name] = m
    return m


def flat(name, color, strength=1.0):
    """Unlit colour (screens, glows, sky cards)."""
    if name in _MATS:
        return _MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs["Color"].default_value = (*lin(color), 1)
    emit.inputs["Strength"].default_value = strength
    nt.links.new(emit.outputs[0], out.inputs["Surface"])
    _MATS[name] = m
    return m


def image_mat(name, path, strength=1.0):
    """Unlit image texture (e.g. the crisis-room world map drawn by Pillow)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(path)
    emit.inputs["Strength"].default_value = strength
    nt.links.new(tex.outputs["Color"], emit.inputs["Color"])
    nt.links.new(emit.outputs[0], out.inputs["Surface"])
    return m


def ink():
    if "ink" in _MATS:
        return _MATS["ink"]
    m = flat("ink", INK)
    m.use_backface_culling = True
    return m


# ------------------------------------------------------------- geometry ----
def _finish(obj, material, outline):
    obj.data.materials.append(material)
    if outline:
        obj.data.materials.append(ink())
        mod = obj.modifiers.new("outline", "SOLIDIFY")
        mod.thickness = outline
        mod.offset = 1.0
        mod.use_flip_normals = True
        mod.use_rim = False
        mod.material_offset = 1
    return obj


def _link(obj):
    bpy.context.scene.collection.objects.link(obj)
    return obj


def _from_op(name):
    o = bpy.context.active_object
    o.name = name
    return o


def box(name, size, loc, material, rot=(0, 0, 0), outline=0.03, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=[math.radians(a) for a in rot])
    o = _from_op(name)
    o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        b = o.modifiers.new("bevel", "BEVEL")
        b.width = bevel
        b.segments = 2
    return _finish(o, material, outline)


def cyl(name, r, h, loc, material, rot=(0, 0, 0), verts=24, outline=0.03, r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=h, location=loc,
                                            rotation=[math.radians(a) for a in rot])
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r, radius2=r2, depth=h, location=loc,
                                        rotation=[math.radians(a) for a in rot])
    return _finish(_from_op(name), material, outline)


def blob(name, radius, loc, material, scale=(1, 1, 1), jitter=0.0, seed=0, subdiv=3, outline=0.03,
         smooth=True):
    """Icosphere, optionally lumpy (rocks, bushes, clouds, hills)."""
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdiv, radius=radius, location=loc)
    o = _from_op(name)
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if jitter:
        rng = random.Random(seed)
        for v in o.data.vertices:
            n = v.co.normalized()
            v.co += n * (rng.uniform(-1, 1) * jitter * radius)
    if smooth:
        for p in o.data.polygons:
            p.use_smooth = True
    return _finish(o, material, outline)


def plane(name, size, loc, material, rot=(0, 0, 0), outline=0.0):
    bpy.ops.mesh.primitive_plane_add(size=1, location=loc, rotation=[math.radians(a) for a in rot])
    o = _from_op(name)
    o.scale = (size[0], size[1], 1)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _finish(o, material, outline)


def poly(name, pts, material, outline=0.0):
    """Flat polygon through the given world points, in order (a crevasse, a sea segment, a crack)."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(p) for p in pts], [], [list(range(len(pts)))])
    me.update()
    return _finish(_link(bpy.data.objects.new(name, me)), material, outline)


def disc(name, radius, loc, material, scale=(1, 1, 1), verts=48, outline=0.0, jitter=0.0, seed=0):
    """Flat irregular disc (pond surface, rug)."""
    bpy.ops.mesh.primitive_circle_add(vertices=verts, radius=radius, fill_type="NGON", location=loc)
    o = _from_op(name)
    if jitter:
        rng = random.Random(seed)
        for v in o.data.vertices:
            d = Vector((v.co.x, v.co.y, 0))
            if d.length > 1e-4:
                k = 1 + jitter * math.sin(math.atan2(d.y, d.x) * 3 + seed) + rng.uniform(-jitter, jitter) * 0.3
                v.co.x *= k
                v.co.y *= k
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _finish(o, material, outline)


def text(name, body, loc, material, size=0.5, rot=(90, 0, 0), extrude=0.02, align="CENTER", font=None):
    curve = bpy.data.curves.new(name, "FONT")
    curve.body = body
    curve.size = size
    curve.extrude = extrude
    curve.align_x = align
    curve.align_y = "CENTER"
    if font and os.path.exists(font):
        curve.font = bpy.data.fonts.load(font)
    o = bpy.data.objects.new(name, curve)
    _link(o)
    o.location = loc
    o.rotation_euler = [math.radians(a) for a in rot]
    curve.materials.append(material)
    return o


# ----------------------------------------------------------- projection ----
def to_px(world_pt):
    scn = bpy.context.scene
    co = world_to_camera_view(scn, scn.camera, Vector(world_pt))
    return (co.x * W, (1 - co.y) * H)


def bbox_px(*objs):
    """Screen-space bounding rect (x0, y0, x1, y1) of the objects' evaluated geometry."""
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    xs, ys = [], []
    for o in objs:
        ev = o.evaluated_get(dg)
        try:
            me = ev.to_mesh()
        except RuntimeError:
            me = None
        if me is not None and len(me.vertices):
            for v in me.vertices:
                x, y = to_px(ev.matrix_world @ v.co)
                xs.append(x)
                ys.append(y)
            ev.to_mesh_clear()
        else:
            for c in o.bound_box:
                x, y = to_px(o.matrix_world @ Vector(c))
                xs.append(x)
                ys.append(y)
    clamp = lambda v, hi: max(0, min(hi, v))  # noqa: E731
    return [round(clamp(min(xs), W)), round(clamp(min(ys), H)), round(clamp(max(xs), W)),
            round(clamp(max(ys), H))]


def render(room, data):
    os.makedirs(OUT, exist_ok=True)
    scn = bpy.context.scene
    scn.render.filepath = os.path.join(OUT, f"{room}.png")
    bpy.ops.render.render(write_still=True)
    with open(os.path.join(OUT, f"{room}.json"), "w") as f:
        json.dump(data, f, indent=1)
    print("[toon] rendered", room)
