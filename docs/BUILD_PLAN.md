# Grimey Movement Shooter — standalone PC implementation brief for Sol 6.1

Revision: November 5, 2026. This is a specification, not an existing implementation.

## Owner's direction and definition of success

Build an original standalone first-person movement shooter with the worn, grounded, early-2000s PC look of Counter-Strike 1.6, PSX, and responsive modern movement/shooting. Windows first, with a credible eventual Steam release. The project should establish its own visual identity and be presentable to employers as a working, explainable engineering and design project. Optimize cost within this standalone direction. A small polished slice is the goal, not a live-service game. Preserve project continuity through Git and reproducible builds.

The earlier free-asset shortlist was rejected for poor aesthetic fit. Remove it from the approved art pipeline. Do not use Kenney blasters, cartoon low-poly packs, generic clean PBR surfaces, or an unrelated pack merely because it is free. No replacement asset is preapproved by this document. Art direction is a requirement, not a finishing effect.

## Technology and scope

Use a pinned stable Godot 4 release, typed GDScript, Git/GitHub, and Blender for original meshes and UV work. Start with Godot's Compatibility renderer for the modest visual target; verify performance and required features on the reference machine before changing renderers. No paid plugins or engine changes without a concrete reason and owner agreement.

Deliver a Windows x86-64 client and a Linux headless dedicated-server export from the same project. Use Godot's ENet networking for initial direct connections. A narrow session/transport boundary should allow later Steam integration without scattering Steam-specific code through gameplay; do not build a generalized networking framework now. Steam is a later distribution/integration milestone, not a prerequisite for playable builds.

Initial scope:

* First-person keyboard/mouse, one compact original arena, one carbine, one dash.
* Two-player combat first, then four-player free-for-all.
* One original human-proportioned character and separate first-person weapon model.
* Health, ammo, reload, respawn, scoreboard, match reset, settings, and simple connection UI.
* Offline movement/target range so the owner or an employer can inspect the game without a running server.
* No AI enemies, ranked matchmaking, accounts, persistent progression, cosmetics shop, inventory, destructible environments, wall running, melee, or cinematic intro.

## Instructions to the implementing agent

Implement this brief in milestones. Inspect existing work and local instructions first. Preserve user edits. Verify engine/tool availability before claiming execution. Use small modules, readable names, typed interfaces, and a single tuning resource. Avoid enormous scripts, speculative abstraction, and boilerplate tests that only mirror implementation.

Use a local coding-agent connection to the project folder with filesystem and terminal access. GitHub supports history and review; it is not a substitute for running the engine. Godot and Blender command-line access can automate imports/builds and some checks. Editor automation is optional. Do not claim a headless test validates rendered appearance, mouse feel, or the Windows export.

Run the build and appropriate checks when possible. If the environment cannot run a GUI or target OS, complete independent work and give precise remaining test steps, explicitly marked NOT RUN. Do not report fabricated frame rates, latency results, screenshots, or user approval.

No purchases, rented infrastructure, public publishing, or account creation are authorized by this brief. Complete local work and private deliverables. Ask only for genuinely blocking access, required owner actions, or decisions outside the stated scope. Keep STATUS.md current with milestone, checks, blockers, and next three tasks.

## Visual direction — binding requirements

The target is GoldSrc-era texture-led realism: modest geometry with convincing photographic surface detail. It is not synonymous with flat-shaded low-poly art, PS1 wobble, harsh nearest-neighbor pixels, or a modern PBR scene with a brown filter.

Environment: an original neglected freight depot/service courtyard. Worn plaster, dirty brick, water stains, rusted sheet metal, scuffed painted steel, stained concrete, old vents, ordinary doors, cables, and utilitarian signage. Use details to establish a plausible place. A few repeated modular architectural pieces are sufficient; avoid featureless concrete boxes as finished art.

Palette: dusty beige, desaturated olive, faded blue-gray, dark brown rust, restrained warm artificial light. Maintain readable midtones and opponent silhouettes. Use simple lighting with baked light/shadow information where appropriate to the renderer. Avoid glossy metal everywhere, excessive bloom, volumetric fog, lens effects, ambient darkness, or heavy film grain as substitutes for material work.

Texture treatment: authored, tileable photographic diffuse textures, usually 128–512 pixels per material depending on scale and visibility. Establish consistent texel density in a test scene. Use modest filtering/mipmaps to keep motion readable; compare sampling in engine rather than imposing chunky pixelation. Low resolution alone does not create the aesthetic. Weathering must be present in the source/paintwork and match the geometry. Do not bake directional lighting into every texture and then double-light it accidentally.

