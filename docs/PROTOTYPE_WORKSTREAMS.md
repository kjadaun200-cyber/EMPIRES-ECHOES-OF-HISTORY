# Prototype Workstreams — Spy + Thanjavur Palace

This is a small, quality-first vertical slice. Do not expand the whole empire map yet.

## Four specialist workstreams (AI-assisted roles, not hired human staff)

1. **Historical research & provenance:** verify scene elements against ASI, UNESCO, IGNCA, inscriptions and government sources. Tag each as VERIFIED / RECONSTRUCTION / SPECULATION. Never present the surviving later Thanjavur Palace as Rajaraja I's 11th-century palace.
2. **Character art & animation:** replace capsule placeholder with one South Indian male spy silhouette for c.1009–1010 CE; realistic proportions, period-informed wrapped lower garment and upper cloth, hair/headwear only where evidence supports it, rigged skeleton, idle/walk/run/crouch. Import GLB/glTF. Keep mobile LOD and compressed textures for Android 9 / 4 GB RAM.
3. **Environment art & lighting:** one compact courtyard and one interior hall/room only. Use documented Chola-period stonework and architecture. Do not copy later Nayak/Maratha frescoes into an 11th-century scene as if contemporary. Use PBR stone/wood/cloth/ground and mobile-friendly lighting.
4. **Gameplay engineering & QA:** landscape touch controls, third-person camera, movement, crouch/disguise and one complete objective. Check collision, camera clipping, UI, frame pacing, memory, APK export and install. Each change: headless Godot validation -> Android export -> logs/artifact inspection -> device test.

## Historical baseline

- **VERIFIED:** Rajaraja I's Brihadisvara (Rajesvara/Peruvudaiyar) temple at Thanjavur dates to the early 11th century and was consecrated around 1009–1010 CE. Inscriptions, granite construction, Dravida form, enclosure and gateways are strong visual evidence.
- **VERIFIED:** Government descriptions place the surviving Thanjavur Palace complex's walls in the 14th century and associate its construction with Nayaks and Marathas. It is not a preserved interior of Rajaraja I's palace.
- **RECONSTRUCTION:** An 11th-century royal administrative compound can be interpreted from contemporary Chola evidence, inscriptions, sculpture, temple/court context and comparative South Indian architecture.
- **SPECULATION:** Exact palace room plans, private chambers, furniture placement, spy routes, guard uniforms and many interior finishes without a primary source.

## Free asset pipeline to evaluate (check and preserve each item's own licence)

- **Poly Haven:** realistic PBR textures, HDRIs and props; CC0. Useful for stone, wood and lighting, not a period-correct character source.
- **ambientCG:** realistic PBR materials and HDRIs; CC0.
- **3D Valley library:** lists CC0 models, textures, HDRIs and animations; preserve each downloaded item's source/license record.
- **Mixamo:** rigging/animation tests and humanoid clips; free with Adobe account, but do not redistribute Mixamo assets as a standalone pack.
- **Quaternius / KayKit / Kenney:** useful for rig/animation pipeline tests, but much of the art is stylised/low-poly, not final realistic art.
- **Sketchfab / marketplaces:** only use individual models with licences that permit intended game use; reject NC, ND or unclear licences.

## Acceptance gates

- One imported rigged spy model with working idle, walk and run clips (not procedural capsule limbs).
- One detailed courtyard exterior and one believable interior with PBR materials.
- Camera orbit and movement work in landscape touch mode.
- No missing textures, broken animations, collision holes or parser errors.
- Android build succeeds. Vivo Android 9 performance stays **UNTESTED** until the user installs and tests it.

## Out of scope for this pass

Trading algorithms, stock-market data pipelines, multiplayer, a large open world, ten NPC factions and photorealistic reconstruction of an entire palace. Keep trading-model work in the separate EMPIRES Trading AI project.
