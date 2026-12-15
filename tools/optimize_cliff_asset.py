"""Optimize the downloaded Mountainside glTF to a mobile GLB using Blender."""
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


def main():
    input_file, output_file = arguments()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(input_file))
    mesh_objects = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not mesh_objects:
        raise RuntimeError("Poly Haven glTF imported without mesh objects")

    source_triangles = sum(sum(max(1, len(poly.vertices) - 2) for poly in obj.data.polygons) for obj in mesh_objects)
    # Keep a single hero cliff below the mobile target; retain UVs/materials.
    ratio = min(1.0, 55000.0 / max(1, source_triangles))
    for obj in mesh_objects:
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        modifier = obj.modifiers.new(name="EMPIRES mobile decimation", type="DECIMATE")
        modifier.decimate_type = "COLLAPSE"
        modifier.ratio = ratio
        modifier.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        obj.select_set(False)

    optimized_triangles = sum(sum(max(1, len(poly.vertices) - 2) for poly in obj.data.polygons) for obj in mesh_objects)
    if optimized_triangles > 65000:
        raise RuntimeError(f"Optimized cliff exceeds 65K triangles: {optimized_triangles}")

    output_file.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in mesh_objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = mesh_objects[0]
    bpy.ops.export_scene.gltf(
        filepath=str(output_file),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_image_format="JPEG",
        export_image_quality=82,
        export_materials="EXPORT",
    )

    manifest = {
        "asset": "Mountainside",
        "source": "https://polyhaven.com/a/mountainside",
        "creator": "Dario Barresi (photography), Rico Cilliers (processing)",
        "license": "CC0 1.0",
        "source_resolution": "1K",
        "source_triangles": source_triangles,
        "optimized_triangles": optimized_triangles,
        "decimate_ratio": ratio,
        "runtime_file": output_file.name,
        "runtime_bytes": output_file.stat().st_size,
    }
    output_file.with_suffix(".json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print("CLIFF_OPTIMIZATION_PASSED: " + json.dumps(manifest, sort_keys=True))


if __name__ == "__main__":
    main()
