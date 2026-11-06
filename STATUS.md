# Original ZIP shotgun pullout controller correction

Restored assets/source/retro/shotgun_viewmodel.blend directly from RetroWeaponPack_V1.zip's FP_Arms_Shotgun_01_Anims.blend. Inspection found that movement_DrawWeapon belongs to the Empty controller, which drives the shotgun Main bone via Child Of; the previous exporter incorrectly applied it to the gun armature object. Draw now evaluates the original controller hierarchy, retains authored arm motion and timing, and keeps the left support arm attached to Forearm/pump. Controller animation is cleared/reset per sample to avoid leaked NLA state. Existing reload corrections remain. Rebuilt shotgun.glb; no game tests or captures run, per owner preference.
# Restored pack shotgun draw

Removed the custom whole-assembly sweep. Shotgun draw again samples the original movement_DrawWeapon and arms_DrawWeapon actions at their authored timing. The only draw override keeps the left support arm at its idle grip relative to the animated Forearm/pump bone throughout. Approved reload motion remains. Rebuilt shotgun.glb only; no playtest run, per owner preference.
# Unified shotgun pullout sweep

Replaced the shotgun draw bake with a one-second, eased camera-relative sweep of the complete idle assembly: gun, both arms and fingers move together from below/right into the firing pose. Grip offsets remain fixed throughout. Reload clips retain the approved motion. Rebuilt shotgun.glb. No playtest or test suite run, per owner preference.
# Shotgun support-hand pullout and reload entry

Shotgun draw now bakes the actual left deforming bones at fixed offsets from the animated pump for every frame, including the first. Replaced ReloadStart's abrupt attachment-switch poses with a smooth path from the idle support grip to the existing ReloadStep entry pose. Shell insertion and closing animation remain as in the preceding correction. Rebuilt shotgun.glb only. No game tests or captures run, per owner preference.
# Shotgun left-hand animation bake correction

Rebuilt shotgun.glb from its Blender source. ReloadStep now explicitly disables the support-hand Forearm attachment inherited from the idle pose before applying its shell-attachment keys; the previous sparse-action reset incorrectly kept both attachments active during insertion. Draw now samples the left-hand IK target from its authored idle grip relative to the animated Forearm bone, instead of relying on the source Child Of inverse transform. Removed the prior runtime left-bone smoothing workaround. The exporter supports Blender 5 layered actions and rebuilds simple supplied-albedo materials for export. No game tests or captures were run, following the owner's request. Muzzle flash and smoke remain removed.
# Shotgun reload and FX adjustment

Added a 100ms left-arm pose blend at shotgun reload reach/insertion/repeated-shell/closing-pump transitions to prevent hard cuts from manually seeking separate clips. Other weapons use their existing animation path. Removed runtime muzzle flash and smoke spawning; shell ejection and impact debris remain. No tests or captures run for this adjustment, at the owner's request; playtest pending.
# Four-weapon loadout and effects — November 6, 2026

- Restored the source arms Mirror geometry in all four GLBs, remapped skin joints and converted mesh coordinates to the existing animation bind space. All authored animation tracks remain intact. Exporter now applies geometry modifiers. `tools/restore_retro_hands.py` reproduces the repair with Blender 5.2.
- Slots 1–4: rifle, pistol, shotgun, Uzi (supplied SMG). Shotgun: six shells, eight pellets, one-second fire/pump cycle. Uzi: 32 rounds, automatic. New stats are initial tuning.
- Reloads: rifle 3.5s, pistol 1.7s, Uzi 2.8s. Shotgun credits each shell after one second, uses start/step/end clips and a final one-second closing pump. Switching retains inserted shells; firing can interrupt loading when a shell is available.
- Included muzzle-flash/noise textures, smoke mesh, caliber-specific shell meshes and wall-hit debris now spawn during combat and clean themselves up. No sound assets were supplied.
- Validation: 16 inventory assertions pass; all four equipped models and animation bindings pass; Windows GPU captures inspected for rifle, shotgun and Uzi. Headless game launch passes. Movement suite has three failures (ground speed, diagonal speed and uphill ramp launch); no movement files were edited by this change. Human playfeel and full animation visual review remain pending.
# Full Retro Weapon Pack import and alignment correction — November 6, 2026

All four coordinated weapon sets, complete source action libraries, supplied textures, spare magazines, projectiles and FX building blocks are imported. The active loadout remains rifle/pistol. The export now preserves armature-object movement by baking it into root bones, resets sparse action defaults, and retains skin influences. See docs/RETRO_WEAPONS.md for the effect inventory, retargeting options and editing workflow. Movement, environment, project settings and weapon balance are unchanged. Godot import and animation bindings pass for all four weapons (72 clips); all nine inventory assertions pass. Source/export comparison passes for 14,170 sampled bone positions at a 0.5mm tolerance. Windows visual/playfeel review remains with the owner.

