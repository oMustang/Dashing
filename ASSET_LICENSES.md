# Asset provenance

Dashing 0.2 uses the two owner-supplied packs below. Repository is private. Reference screenshots are not game assets and are not redistributed.

| Files | Author and source | Terms published by author | Changes |
| --- | --- | --- | --- |
| assets/game/arms_runtime.glb; assets/game/gloves.png; assets/source/drillimpact/* | Drillimpact — https://drillimpact.itch.io/psx-first-person-arms-free | CC0 | New rig retained; unused runtime animation clips removed; two grab poses retained; runtime procedural grip placement; glove PNG optimized without changing visible RGB colors. Original Blender and skin texture retained as source. |
| assets/game/rifle.glb; assets/game/pistol.glb; assets/source/codecola/* | CodeCola — https://codecola.itch.io/psx-retro-style-gun-kit | Author permits use in projects, requires author credit, prohibits reselling the assets. Not CC0. | Original FBX meshes and PNGs retained as source; missing PSD references replaced with included diffuse PNGs; glTF runtime export; source animation tracks not used. |
| assets/game/surfaces/*; tools/generate_surfaces.py; knife geometry in scripts/client/view_model.gd | Original Dashing prototype work, AI-assisted | No third-party art used | Procedural diffuse textures, primitive environment geometry, and simple knife mesh. |

Required weapon credit: **Weapon models by CodeCola.** Additional credit: **First-person arms by Drillimpact.**

Neither uploaded ZIP includes a separate license text file. Published source-page terms were inspected November 5, 2026. Keep credits and source links in distributions. Confirm any broader public raw-asset redistribution questions with CodeCola before making source assets public. Do not apply a blanket code license to third-party assets.

Raw source files live beneath assets/source with a .gdignore, so Godot does not require Blender or FBX tooling to run the game. The original ZIPs remain attached to the project conversation. Runtime GLBs embed their diffuse images; Godot may unpack image PNGs during import. gloves.png supplies the arms' override material. To edit the Blender source, relink its texture to arms_01.png or to the runtime glove texture as desired.
