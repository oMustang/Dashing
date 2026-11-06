# Retro Weapon Pack

All four weapon sets are available under `assets/game/retro`: rifle, pistol, SMG and shotgun. Each GLB includes matching hands, supplied albedo textures and coordinated animations. The `*_clips.json` files list each exported clip and its original source actions. This includes aiming, locomotion, interaction and pose clips where supplied, plus the shotgun's separate reload start/step/end clips.

The live game still equips rifle in slot 1 and pistol in slot 2; slots 3–4 remain empty. Importing SMG/shotgun does not assign new gameplay stats or change movement. Rifle/pistol damage, cadence, ammo and reload duration are unchanged. Reload animation is synchronized to the inventory timer.

## Effects and accessories

| Included asset | Imported location | Status |
| --- | --- | --- |
| MuzzleFlash.png | `assets/game/retro/pack/FX/Textures/` | Supplied texture; no authored Godot flash system |
| LowRes_Noise.png | Same folder | Supplied noise texture |
| ParticleBasePlane, Smoke_Mesh, Wallhit_Debris | `assets/game/retro/extras/*.glb` | Imported geometry; debris is not a bullet-hole decal |
| 9mm / 5.56mm bullets, shells, projectiles; buckshot projectile/shell | `assets/game/retro/extras/projectiles.glb` | Separate mesh nodes for use in effects |
| Rifle, pistol and SMG spare magazines | `assets/game/retro/extras/*_additionalmeshes.glb` | Separate empty/one-round/full mesh nodes; alternative meshes overlap until selected/hidden |
| Four weapon silhouettes and all albedos | `assets/game/retro/pack/` | Original PNGs, unchanged |

There is no dedicated tracer texture/system, bullet-hole decal, finished impact particle system, sound library or Godot effect scene in the supplied ZIP. The pack provides building blocks for muzzle flashes, smoke, shell ejection and impact debris. These are imported resources, not effects activated in the live game.

## Editable source and exporting

`assets/source/retro/*_viewmodel.blend` contains the four original coordinated animation rigs, constraints, complete action libraries and packed supplied textures. `assets/source/retro/pack/` includes the base arms rig, standalone weapon Blender files, projectile Blender file and the accessory/FX FBXs. Source files are excluded from Godot import; running the game does not require Blender.

The original ZIP also supplies large duplicate per-animation FBXs and `.blend1` backups. Their editable animation content is retained in the Blender action libraries; the redundant interchange copies/backups are not duplicated in Git. Retain the supplied ZIP as the original distribution.

Use Blender 4.1 or newer:

```
blender --background --disable-autoexec --python tools/export_retro_weapons.py
blender --background --disable-autoexec --python tools/verify_retro_exports.py
blender --background --disable-autoexec --python tools/export_retro_extras.py
```

To prepare sources again from an extracted original archive, run `tools/prepare_retro_pack.py -- --source /path/to/Assets/RetroWeaponsPack` through Blender first. It relinks original textures and saves compressed, texture-packed editable files. The export tools accept `-- --project /path/to/Dashing`.

The weapon exporter samples hand IK, fingers, mechanical bones and armature-object movement together. Movement is folded into the root-bone transforms because Blender's NLA glTF export omits animated armature-object channels. Each sample starts from the authored base pose so sparse actions and reload constraint influence do not leak into another clip. Original skin influences are retained. The verifier compares exported bone positions with source samples at the start/middle/end of every clip, with a 0.5mm tolerance. Temporary `*_reference.json` files are generated at project root for verification and are not shipped.

## Reusing the previous arms

The previous Drillimpact arms can be retargeted. Their bone names, rest orientations, proportions and palm/finger hierarchy differ from this pack. Copying animation names is insufficient: either transfer the old mesh onto this pack's skeleton and repaint skin weights, or map rest-pose rotations and solve the old arms to the weapon's authored hand targets. Finger poses and magazine/trigger contact require per-weapon cleanup. This import retains the matching pack arms; it does not silently replace them with a partial retarget.

## Owner review

Playtest rifle/pistol draw, repeated fire, full reload, and switching during reload. Review the imported SMG/shotgun scenes through Godot's AnimationPlayer. Verify hand contact, finger curl, framing/FOV and shotgun reload segments visually. Source/export parity does not certify the original artist's grip quality or Windows presentation.
