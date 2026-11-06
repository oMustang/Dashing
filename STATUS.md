# Dashing status — November 5, 2026

## Current milestone

Milestone 0 foundation plus an early offline movement range. **Milestone 0 is not fully accepted.** There is no authoritative multiplayer gameplay yet. Engine pinned to 4.7.2.stable.official.ed1daf0bf, verified by the Linux executable. The Windows editor version was supplied by the owner.

## Implemented

- Project, folders, Windows/Linux export presets, reproducible source launch commands.
- Offline range with static collision, runway, staircase, ramp, low slide tunnel, cover, and target practice.
- Shared command-driven movement, immediate mouse look, buffered jump/coyote time, grounded slide with head-clearance check, collision-aware dash, and reset.
- 30-round accurate hip fire, 600 RPM, 1.6s reload, five-hit static targets. No weapon art/audio/recoil yet.
- Escape settings, sensitivity, vertical FOV, volume persistence; fullscreen toggle.
- Headless ENet transport modes, build handshake, rejection, timeouts, disconnect cleanup. CLI-only; no connection UI or replicated gameplay yet.

## Acceptance evidence

| Check | Result | Evidence / limitation |
| --- | --- | --- |
| Pinned Linux Godot executable runs | PASS | 4.7.2 stable ed1daf0bf |
| Runtime-only project imports | PASS | Headless editor import; raw source art excluded |
| Offline range launches | PASS | 180 headless frames; visuals and input feel not covered |
| Ground speed | PASS | 7 m/s after acceleration at 60 Hz |
| No diagonal boost | PASS | Normalized diagonal stayed below 7.01 m/s |
| Jump apex | PASS | 1.2352m, within initial 5% of 1.3m at 60 Hz |
| Dash distance | PASS | 2.4000m over nine physics ticks |
| Dash against thin wall | PASS | 0.1m static wall stops dash |
| Reset clears movement state | PASS | Automated state assertions |
| Two local connection processes | PASS | Two separate headless clients accepted by one ENet server; no combat replication |
| Build mismatch rejected | PASS | Separate client with intentionally different build string exits 1 with Build mismatch and no script errors |
| Windows editor / packaged export | NOT RUN | Owner PC required; no Windows binary delivered |
| Linux dedicated-server export | NOT RUN | Source headless server tested, export templates not installed here |
| Rendered appearance / mouse feel | NOT RUN | Owner playtest required |
| 30/60/120 render-FPS comparison | NOT RUN | Current movement checks only at fixed 60 Hz headlessly |
| Slide ceiling / slopes / stairs human checks | NOT RUN | Safe-standing implementation exists; stair stepping remains pending |
| Server shutdown by user signal | NOT RUN | Process auto-exit tested; user Ctrl+C handling not explicitly measured |
| Internet / impaired networking / combat | NOT RUN | Deferred to later milestones |
| Art review | NOT RUN | References received; test corner not built |

## Asset findings and blockers

Received both asset ZIPs. Arms GLB has the current rig and named clips; guns reference missing .psd files despite included PNGs. Source binaries are retained in the conversation, excluded from this foundation commit. No Blender or graphical display is available here. Neither pack includes a license file; source-page terms recorded in ASSET_LICENSES.md. Art integration is pending rather than substituted with unrelated assets.

## Next three tasks

1. Owner: pull main, import project.godot in 4.7.2, press F5, report launch errors and movement feel.
2. Add connection UI and complete remaining Milestone 0 checks; then implement authoritative two-player movement/prediction.
3. Repair gun materials, assemble one weapon with the new arms, and render an art test corner for review before dressing the arena.
