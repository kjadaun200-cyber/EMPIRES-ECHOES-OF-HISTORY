# First Playable Slice — Small Raigad 2.5D Area

## Agreed scope
Build one compact, polished, playable Raigad-inspired area first. Do not expand the map until the user has seen the APK/gameplay and approved the visual direction. The target is a real 3D scene presented with a cinematic 2.5D third-person camera, not a flat 2D scene.

## Compact first area
- A short fort approach and courtyard.
- One clear cliff section with contextual grab/climb and traverse controls.
- A small forest/garden edge with a few detailed rocks and vegetation.
- A distant layered Sahyadri ridge backdrop.
- A short route with one simple exploration objective; keep the existing game premise and committees intact.

## Visual quality ladder
1. **Blockout and camera:** lock scale, composition, visibility and mobile controls.
2. **Terrain and PBR:** replace flat greybox ground/cliff with sculpted terrain and licensed CC0 rock/soil materials. Use 1K/2K maps and mobile compression.
3. **Fort architecture:** modular stone walls, gate, steps, bastion and selected courtyard details based on documented Raigad references. Mark uncertain details as reconstruction/speculation.
4. **Characters:** replace capsule spy and guards with licensed rigged models, reviewed clothing silhouettes and walk/run/crouch/climb animation sets.
5. **Climbing:** real cliff collision, hand/foot contact animation, ledge transitions, fall/release and mobile input testing.
6. **Lighting and atmosphere:** controlled sunlight, ambient fill, fog depth and optimized shadows.
7. **Wildlife and sound:** ambient animals, birds and natural environmental sound, without crowding the small map.
8. **Device test:** install on Android 9 / 4 GB RAM target, check loading, heat, memory, controls and frame pacing before raising detail.

## Wildlife for the small slice
- Include two small ambient animal presences in the first pass: one deer-like forest animal and one monkey.
- Current procedural animal silhouettes are temporary greybox placeholders only; they are not finished realistic models or species-verified reconstructions.
- Replace them with suitable licensed rigged models and natural idle/forage/perch animations after asset licence and mobile budget checks.
- Birds may be added as distant ambience after the main scene is stable.
- Add fish only if a natural stream/river or suitable water body is actually part of the selected playable geography. The current small courtyard tank is not a reason to invent a river.
- Add snakes only if suitable for the local environment and scene context; optional, not required.

## Performance rules
- Keep the first playable area small.
- Use static low-poly distant ridge geometry, LODs, occlusion/culling where appropriate, 1K/2K PBR textures and compressed Android texture formats.
- Limit real-time shadow casters and expensive transparent foliage.
- A successful CI APK export is not the same as a real-device performance test.

## Current implementation note
The current prototype now has layered procedural ridge depth, an adjusted cinematic camera, and two procedural ambient animal placeholders. Fort geometry, character models, PBR imports and climbing animation still require production-quality replacement and visual/device review.
