# Raigad 2.5D Visual Slice

## Direction
Build the first playable chapter as a **3D world presented with a cinematic 2.5D camera**. This is not a flat 2D conversion. Characters, fort structures, cliffs, vegetation and terrain remain 3D; camera framing and layered distant ridges provide readable depth and a controlled mobile presentation.

## Current implementation in this pass
- Added three depth-separated, low-poly Sahyadri-inspired mountain ridge layers behind the fort.
- Changed the follow camera to a slightly elevated, narrower-FOV third-person frame for stronger depth and character readability.
- Kept the current 3D player movement, mobile joystick, camera drag, and contextual climb control.
- Kept the ridge geometry procedural and lightweight; it is an artistic background silhouette, not surveyed Raigad terrain.

## Visual target
1. Foreground: playable stone paths, fort walls, vegetation, cliff faces and character.
2. Midground: layered forested ridges and ravines with atmospheric separation.
3. Background: pale Sahyadri silhouettes fading into sky haze.
4. Camera: elevated over-the-shoulder / three-quarter view; retain controlled camera drag for mobile.
5. Lighting: warm late-afternoon sunlight, soft ambient fill, restrained fog and readable shadows.

## Quality and device budget
- Target: Android 9, 4 GB RAM class device.
- Prefer 1K/2K textures, ETC2/ASTC import compression, LODs and a small number of shadow-casting lights.
- Keep distant ridges as low-poly static meshes; avoid high-poly terrain and expensive real-time effects.
- Test on the target phone before increasing foliage density, shadow quality, or texture sizes.

## Still required before calling this a finished 2.5D slice
- Replace capsule spy/guards with licensed rigged character models and reviewed animations.
- Replace greybox fort blocks with modular, historically referenced stone architecture.
- Import licensed PBR rock/soil/vegetation materials and tune them against Raigad photo references.
- Build playable sloped paths and a real cliff mesh with collision, ledges and reliable climb transitions.
- Validate camera framing, touch controls, collision and frame rate on the Vivo Android 9 target.
- Capture gameplay footage and inspect screenshots before claiming visual quality is complete.

## Historical / asset labelling
- Verified: use official Raigad references for documented surviving features.
- Reconstruction: missing fort architecture and environmental details inferred from evidence.
- Speculation: fictional spy route, dispatch objective and gameplay-only spaces.
- Generic CC0 mountain/rock materials must not be described as exact Raigad geology.