# Retro Weapon Pack replacement — November 6, 2026

Current weapon art uses the supplied Retro Weapon Pack. Rifle/pistol have matching arms and authored draw/fire/reload clips; editable packed Blender sources and an export script are included. Old arms, weapon textures, grip solver and procedural knife are removed. Slots 3–4 are empty. Godot 4.7.2 import, animation binding checks and the nine inventory assertions pass. Windows visual/playfeel review is pending with the owner. Movement and environment are unchanged. See docs/RETRO_WEAPONS.md for editing and owner playtest checks.

The earlier 0.2 status below is historical and describes the previous asset setup, not this replacement. Its previous visual verification does not validate the new pack.

# Dashing 0.2 status — November 5, 2026

## Current scope

Revision addresses the owner's five requests after Windows playtesting the initial range: firmer movement, four loadout slots, walkable stairs, fluid ramp slides, and textured arms/guns. Core remains an offline range; full Milestone 0/portfolio acceptance is still pending. Pinned Godot: 4.7.2.stable.official.ed1daf0bf.

## Changed

- Rendered movement uses physics interpolation while mouse-look samples directly, so translation is not restricted to visibly stepping at 60fps.
- Walking stops on release and redirects without lateral drift. Earned slide/dash speed is separate, with a short landing window for chaining.
- Slide input buffers for 140ms. Slide-jumps preserve speed; downhill ramps accelerate; uphill lips retain upward momentum. C and Ctrl both slide. Maximum earned speed: 20 m/s. Numeric tuning is original, not extracted from Rivals.
- Stairs up to 32cm use swept clearance and a tread probe, with brief step grace for the rounded capsule. Visual camera rise is smoothed. Low ceilings block stepping/standing; descent uses floor snap.
- 1 rifle (30), 2 pistol (12), 3 knife, 4 empty. Number keys and mouse wheel select. Independent magazines, reload cancellation, semi-auto pistol, short-range knife, and inactive empty slot.
- CodeCola rifle/pistol meshes use corrected texture assignments and embedded-image GLBs. Drillimpact rig uses glove texture, grab finger poses and custom grip placement. Simple knife and four rough procedural environment surfaces added.
- Source Blender/FBX assets and credits included. Source directory is ignored by Godot; runtime requires no Blender. Reload/knife motion is a basic procedural placeholder.

## Verification

| Check | Result | Evidence |
| --- | --- | --- |
| Fixed-60-Hz movement regression | PASS | 16 assertions: speed, diagonal input, apex, dash, wall collision, reset, stop/reversal, stairs, slide/ramp behavior, ceiling/standing |
| Jump apex / dash distance | PASS | Approximately 1.3002m / 2.4000m |
| Eight 24cm steps without jumping | PASS | Climbed approximately 1.922m; descending back to floor also passes |
| Low ceiling / crouch recovery | PASS | Unsafe step blocked; cannot stand in tunnel; stands after exiting |
| Downhill slide / uphill ramp exit | PASS | Test fixture reached approximately 12.18m/s downhill; upward exit velocity remained positive |
| Loadout regression | PASS | 9 assertions: selection, cadence, independent ammo, reload cancel, knife, empty, reset |
| Visible first-person models | PASS | Actual Linux software-rendered captures inspected for rifle, pistol, knife, and empty slot |
| Windows revision 0.2 / human feel | NOT RUN | Owner must pull and playtest; original 0.1 Windows playtest supplied the feedback |
| Packaged Windows/Linux exports | NOT RUN | Export presets exist; no packaged binary delivered |
| FPS comparison / hardware profiling | NOT RUN | No performance or human-feel claim inferred from headless tests |
| Multiplayer gameplay / internet | NOT RUN | Transport handshake foundation only; no combat replication |
| Portfolio art approval | NOT RUN | Rough art pass only; hand intersections/near-wall view clipping and unfinished reload remain possible |

Prior foundation transport check: two headless local peers connected; mismatched build rejected. This revision does not extend the networking scope.

## Next three tasks

1. Owner: Fetch/Pull main, run F5, judge stopping/turning, climb stairs, and test C→Space plus ramp exits.
2. Tune movement and first-person grip/reload presentation from Windows feedback; keep rough art limits explicit.
3. Continue connection UI and authoritative two-player movement/prediction after this offline revision is accepted.