Geometry: practical proportions and mostly simple silhouettes. Use bevels selectively where they affect outline. Starting budgets, to be adjusted after viewing: approximately 1,500–3,000 triangles for the opponent, 2,000–5,000 for the close-up weapon, and much less for most props. These are constraints for consistency, not quality metrics. Hands and weapon deserve more attention than distant clutter.

Character: one original human-proportioned clothed combatant, face concealed if that saves facial work. Grounded clothing and gear with a distinct silhouette, no default mannequin as final art. Avoid reproducing a CS faction design. Author minimal idle/run/jump/land/death animations; align foot motion with locomotion where practical.

Weapon: one fictional, mechanically plausible carbine with worn blued/painted metal and dark polymer or wood accents. No oversized toy barrel, bright sci-fi panels, rounded candy proportions, or branded replica requirement. Separate world and view models, with an inexpensive but deliberate reload animation. Mechanical placeholders may be simple gray geometry, but cannot appear in the portfolio release as finished art.

## Asset acquisition and visual checkpoint

There is currently no approved downloadable pack. Do not silently reinstate the rejected recommendations. Prefer a tiny coherent original kit over a large mismatched collection.

Before an art pass, create a contact sheet or short comparison showing the actual proposed assets and in-engine material tests, not just website names. Each candidate needs its original source URL, author, license, modification requirements, and why it matches this direction. Inspect actual images and downloaded content before recommending it. A licensing check alone is not an aesthetic check.

Source priority:

1. Original photographic textures taken by the owner or legitimately sourced photographs with explicit reusable rights, edited into tileable materials.
2. Individually selected, visibly suitable openly licensed assets whose provenance and redistribution terms are verified. Sites with mixed licenses must be checked per asset.
3. Original Blender geometry and texture painting for the small hero kit, especially weapon and character.
4. A tightly scoped purchase or commission only after showing the exact candidate and obtaining a budget decision.

Never extract CS/Valve textures, maps, models, audio, or animations. Do not use ripped reuploads. Keep source .blend files, layered texture sources where available, and exported glTF assets. Maintain ASSET\_LICENSES.md with file, author, source, license text, changes, and attribution. Keep source-code and asset licensing distinct; a public code repository does not automatically permit redistributing purchased raw assets.

Produce one finished-looking test corner early: a worn wall, door, floor, one prop, and a weapon view under representative lighting. Present screenshots at actual gameplay distance. Owner review of this corner is the checkpoint before sourcing or producing the rest of the art. Continue independent mechanics work while awaiting it. No need to seek approval for every individual stain or prop after the direction is established.

## Milestone 0 — Reproducible standalone foundation

Create project.godot, input mappings, Windows/Linux export presets without secrets, README, and pinned version documentation. Suggested folders: scenes, scripts/client, scripts/server, scripts/shared, resources, assets/source, assets/game, tools, tests, docs. Exclude import caches/build output from ordinary source history; use Git LFS only when large binary source files justify it.

Implement executable modes for offline range, client connection, and headless server. Document actual launch commands and logs. Start with a test map and a capsule character. Verify client connection/version mismatch handling and graceful server shutdown. The server must run without loading client UI or requiring graphics/audio devices.

Acceptance: project imports without errors; offline range launches; server runs headlessly; two local client processes connect; Windows export runs without the editor on a Windows machine. Report any unexecuted target checks separately. Do not treat a successful Linux editor launch as a Windows validation.

## Milestone 1 — Movement and early art test, in parallel as workstreams

Use a CharacterBody3D-based controller, one unit = one meter, and a fixed 60 Hz simulation initially. Separate authoritative simulation state from visual smoothing and input sampling. Mouse-look should not wait for a server round trip. Movement code should accept an input command and timestep so client prediction and server simulation can share it. Godot collision replay is not assumed perfectly deterministic across machines; reconciliation is required.

Test runway, stairs, slopes, narrow doors, ledges, corners, low ceilings, and dash into walls. Normalize diagonal input; preserve appropriate momentum through jumps; ground detection, stair/step handling, and slope behavior must be deliberate. Use collision-aware movement; no teleporting a dash endpoint through walls. Avoid competing scripts writing velocity.

Starting tuning hypotheses, not approved final balance:

