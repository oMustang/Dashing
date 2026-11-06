# Retro Weapon Pack integration

Current loadout: 1 rifle, 2 pistol, 3–4 empty. The supplied pack has no knife. Rifle/pistol damage, fire intervals, ammo counts and reload durations are unchanged. No movement changes.

Runtime files are self-contained `assets/game/retro/rifle.glb` and `pistol.glb`. Each has matching arms and gun geometry, embedded supplied albedo textures, and baked `idle`, `draw`, `fire`, `reload`, `walk` and `run` clips. Runtime currently plays idle/draw/fire/reload. Walk/run are available for later tuning; no new camera bob is applied. Reload progress is synchronized to the existing inventory timer, including cancellation on switching. Shooting restarts the authored fire clip each shot.

Open `assets/source/retro/rifle_viewmodel.blend` or `pistol_viewmodel.blend` in Blender 4.1 or newer to tweak the original rig and actions. Textures are packed. The export script `tools/export_retro_weapons.py` bakes both rigs together so constraint-driven hands follow the magazine and weapon parts. Set its input/output options to your folders; a source edit needs re-exporting before it appears in Godot. Do not export the scene camera as the game camera.

The original ZIP also includes shotgun and SMG sets. Those are not added to the four-slot loadout or copied into this focused rifle/pistol integration; retain the original ZIP for future additions.

Owner playtest: check both weapons in your chosen FOV; switch during reload; empty/reload each magazine; hold automatic rifle fire; click pistol fire; confirm empty slots cannot attack. Check hand alignment, view framing and magazine motion. Visual feel remains for owner review.
