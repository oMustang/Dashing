# Dashing — direction and suggestions

Working title: Dashing. Owner feedback recorded November 5, 2026. This file separates current prototype direction from later ideas; it does not authorize implementing every idea immediately.

## Current prototype direction

- Standalone first-person movement shooter with PSX / CS 1.6 visual influences. Owner supplied CS 1.6 and GoldenEye-era screenshots: worn photographic surfaces, angular models, readable lighting, and detailed first-person weapon silhouettes. Final treatment still needs an in-engine art test.
- Movement should be approachable and easy to learn, inspired by Roblox Rivals, including easy slides. Sliding is a requested addition to the original jump/dash scope; tune its behavior through playtesting.
- GunZ is an asset/art reference. Its difficult K-style learning curve and beginner-unfriendly execution are not the desired movement model. Do not require complex animation cancels or obscure input sequences for basic competitive movement.
- Try fully accurate shooting during movement, jumping, and dashing. Start with hip fire only and evaluate the feel through playtesting.
- Round-based combat is the preferred long-term main format. Keep the original small deathmatch prototype as a mechanics/network testing step rather than treating it as the final identity.

## Later ideas — revisit after the core prototype

### Movement melees

Explore equipped melee weapons that provide distinct movement abilities. Rivals examples are functional references, not instructions to copy its assets or exact designs:

| Reference | Ability to explore |
| --- | --- |
| Scythe | Dash |
| Chainsaw | Fast running / speed boost |
| Fists | Double jump |

Melee implementation and the relationship between these abilities and a universal dash remain deferred. Preserve the accessible controls and beginner-friendly learning goal.

### Shooting

- Consider ADS later, potentially only on selected weapons.
- Prototype hip fire first; no ADS implementation is currently required.

### Modes and healing

- Ranked, if implemented later, should use round-based combat. Ranked systems are outside the initial slice.
- Offer free-for-all and/or deathmatch options alongside the eventual round-based format. Owner wrote “ffl”; interpreted provisionally as FFA, pending clarification if needed.
- Explore minimal healing later. Method, amount, availability, and timing are undecided; do not add it to the initial prototype by assumption.
- Round objectives, team sizes, round length, win conditions, and equipment rules remain undecided.

## Development setup

- Owner reference PC: Ryzen 7 9800X3D, GeForce RTX 5070, 32 GB DDR5; Windows workflow.
- Owner installed Godot 4.7.2.stable.official [ed1daf0bf] and GitHub Desktop. Development uses this chat/GitHub; owner runs the Windows editor and playtests.
- Owner is happy to do editor work and playtesting.
- Start with stable standard Godot 4 (GDScript), GitHub Desktop for a local checkout, and Blender for original asset work. Pin the exact engine version when initializing the project.
- Repository: https://github.com/oMustang/Dashing
- Visual references and both asset ZIPs have been received. Candidate packs: Drillimpact PSX First Person Arms and CodeCola PSX gun kit; see ASSET_LICENSES.md for terms and import findings.

## Owner feedback implemented in prototype 0.2

- Firm walking response instead of ice-like ground drift.
- Four-slot loadout: 1 primary rifle, 2 secondary pistol, 3 simple knife, 4 empty. This does not yet add movement-melee abilities.
- Walkable stairs with collision/head-clearance checks.
- Momentum-preserving slide-jumps, downhill acceleration, ramp-lip launch, and a buffered slide input for chaining; tune from owner feedback rather than claiming an exact Rivals clone.
- Supplied arms/guns textured and visible. Rough environment surfaces and knife authored for the prototype.