|Parameter|Starting target|
|-|-|
|Standing height / capsule radius|1.8 m / approximately 0.3 m|
|Ground speed|7 m/s|
|Air horizontal cap outside dash|11 m/s|
|Jump apex|About 1.3 m; derive impulse from selected gravity|
|Dash|16 m/s for 0.15 s, horizontal, preserves vertical velocity|
|Dash cooldown|1 second, one charge|
|Air dash|At most one before landing, also obeys cooldown|
|Jump buffer / coyote time|100 ms / 80 ms|
|Auto-hop|Optional hold-to-jump on landing|
|FOV|Start around 75 degrees vertical, label convention clearly|

Set acceleration, friction, air control, gravity, slope limits, and speed caps in one resource. No required animation-cancel exploits. Settings: sensitivity, FOV, window/fullscreen, volume, optional head bob/shake, and local persistence. Default camera motion should be restrained and motion blur off.

Acceptance: speed, jump apex, and dash distance remain within an initial 5% tolerance when rendering at 30/60/120 FPS with the same simulation rate; no diagonal boost or wall tunneling; clean input/camera state after repeated respawns. Measure actual values. Also build the visual test corner described above; art review must happen before the whole arena is dressed.

## Milestone 2 — Shooting and authoritative two-player networking

One hitscan carbine: 30-round magazine, 1.6-second reload, 600 RPM, 20 damage, 100 health, no headshot multiplier initially. Five perfect hits imply about 0.4 seconds between first and final hit. Treat this as a starting hypothesis: increase survivability if players die before movement matters. Accurate moving/airborne fire, predictable recoil, and no random spread initially. Aim and recoil must correspond to actual shot direction.

Predict muzzle flash, sound, recoil, and local movement immediately. Server owns health, ammo, cadence, reload, cooldowns, deaths, scores, and authoritative movement. A confirmed hit marker follows server confirmation. Prevent duplicate local effects when a broadcast returns.

Network design:

* Clients send bounded, sequenced input commands; server runs movement and returns snapshots plus last processed input ID.
* Predict the local player, reconcile to authoritative state, and replay pending input without replaying audiovisual effects. Bound history and correction behavior.
* Interpolate remote actors using a short configurable snapshot buffer; bounded extrapolation only if needed. Handle teleports/respawns as discontinuities.
* Start server simulation at 60 Hz and snapshots near 20 Hz, then measure bandwidth/feel. Never equate snapshot frequency with simulation frequency.
* Use separate reliable traffic for important state transitions and suitable unreliable/sequenced traffic for disposable snapshots/input updates. Ensure dropped input packets do not leave buttons stuck or erase a jump/fire edge; use bounded redundancy/acknowledgments as appropriate.
* Validate sender identity, finite values, sizes, state, rates, input sequence, and timestamps. Clients cannot choose another player's identity or submit authoritative positions, damage, or kills. Rate-limit before expensive queries.
* Enforce wall obstruction, shot-origin constraints, server weapon state and cadence; reject replayed or impossible shots. Check near-wall camera/muzzle behavior.

Add bounded lag compensation for hitscan before calling internet combat complete: keep server hitbox history, validate shot time against server timing estimates, cap rewind initially at 150 ms, and account for the remote interpolation delay. Use mathematical historical hitboxes without moving live scene actors. Test against static map occlusion. Never accept arbitrary client time or reported ping as permission to rewind indefinitely. If deferred, label the build local/LAN combat only with explicit limitations.

Acceptance: two independent clients see consistent damage, ammo, reloads, deaths, and respawns. Test 0/50/100/150 ms measured RTT, some jitter, and 1–2% packet loss using available simulation tools. Record how impairment was applied and actual observed RTT. Test excessive fire rate, malformed inputs, duplicate commands, through-wall shots, reconnects, and server loss. Do not claim cheat-proof networking; authority reduces specific exploit paths and does not solve aim assistance or all abuse.

## Milestone 3 — Complete small match and real internet access

Four-player free-for-all, first to 15 kills or five minutes, results state, then reset. Three-second respawn; pick spawn points away from nearby opponents and prefer cover. At most one second of visible spawn protection, ended by firing. A lone player can practice without triggering repeated wins.

Build an original service-yard arena with two connected elevations, a central engagement area, two side routes, ramps/stairs, and cover. Start around 35 by 30 meters and adjust using traversal/engagement times. No copied CS map layout. Static collision only in this milestone to keep prediction and historical hit testing tractable.

Provide offline range, host/join or dedicated-server connect, clear connection failures, and readable version/build information. For lowest-cost local testing use localhost/LAN. Internet direct-IP hosting requires reachable UDP and firewall configuration; home hosting may fail under CGNAT. Never promise that a downloadable client alone creates easy internet matchmaking. Document the chosen port and a real external-network test.

