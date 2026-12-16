# EMPIRES visual quality gate — no APK release yet

A new APK must not be exported or uploaded until the following release blockers are satisfied. CI may continue running source, import, rendering, gameplay and regression tests, but it must not publish an APK.

## Required release blockers

### 1. Player and guards
- Replace procedural capsule/primitive characters with genuine rigged, skinned human GLB models.
- Use believable Maratha-era clothing, footwear, headwear and equipment; avoid generic modern-looking silhouettes.
- Include working humanoid skeleton/skin weights and animation clips for idle, walk, run, turn, jump, climb, crouch/hide and relevant guard actions.
- All characters must have correct scale, ground contact, collision capsules and animation transitions.
- Verify asset licences and mobile performance.

### 2. Raigad environment
- Replace the obvious beige box/blockout walls, trees and props with a coherent modular fort asset kit: basalt masonry, gate jambs/arch, parapets, bastions, courtyard paving, timber details and researched landmark silhouettes.
- Use PBR albedo/normal/roughness maps, restrained material variation and baked/low-cost lighting.
- Integrate optimized cliff and terrain meshes with LODs and simple separate collision proxies.
- Preserve a traversable Maha Darwaza, continuous ground beyond the gate and safe climb/landing routes.
- Distinguish historically verified features from reconstruction/speculation.

### 3. Camera, controls and lighting
- Player can freely look from ground to sky without camera clipping through the world.
- Third-person camera collision, sensitivity and pitch limits work on touch devices.
- Joystick and action buttons respond reliably and do not overlap key view areas.
- Lighting exposes stone detail without blown-out highlights or excessive hard shadows.

### 4. QA and device acceptance
- Godot import and Compatibility renderer startup have no script/resource errors.
- Regression tests cover camera sky-look, joystick, jump, gate traversal, ground recovery and full climb/landing.
- No unintended collisions from decorative meshes.
- Install and test on the target Android 9 / 4 GB Vivo 1902 device: touch controls, visual inspection, sustained frame pacing, memory and thermal behaviour.
- Record actual screenshots/video and measured results; CI-only tests are not a substitute.

## Release rule

APK export and upload remain disabled in the Android workflow. Re-enable only after all blockers above are checked and the user explicitly approves a release build. Do not describe a procedural blockout or primitive character as photorealistic/realistic.
