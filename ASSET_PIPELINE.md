# Raigad Fort — 3D Asset Integration Plan

This document is the approved free-first asset shortlist for replacing the current procedural environment blockout. The first external asset is wired through a reproducible CI intake/optimization pipeline: Poly Haven Mountainside is downloaded at 1K, decimated with Blender, exported as GLB, then imported by Godot before tests and APK export. The local procedural cliff remains a fallback when the generated GLB is absent.

## Target hardware and budgets

- Android 9, 4 GB RAM (Vivo 1902 target).
- Godot 4.3, Compatibility renderer, GLB/glTF import.
- Prefer 1K textures for repeated environment pieces; 2K only for a close-up hero surface. Do not ship 4K/8K source maps on this device.
- Prefer one shared material per stone family, mesh instances with shared resources, baked ambient detail, and very few real-time shadow-casting lights.
- Keep collision meshes simple and separate from render meshes. Decorative stones, mortar lines and texture overlays must not create collision bodies.
- Use LODs and decimate scanned models before mobile import. Keep a high-poly source outside the runtime scene.

## Candidate assets (all source pages checked 15 Dec 2026)

| Purpose | Candidate | Source |
|---|---|---|
| Hero cliff / Sahyadri rock face | Mountainside (288K tris source; decimate and make LODs before use) | https://polyhaven.com/a/mountainside |
| Smaller rock-face modules | Rock Face 01 (20K tris source; make LODs) | https://polyhaven.com/a/rock_face_01 |
| Dark layered basalt-like surface material | Dark Rock | https://polyhaven.com/a/dark_rock |
| Weathered cliff / wall surface | Rock Face | https://polyhaven.com/a/rock_face |
| Alternative weathered stone | Rock 063 | https://ambientcg.com/view?id=Rock063 |
| Alternative cliff texture | Rock 023 | https://ambientcg.com/view?id=Rock023 |

Poly Haven states that its assets are CC0 and may be used commercially without attribution: https://polyhaven.com/license. ambientCG states that all downloadable assets are CC0 1.0, including for commercial use: https://docs.ambientcg.com/license/. Keep a copy of the applicable license/source evidence in the asset intake record.

### Import caution

The triangle counts above are the figures shown on the Poly Haven source pages, not a measured count for every downloadable format or LOD. Before choosing a file, inspect the exact GLB/glTF export in Blender or Godot, record its actual triangle count and texture dimensions, and generate a mobile LOD/collision proxy. The Mountainside source is a hero reference only until that optimization is complete. The 1K ambientCG JPG sets are the sensible first texture test; avoid downloading or packaging 4K/8K maps for the initial Android build.

## Integration order

1. **Cliff silhouette (first integration):** `tools/fetch_polyhaven_cliff.py` downloads the official CC0 1K glTF and verifies MD5; `tools/optimize_cliff_asset.py` decimates it to a 55K target / 65K hard limit and exports `assets/raigad/mountainside_mobile.glb`. CI packages this GLB into the APK. The simple existing collision proxy and climb route are retained and tested.
2. **Rock modules:** add a small set of optimized rock pieces with shared 1K PBR materials. Use deterministic transforms; avoid hundreds of unique nodes.
3. **Fort stone:** build a reusable modular basalt wall kit (straight, corner, cap, gate jamb, arch voussoir) with one or two shared materials. Keep the Maha Darwaza opening clear.
4. **Surface detail:** add normal/roughness maps at 1K, use a single atlas or shared material where practical, and pack AO/roughness/metallic channels if the import pipeline supports it.
5. **Performance pass:** check draw calls, texture memory, overdraw, collision count and frame pacing on the target phone before increasing detail.

## Required acceptance checks

- Project imports without script or resource errors.
- CI proves the external Mountainside GLB is present and contains no more than 65K triangles.
- Maha Darwaza passage remains physically open.
- Joystick, jump, climb start, full climb and upper landing remain passing.
- No decorative mesh adds unintended collision.
- Android APK exports and verifies.
- Record the asset name, creator, source URL, license, downloaded resolution, triangle count, texture dimensions and any modifications in `ASSET_CREDITS.md`.

## Historical accuracy

These assets are generic natural-rock and stone materials, not evidence of the exact historical fabric of Raigad. Use them as visual materials only. Keep the fort layout and landmark claims labelled VERIFIED / RECONSTRUCTION / SPECULATION according to evidence. Do not describe generic assets as authentic 17th-century Raigad masonry.
