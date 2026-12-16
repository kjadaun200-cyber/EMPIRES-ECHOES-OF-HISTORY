"""Optimize the rigged CC0 human GLB for Android while preserving its skeleton and clips."""
import bpy
import json
import pathlib
import sys


def arguments():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    values = {}
    for index in range(0, len(argv), 2):
        values[argv[index]] = argv[index + 1]
    return pathlib.Path(values["--input"]), pathlib.Path(values["--output"])


def triangle_count(objects):
    return sum(sum(max(1, len(poly.vertices) - 2) for poly in obj.data.polygons) for obj in objects if obj.type == "MESH")


def main():
    input_file, output_file = arguments()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(input_file))

    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    armatures = [obj for obj in bpy.context.scene.objects if obj.type == "ARMATURE"]
    if not meshes or not armatures:
        raise RuntimeError(f"Expected skinned human mesh and armature; meshes={len(meshes)}, armatures={len(armatures)}")
    if not any(mod.type == "ARMATURE" for obj in meshes for mod in obj.modifiers):
        raise RuntimeError("Human mesh has no armature skinning modifier")

    actions = list(bpy.data.actions)
    action_names = [action.name for action in actions]
    if not actions:
        raise RuntimeError("Rigged human GLB contains no animation actions")

    source_triangles = triangle_count(meshes)
    ratio = min(1.0, 50000.0 / max(1, source_triangles))
    for obj in meshes:
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        modifier = obj.modifiers.new(name="EMPIRES mobile character decimation", type="DECIMATE")
        modifier.decimate_type = "COLLAPSE"
        modifier.ratio = ratio
        modifier.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        obj.select_set(False)

    # Downscale oversized source textures to 1K; retain PBR image channels.
    texture_sizes = []
    for image in bpy.data.images:
        if image.type == "FILE" or image.packed_file:
            width, height = image.size
            texture_sizes.append([image.name, width, height])
            if max(width, height) > 1024:
                scale = 1024.0 / max(width, height)
                image.scale(max(1, int(width * scale)), max(1, int(height * scale)))
            try:
                image.pack()
            except RuntimeError:
                pass

    optimized_triangles = triangle_count(meshes)
    if optimized_triangles > 60000:
        raise RuntimeError(f"Optimized human exceeds 60K triangles: {optimized_triangles}")

    output_file.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in meshes + armatures:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = armatures[0]
    bpy.ops.export_scene.gltf(
        filepath=str(output_file),
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_animations=True,
        export_skins=True,
        export_nla_strips=True,
        export_image_format="JPEG",
        export_image_quality=82,
        export_materials="EXPORT",
    )

    manifest = {
        "asset": "Man Base Mesh — rigged Walk/Run variant",
        "source": "https://grab3d.com/models/characters/man-base-character/",
        "license": "CC0 1.0",
        "source_triangles": source_triangles,
        "optimized_triangles": optimized_triangles,
        "decimate_ratio": ratio,
        "source_actions": action_names,
        "armatures": [obj.name for obj in armatures],
        "source_texture_dimensions": texture_sizes,
        "runtime_texture_max_dimension": 1024,
        "runtime_file": output_file.name,
        "runtime_bytes": output_file.stat().st_size,
        "note": "Base character uses neutral modern clothing; historically accurate Maratha costume is not yet complete."
    }
    output_file.with_suffix(".json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("HUMAN_ASSET_OPTIMIZATION_PASSED: " + json.dumps(manifest, sort_keys=True))


if __name__ == "__main__":
    main()
