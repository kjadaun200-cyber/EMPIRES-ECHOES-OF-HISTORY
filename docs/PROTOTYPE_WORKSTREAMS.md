# Maratha Empire — First Playable Slice

Small, quality-first milestone. Do not expand the whole empire map yet.

## Project separation and existing teams
- This repository is **EMPIRES World Game** only.
- **EMPIRES Trading AI** remains a separate repository and is not part of this game.
- Preserve the user's two existing committees/boards and their assignments. Do not rename, delete, recreate or merge them.
- The repository view currently exposes one branch (main), no GitHub issues, and no committee names in tracked files. The GitHub Projects/committee board itself was not visible through this repository view, so its membership has not been altered.

## Four work areas inside the existing organisation
These are work areas, not newly created committees or claims of hired human staff:
1. **History & site research:** ASI, UNESCO, Government of Maharashtra, inscriptions, excavation/conservation records. Tag VERIFIED / RECONSTRUCTION / SPECULATION.
2. **Character & animation:** one realistic Maratha-era spy character/NPC, period-informed clothes, rigged skeleton, idle/walk/run/crouch; use GLB/glTF and mobile LOD.
3. **Fort & environment art:** one compact Raigad approach/courtyard/bazaar/durbar slice, PBR stone/ground/wood/cloth, fort terrain, one small interior.
4. **Gameplay, language & QA:** Raja remains the core player character; Raja dialogue/UI plan supports Marathi, Hindi and English. Preserve landscape touch movement and camera orbit. Validate collisions, UI, frame pacing, memory, import, Android export and actual device install separately.

## Historical baseline — Raigad, c.1674 CE

- **VERIFIED:** Raigad was renovated by Chhatrapati Shivaji Maharaj and made the Maratha capital in 1674 CE. The coronation was held there on 6 June 1674. Sources: Government of India PIB and Raigad District administration.
- **VERIFIED:** The fort's documented landmarks include Maha Darwaza, Nagarkhana Darwaja, the durbar/simhasana area, Bazar Peth, Jagadishwar temple, Gangasagar lake/tank and Hirakani Buruj.
- **VERIFIED:** ASI conservation/excavation reporting identifies residential and administrative wadas and work on Maha Darwaza, Simhasana, Nagarkhana, Jagadishwar temple, Bazar Peth, water-tank walls, Palki/Meena Darwaza and Ashtapradhanwada.
- **RECONSTRUCTION:** A compact walkable durbar or wada interior can be interpreted from the documented remains, period construction methods and comparable Maratha-era evidence.
- **SPECULATION:** Exact room-by-room palace layouts, missing elevations, furniture, private chambers, spy passages, exact clothing details without a direct source, and the exact original throne appearance. The present-day throne is described as a replica; do not model the replica as certain original evidence.

## Free-first asset pipeline (check every downloaded asset)

- **Poly Haven:** CC0 HDRIs, PBR textures and models; strong candidate for realistic stone, rock, ground, timber and lighting materials.
- **ambientCG:** CC0 PBR materials, models and HDRIs; suitable for ground/stone/wall/wood maps.
- **3D Valley:** CC0 game models, textures, HDRIs and animations in GLB/FBX formats. Select realistic items only; many library assets are stylised. Do not scrape/copy the library itself.
- **Mixamo:** free with an Adobe ID; Adobe says characters/animations can be used royalty-free in video games. Use for humanoid rigging and walk/run clips; check current terms before release.
- **Blender:** create/edit the period-specific clothing, props, mesh cleanup, retargeting and GLB export.
- Do not accept an asset only because it is free: check licence, provenance, mesh/rig quality, texture size, scale, mobile performance and historical fit. Keep an asset register with source URL, licence, creator and imported filename.

## Outdoor reference photography and art direction

- Keep the natural Raigad skyline, Sahyadri ridges, valley depth, monsoon cloud and forest canopy visually grounded in real-world references.
- Do **not** copy Google Maps/Google Earth tiles, satellite screenshots or Street View photos into the game, and do not derive game terrain meshes from those materials. Google's published terms prohibit exporting/storing Maps content outside its services and creating terrain/models from it. Use Maps only within its permitted map experience; use separately licensed photographs and independently created game terrain for the game.
- Candidate reference photograph: “Heaven's view from Raigad Fort” by Rajalakshendra, CC BY-SA 4.0 (clouds over surrounding mountains): https://commons.wikimedia.org/wiki/File:Heaven%27s_view_from_Raigad_Fort.jpg
- Candidate reference photograph: “View from Raigad fort” by Mrunal45, CC BY-SA 4.0: https://commons.wikimedia.org/wiki/File:View_from_Raigad_fort.jpg
- These are **reference candidates only**. Before importing any photo as a game texture/background, record author, exact licence, source URL, required attribution and any ShareAlike obligations in an asset register. No photograph has been imported into the APK by this commit.
- Keep the environment natural and weather-rich; polish the fort/palace surfaces and presentation without turning the outdoor landscape into a modern city or making the fort look like a ruin-only attraction. Interior reconstruction should look maintained and playable while retaining period-appropriate materials.

## Mobile traversal controls

- Left virtual joystick: move in four directions.
- Right-side touch drag: rotate the third-person camera.
- RUN: hold/toggle faster movement; HIDE: low-profile stealth state; TAKE: contextual interaction.
- JUMP: short jump when grounded.
- CLIMB appears only near the marked cliff face. Tap CLIMB to latch on; move the left joystick UP to climb and LEFT/RIGHT to traverse; tap LET GO to release.
- The current climbing route is a **prototype interaction blockout**, not a finished hand-animated climbing system. The spy's arms have a placeholder climbing pose; replace it with a properly rigged character and hand/foot IK before calling it production-ready.
- Free-Fire-inspired ergonomics means familiar mobile placement and touch response, not copying its copyrighted UI/art. Keep controls adjustable and test one-handed/two-handed layouts on the target Android phone.

## Acceptance gates for this milestone

- One believable Maratha-era spy character/NPC with a working rig and idle/walk/run clips; not procedural capsule limbs.
- A compact Raigad outdoor slice with terrain, Maha Darwaza/fort-wall language and a small bazaar/courtyard route.
- One durbar/wada interior clearly labelled as reconstruction where the exact plan is unknown.
- Raja dialogue data supports Marathi, Hindi and English; audio voice lines are not claimed complete until all three are recorded or generated, reviewed and integrated.
- Landscape camera orbit and touch movement work; no missing textures, broken animations, parser errors or collision holes.
- Android CI export succeeds. Vivo Android 9 performance remains UNTESTED until installed and checked on the actual phone.

## Historical references
- UNESCO, Maratha Military Landscapes: https://whc.unesco.org/en/list/1739
- Government of India PIB, Raigad Fort conservation/excavation and ASI work (19 Dec 2024): https://www.pib.gov.in/Pressreleaseshare.aspx?PRID=2086005&lang=2&reg=48
- Raigad District Government, Forts in Raigad: https://raigad.gov.in/en/tourist-place/forts-in-raigad/
- Government of India PIB, Raigad history and Shivaji's coronation: https://www.pib.gov.in/FeaturesDeatils.aspx?ModuleId=2&NoteId=153371&lang=1&reg=3

## Asset references
- Poly Haven CC0 licence: https://polyhaven.com/license
- ambientCG CC0 licence: https://docs.ambientcg.com/license/
- 3D Valley CC0 asset library: https://3dvalley.com/library
- Adobe Mixamo FAQ: https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html

## Out of scope for this first slice
Trading algorithms, market data, the full Maharashtra map, multiplayer, a complete open world, and a fully modelled entire fort. Those remain later phases.
