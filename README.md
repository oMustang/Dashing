# Dashing

Standalone first-person movement shooter prototype. Godot **4.7.2 stable official ed1daf0bf**, standard/GDScript, Compatibility renderer, 60 Hz physics. Windows-first; engine validation and software-rendered visual checks were run on Linux. This revision still needs Windows playtesting.

## First run on Windows

1. GitHub Desktop: select Dashing, Fetch origin, then Pull origin. Use the main branch.
2. In Godot's project manager choose Import, browse to this checkout's `project.godot`, and open it. Do not create a second project.
3. Press F5 (Run Project). The offline movement range opens directly.
4. Escape opens settings and releases the mouse. Resume captures it again.

| Control | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Space | Jump (buffered; no automatic bunny hopping yet) |
| Left Shift | Directional dash, or forward with no movement input |
| Left Ctrl or C | Slide; jump during a slide to carry speed |
| 1 / 2 / 3 / 4 | Rifle / pistol / shotgun / Uzi |
| Mouse wheel | Cycle the four slots |
| Left mouse | Fire |
| R | Reload the equipped gun |
| T | Reset position, movement state, and loadout |
| Escape | Settings / resume |

The four-slot HUD highlights the equipped item. Rifle: 30 rounds, automatic, 20 damage. Pistol: 12 rounds, semi-auto, 25 damage. Knife: 50 damage at up to 2.1m. Empty slot cannot attack. Targets have 100 health and return after two seconds. Gun magazines persist while switching; changing weapons cancels a reload without filling it. Reserve ammo is unlimited for this practice prototype.

Normal walking stops firmly on release and changes direction without leftover sideways drift. Slides, slide-jumps, downhill slopes, and ramp lips carry earned speed; landing gives a short window to chain it. Stairs up to 32cm can be walked up; low ceilings prevent unsafe steps or standing. The right-side ramp has an open lip and a separate landing platform for slide-jump practice. See `docs/MOVEMENT_NOTES.md` for tuning and research limits.

All four Retro Weapon Pack sets and their animation libraries, original textures, projectiles, spare magazines and FX building blocks are imported. The live loadout uses its coordinated rifle and pistol arms, draw, fire and reload animations. Slots 3–4 equip the shotgun and Uzi (the supplied SMG set). Reloads: rifle 3.5s, pistol 1.7s, Uzi 2.8s; shotgun loads one shell per second and has a one-second fire/pump cycle. Muzzle flashes, smoke, casing ejection and impact debris use the included FX assets. Editable rigs with packed textures are in `assets/source/retro`; Godot uses exported GLBs and does not require Blender. Movement and the environment are unchanged. There is no audio, opponents or network combat yet.

Sensitivity, vertical FOV, and volume persist in Godot's user settings. Fullscreen can be toggled but is not persisted yet. Camera shake, bob, and motion blur are absent. Tune movement in `resources/movement.tres` using the Inspector; defaults live in `scripts/shared/movement_tuning.gd`. One unit is one meter. Dash defaults: 16 m/s for 0.15s, 1s cooldown, one air dash per landing. Earned momentum caps at 20 m/s; ordinary air control caps at 11 m/s. Runtime assets need no Blender installation.

## Source launch commands

Replace `godot` with the full path to your Godot executable. In PowerShell, a quoted executable path needs the `&` call operator.

```text
godot --path .
godot --headless --path . -- --server
godot --headless --path . -- --connect 127.0.0.1
godot --headless --path . --script res://tests/movement.gd
godot --headless --path . --script res://tests/inventory.gd
```

Server/connection modes currently validate transport and version handshake only. They do not launch a multiplayer arena or replicate player state. Run one server and two connection processes for the transport smoke test. UDP port 27877, maximum four peers, eight-second client timeout, five-second unverified-peer timeout. Build mismatch rejects connection. Close with Ctrl+C. Direct internet access and firewall configuration are not tested.

## Export

Install export templates matching Godot 4.7.2 through Editor > Manage Export Templates. Project > Export contains Windows Desktop and Linux Server presets. Create `builds/windows` or `builds/linux` before export. The Linux preset is a dedicated-server export; run its executable with `--headless -- --server`. Neither packaged export has been validated. Do not label these presets as delivered binaries.

## Structure and next work

- `scripts/shared`: movement simulation and one tuning resource interface.
- `scripts/client`: local input/camera, preferences, and HUD.
- `scripts/range`: simple range geometry and five-hit targets.
- `scripts/server`: initial ENet transport handshake only.
- `docs/BUILD_PLAN.md`: original brief; `suggestions.md`: subsequent owner decisions.
- `STATUS.md`: exact checks and remaining milestone work.
- `ASSET_LICENSES.md`: proposed asset provenance and import findings.

The source foundation was AI-assisted. The first Windows range was playtested by the owner; this revision still needs Windows launch and human feel/art review. Profiling and real-network gameplay validation remain pending. No performance claims are made.
