# Revision 0.2 validation

Engine: Godot 4.7.2.stable.official.ed1daf0bf. Host: Linux. Simulation: 60 Hz. Tests use actual engine collision queries and physics frames. No Windows/hardware FPS or human feel claim is implied.

Commands from the project folder:

```text
godot --headless --path . --script res://tests/movement.gd
godot --headless --path . --script res://tests/inventory.gd
```

## Movement output

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

PASS ground speed 7 m/s
PASS no diagonal speed boost
MEASURE jump apex m: 1.30020447378047
PASS jump apex within 5 percent
MEASURE dash distance m: 2.40000009536743
PASS dash travels 2.4m in 9 ticks
PASS dash cannot tunnel through thin static wall
PASS respawn clears movement state
PASS walking stops on release without drifting
PASS ground direction reverses without lateral drift
MEASURE stair climb height: 1.92199993133545 z: -6.00023460388184
PASS walks up eight 24cm steps without jumping
PASS slide-jump preserves speed
MEASURE downhill speed: 12.1795063018799
PASS downhill slope builds speed beyond entry boost
MEASURE ramp exit vertical speed: 5.01804447174072
PASS uphill slide leaves ramp with upward tangent momentum
PASS walks back down staircase to floor
PASS low ceiling blocks unsafe step-up
PASS cannot stand through tunnel ceiling
PASS stands again after clearing tunnel
```

## Loadout output

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

PASS starts with loaded primary
PASS primary fires
PASS fire cadence blocks immediate repeat
PASS pistol has independent magazine
PASS switching cancels reload without filling either weapon
PASS knife attacks without consuming ammo
PASS empty slot cannot attack
PASS empty slot cannot reload
PASS reset restores loadout
```

Visual review used a virtual X11 display with Mesa llvmpipe software OpenGL, Compatibility renderer, at 1280×720. Actual in-engine captures of all four equipped slots were inspected. This validates visible models and assigned textures on that renderer, not Windows mouse feel or target-PC performance. Basic reload motion and hand grip fitting are prototype quality.
