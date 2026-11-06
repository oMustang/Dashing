# Movement revision 0.2

Owner feedback: normal movement felt like ice; slides lacked control and useful ramp momentum; stairs blocked walking.

## Decisions

- Physics interpolation smooths rendered position between 60Hz ticks. Mouse-look uses the current input angle, independent of the interpolated body transform.
- Normal ground motion follows the input direction without leftover sideways drift. Release stops walking on the next physics tick. Acceleration reaches 7 m/s quickly.
- Slide/ramp/dash overspeed is explicit state, separate from walking. Landing while holding movement retains a short, strongly decelerating window to chain the next slide/jump; release still stops on the ground.
- Ctrl or C starts a slide above 2 m/s. Flat slides last 0.85 seconds, start at at least 9 m/s, and add up to 1.5 m/s on entry. A 0.3s cooldown prevents immediate retrigger spam. Maximum accumulated speed is 20 m/s.
- Ground slide input buffers for 140 ms, so a slightly early press before landing still chains. Jump cancels a slide while preserving horizontal momentum and uses a 1.5m base apex; normal jumps use 1.3m.
- Downhill gravity projects onto the floor to build speed. Slides persist while traversing a slope. Uphill travel keeps arcade momentum with friction rather than applying the full gravitational slowdown. Leaving an uphill lip retains its upward tangent; this is our own tuning, not a claim of physical realism or an exact Rivals reproduction.
- Static steps up to 32cm use upward/forward clearance sweeps plus a tread probe. A short validated step grace prevents the rounded capsule from falling off a riser corner. Body collision rises immediately; the camera eases the visual rise. Low ceilings veto the step. Floor snapping handles descent.

## Rivals research

No official public source code or numeric slide equations were found. The following firsthand developer discussions describe attempts to reproduce observed Rivals behavior, not authoritative descriptions of the game's internals:

- https://devforum.roblox.com/t/help-making-a-smooth-sliding-system/3108924 — describes a slide-jump boost and downhill slides continuing until the slope ends.
- https://devforum.roblox.com/t/solved-trying-to-make-slide-mechanic-similar-to-rivals/3135059 — discusses floor-aligned motion and launching from an ascending ramp.

These are qualitative references. Godot implementation and all tuning values are independently authored for Dashing. User playtesting is still required to judge whether the intended feel is achieved.

## Art revision

Rifle and pistol are CodeCola meshes with included diffuse PNGs reassigned in Godot and exported to glTF. Arms are Drillimpact's supplied rig, using authored grab finger poses, custom two-bone placement, and the glove texture. Reload is a basic whole-assembly dip; no detailed magazine/bolt manipulation is claimed. Knife and rough tiling environment textures are original prototype work. Source Blender/FBX files remain separate from runtime assets and are excluded from engine import.