If home hosting is unsuitable, prepare a small Linux server deployment and cost estimate; do not rent it without authorization. Do not build NAT traversal or a relay service from scratch. A later Steam lobby/relay integration requires explicit implementation and testing, not merely publishing on Steam.

Acceptance: four clients play for 20 minutes, complete repeated resets, and join/leave without crashes, duplicated entities, or unbounded queues/effects. Verify from separate networks before labeling internet play tested. Target 60+ FPS at 1080p on a named reference PC; aspire to 120+ where practical, without claims until measured. Record hardware, settings, CPU/GPU frame times, server tick time, and bandwidth.

## Milestone 4 — Cohesive art and portfolio build

Expand the approved test corner into the small arena. Asset budget: roughly 8–12 coherent surfaces, 5–8 reusable props, one character, one weapon, a small purposeful sound set. Original fictional signage and a restrained title treatment should support a distinct identity. No need for elaborate branding before the game works.

Validate UV scale, seams, filtering in motion, silhouettes, lighting, weapon animation, and audio mix in-engine. Keep the visual range consistent; do not mix a photorealistic scan with flat-color toy props. Missing hero art is a disclosed blocker to the portfolio-quality milestone, not a reason to relabel placeholders as finished.

Deliver a clean Windows ZIP with an executable, required data, licenses, controls, and no developer setup requirement. Offline practice is immediately available. Provide actual gameplay screenshots and, if capture is possible, a short unedited gameplay recording. Never use a concept render as evidence of a working game.

Employer-facing documentation: concise project overview, accurate contribution statement including AI assistance, architecture overview, movement/netcode tradeoffs, reproducible build/run steps, actual profiling results, and two or three documented bugs with fixes. Help the owner understand and explain the implementation. A standalone executable supports brand independence; presentation quality, technical understanding, and honest evidence are what make it a strong portfolio project.

## Later Steam milestone — deferred, not forgotten

Keep the core client usable without Steam. Once the slice is worth distributing, review current Steamworks onboarding, content disclosures, store requirements, submission timing, and supported integration options. Add Steam-specific services behind the session boundary only when chosen: identity, invites/lobbies, relay connectivity, achievements if worthwhile. Store presence alone does not supply game servers or implement matchmaking.

Test the selected Godot integration against the pinned engine and export targets. Verify packaged runtime dependencies, clean-machine launch, updates, offline behavior, and multiplayer compatibility. Steam Direct currently lists a $100 per-product fee; recheck when purchasing. Server operating costs and any store revenue terms are separate. No Steam registration or public release is authorized now.

## Budget, schedule, and efficiency

Tools and original prototype code can start at $0 incremental software cost, excluding hardware, internet, and model access. Local/LAN tests need no rented server. Budget allowances, not vendor quotes: roughly $10–$40/month for a small initial test server if needed, subject to measurements/region/bandwidth; optional $0–$300 for carefully approved assets. Bespoke weapon/character art could cost more and needs a separate quote. Do not sacrifice the requested aesthetic to force a fictional zero-cost finished-art promise.

Planning ranges with active feedback, cumulative rather than additive: movement/weapon prototype 1–2 weeks; tested two-player internet slice 4–8 weeks; coherent four-player portfolio slice about 2–4 months. These are uncertain planning estimates, not guaranteed AI runtime. Networking and bespoke art are the largest risks. A Steam-quality public release requires additional work beyond the slice.

Work one milestone or concrete bug at a time. Preserve decisions in docs and STATUS.md, inspect relevant files, and run focused meaningful checks. Avoid repeated full rewrites, multiple engines, speculative services, and premature large asset downloads. If movement feels wrong, measure and tune before adding mechanics. If art fails the owner review, revise the small test corner before dressing the map.

## Required final handoff and status labels

Provide source, pinned tools, Windows client, Linux server when validated, source assets, licenses, README, tuning guide, network setup, known limitations, and a PASS / FAIL / NOT RUN acceptance table. Separate these claims: source parses; headless tests pass; engine runs; Windows export runs; LAN tested; internet tested; art reviewed; human feel tested. None implies all the others.

Official implementation references checked for this revision:

* Godot multiplayer: https://docs.godotengine.org/en/stable/tutorials/networking/high\_level\_multiplayer.html
* Dedicated-server exports: https://docs.godotengine.org/en/stable/tutorials/export/exporting\_for\_dedicated\_servers.html
* Steam Direct fee: https://partner.steamgames.com/doc/gettingstarted/appfee

Start by inspecting the repository and available Godot tooling, then implement Milestone 0. Do not return only another proposal.

