# EMPIRES: ECHOES OF HISTORY

Android-first historical stealth and empire-simulation game. The active first chapter is the **Maratha Empire**, set around Raigad Fort in 1674 CE.

## Player and chapter direction
- The player controls a young Maratha spy/infiltrator, not Shivaji Maharaj or the Raja.
- Core first-slice actions: explore, move, rotate the camera, jump, climb, hide, run, change disguise, avoid guards, find a sealed dispatch and escape.
- Dialogue and interface are planned in **Marathi, Hindi and English**. Historical facts must remain consistent across languages.
- The wider long-term vision includes living worlds, autonomous kingdoms, politics, economy, diplomacy, armies, naval systems and offline persistence. These are not yet implemented.

## Current prototype — honest status
- Engine: Godot 4.3, GDScript, Android Compatibility renderer.
- Current scene: `Palace_Test.tscn`, with the gameplay script in `palace_test.gd`.
- The current Raigad-inspired environment is a **procedural blockout/reconstruction study**: courtyard, walls, gate, durbar platform, records chamber, water tank, cliff route and basic set dressing.
- The current character uses a 13-bone skeleton foundation with bone-attached procedural body segments. It is **not yet a production skinned/weighted character model** and does not have final motion-capture-quality animation.
- The fort is **not photorealistic or historically survey-accurate yet**. Replace placeholder geometry with researched modular stone/wood architecture, terrain and licensed 3D assets in later passes.
- Some landmarks and room layouts are evidence-led reconstructions; label content as **VERIFIED / RECONSTRUCTION / SPECULATION** rather than presenting uncertain details as fact.
- CI validates project import, graphical startup, gameplay/scene checks, joystick movement, jump, climb traversal, camera look range and rig-foundation checks. **APK export/upload is intentionally disabled** until the realistic-character and fort quality gate in `QUALITY_GATE.md` is met and explicitly approved.
- CI success does **not** prove installation, touch behaviour, frame rate, thermal performance or visual quality on a physical phone. Target device for later validation: Android 9, 4 GB RAM. No new APK should be published before quality-gate approval and target-device validation. No new APK should be published before quality-gate approval and target-device validation.

## First chapter reference
- **Place:** Raigad Fort, Maharashtra.
- **Period:** around 1674 CE.
- **Landmarks to research:** Maha Darwaza, Nagarkhana Darwaja, durbar/simhasana area, Bazar Peth, Jagadishwar temple, Gangasagar tank, fort walls and bastions.
- Exact room interiors, furnishings, spy routes and missing structures must be labelled as reconstruction or speculation unless supported by reliable historical evidence.

## Development and asset policy
- Free-first pipeline: Godot 4, Blender, GLB/glTF and suitable CC0 or otherwise properly licensed PBR materials, models and animations.
- Candidate libraries include Poly Haven, ambientCG, 3D Valley and Mixamo. Verify each asset's licence, attribution requirements and technical compatibility before use.
- Keep Android 9 / 4 GB RAM in mind: use LODs, compressed textures, mobile-friendly lighting and controlled scene complexity.
- Keep this game repository separate from the EMPIRES Trading AI and EMPIRES-JARVIS projects.

Open this folder in Godot 4. The main scene remains `Palace_Test.tscn` while the Maratha chapter is developed and validated.
