# Asset Credits and Provenance

Third-party assets must be recorded before they are merged into the game.

| Asset / file | Creator | Source URL | License | Source resolution | Runtime resolution | Triangles | Modifications |
|---|---|---|---|---|---|---:|---|
| Mountainside (assets/raigad/mountainside_mobile.glb, generated during CI) | Dario Barresi (photography), Rico Cilliers (processing) | https://polyhaven.com/a/mountainside | CC0 1.0 | 1K glTF; source page reports 288K tris | 1K PBR textures embedded in GLB | CI-generated manifest records exact optimized count; hard limit 65K | Blender Decimate modifier; mobile GLB export; source and optimized manifest retained in CI workspace |

## Reproducible integration

- tools/fetch_polyhaven_cliff.py downloads the official Poly Haven 1K glTF and included files from its public API, verifying published MD5 checksums.
- tools/optimize_cliff_asset.py imports the model in Blender, decimates it to a maximum target of 55K triangles (65K hard acceptance limit), and exports a GLB with its PBR textures.
- .github/workflows/android-apk.yml runs this pipeline before Godot resource import. The resulting GLB is packaged into the Android APK; it is generated in CI rather than checked into Git.
- The optimized triangle count and output size are written to assets/raigad/mountainside_mobile.json in the CI workspace and printed in the workflow log.

## Rules

- Keep the source download and its checksum evidence in the CI asset-intake workspace.
- Prefer CC0. For other licenses, record attribution and redistribution requirements exactly.
- Decorative stones and surface details must not create collision bodies.
- Never claim a generic natural-rock scan is an authentic historical Raigad object.
