# Art direction — modern mid-poly 3D

## Visual promise

Build a contemporary, believable Indian school-life world with stylized realism. The target is **modern, art-directed mid-poly**: deliberate form, readable proportion and surface definition while remaining efficient for WebGL 2. This is not primitive low-poly. Do not use placeholder cubes, noisy flat-shaded geometry or painted-on details as final art.

## Shape language

- Confident architectural masses, human silhouettes, furniture profiles and road/curb geometry with believable thickness.
- Controlled bevels on edges that catch light; bevel width must make sense at real scale.
- Smooth shading on curved forms and controlled normals on hard surfaces; flat shading only when intentional.
- Clean topology around character joints, door openings, seat edges and interaction-critical geometry.
- Remove hidden, duplicate and internal geometry. Avoid details too small to survive gameplay distance.
- Repeated architecture and props share module dimensions, naming and material logic.

## Shared palette

| Role | Starting colour | Use |
|---|---|---|
| Deep pine | #314F49 | School accents, signs and selected metalwork |
| Warm ivory | #E9E0D0 | Walls and neutral UI surfaces |
| Terracotta | #B96850 | Boundary/gate accents and selected props |
| Sandstone | #C9B99B | Floors, dusty paths and masonry |
| Graphite | #333B3A | Frames, railings and road hardware |
| Leaf green | #66816A | Trees and planted campus areas |
| Sky grey-blue | #AEBFC0 | Distant atmosphere and cool balance |

## Materials and lighting

- Use a restrained shared PBR material library with consistent roughness by material family.
- Painted plaster, concrete and asphalt are high-roughness and non-metallic.
- Powder-coated metal uses moderate/high roughness; metallic response only where justified.
- Skin, cloth and hair need distinct roughness response; avoid a single glossy material.
- Prefer baked/inexpensive static lighting. Limit dynamic shadow casters to high-value objects.
- Avoid heavy screen-space effects, bloom and post-processing as a substitute for good modelling.

## Character direction

- Stylized-realistic human proportions; simplified but readable facial planes.
- Faces, hair silhouette and uniform read at the intended third-person camera distance.
- Share uniform components where continuity allows; distinguish named students using approved features, not random saturated colour accents.
- Do not invent final character appearance or biography without approved reference.

## Initial geometry and texture budgets

| Asset | Triangles (starting target) |
|---|---:|
| Rahul/player | 8k–12k |
| Named classmate | 5k–9k each |
| Background student | 2k–5k |
| Reusable furniture | 300–3k |
| Small prop | 100–1.5k |
| Visible environment | 80k–150k initial scene target |

Hero character textures and environment atlases start at 1K. Use 2K only where a close-up justifies the memory cost. Small props can start at 256–512 px. These are profiling targets, not quotas: never decimate an asset until its silhouette or shading becomes poor. Profile draw calls, material count, transparency, texture memory, shadows and animation cost too.

## Blender-to-Godot contract

- 1 Blender unit = 1 metre.
- Apply transforms before final GLB export unless rig/animation constraints require a documented exception.
- Use predictable origins for hinges, wheels, gates and fans.
- Separate render mesh from simple collision geometry.
- Name collections, objects, materials and animation actions consistently.
- Export only required objects. Validate scale, orientation, hierarchy, materials, normals and clips in Godot under game lighting.
- Never overwrite original RDS .blend files or GLBs.

## Asset acceptance checklist

- [ ] Silhouette and proportions read at gameplay camera distance.
- [ ] No unintended internal, duplicate, non-manifold or intersecting geometry.
- [ ] Normals, smoothing and bevels are controlled.
- [ ] UVs have suitable density, padding and no obvious distortion.
- [ ] Materials follow the shared palette and roughness logic.
- [ ] Collision is simpler than render geometry and does not snag the player.
- [ ] GLB imports at correct scale/orientation in Godot.
- [ ] No visible shading, material, rig or clipping defect in key views.
- [ ] Asset is stored inside the standalone spin-off repository.

**Quality gate:** lower triangle count is not automatically better. Optimize only after a representative scene/device profile identifies a real cost, and preserve silhouette, interaction readability and gameplay feel.