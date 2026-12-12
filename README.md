# EMPIRES: WORLD GAME

Android-first historical 3D open-world and empire-simulation game. The current development chapter is the **Maratha Empire**, beginning with a historically grounded Raigad Fort vertical slice around Chhatrapati Shivaji Maharaj's coronation in 1674 CE.

## Core vision
- The Raja remains the central player character and decision-maker.
- A continuous living world, autonomous kingdoms, meaningful political/economic/military consequences and offline world persistence remain the long-term design.
- The first small playable slice focuses on one historically grounded fort area, one spy character/NPC, a compact fort route and a reconstructed durbar/interior.
- Raja dialogue and UI are planned in **Marathi, Hindi and English**. Voice playback must use separately reviewed language lines/voices; language choice must not change historical facts.

## Current prototype status
- Godot 4 project using the mobile-compatible Compatibility renderer.
- Existing Chola/Thanjavur procedural greybox is legacy prototype content and is **not yet converted** to the Maratha setting.
- No claim of photorealistic character, finished fort, rigged animations or real-device performance until those assets are imported and tested.
- Android CI validates and exports a debug APK; a successful CI export does not prove the APK has been installed or tested on the target phone.

## First Maratha chapter — proposed baseline
- **Place:** Raigad Fort, Maharashtra.
- **Time:** around 1674 CE, the year Raigad became Shivaji Maharaj's capital and hosted his coronation.
- **Evidence-led landmarks:** Maha Darwaza, Nagarkhana Darwaja, durbar/simhasana area, Bazar Peth, Jagadishwar temple, Gangasagar tank, fort walls and bastions.
- **Evidence labels:** VERIFIED / RECONSTRUCTION / SPECULATION. Surviving remains and official descriptions guide the environment; exact room interiors, furnishings, spy routes and missing structures must be labelled as reconstruction or speculation.

## Development and asset policy
- Free-first pipeline: Godot 4, Blender, GLB/glTF, CC0 PBR materials/models/animations where suitable.
- Candidate libraries: Poly Haven, ambientCG, 3D Valley and Mixamo. Check the exact asset's licence and technical compatibility before importing.
- Target device constraints: Android 9, 4 GB RAM. Use LODs, compressed textures, mobile-friendly lighting and modest scene sizes.
- Preserve the existing GitHub project structure and any existing committees/boards. Do not merge this project with the separate EMPIRES Trading AI repository.

Open this folder in Godot 4. Main scene remains `Palace_Test.tscn` until the Maratha scene replacement is built and validated.
