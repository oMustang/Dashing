# Asset provenance

The current arms and weapons use the owner-supplied `RetroWeaponPack_V1.zip` (Retro Weapon Pack, creator contact: kuptchi). Its included Readme.pdf permits personal and commercial project use; attribution is appreciated but not required. No broader standalone raw-asset redistribution permission is inferred. Keep this private source repository private unless the creator grants permission.

- `assets/game/retro/*.glb`: matching arms and rifle/pistol, original UVs and supplied albedo images. Coordinated animation tracks baked from the supplied Blender rigs; coordinate system and centimeter scale converted for Godot. Materials use nearest filtering, roughness 1 and specular 0.
- `assets/source/retro/*_viewmodel.blend`: editable supplied rigs, actions and constraints, with supplied textures relinked and packed. Excluded from Godot import by `assets/source/.gdignore`.
- `assets/source/retro/Readme.pdf`: original pack documentation and terms.
- `assets/game/surfaces/*`, `tools/generate_surfaces.py`: existing Dashing prototype environment textures, AI-assisted. Unchanged in this replacement.

Old Drillimpact/CodeCola runtime assets and source copies have been removed from the current tree. Historical commits retain their original provenance. Reference screenshots are not redistributed game assets. Do not apply a blanket source-code license to third-party art.
