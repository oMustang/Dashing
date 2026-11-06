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
