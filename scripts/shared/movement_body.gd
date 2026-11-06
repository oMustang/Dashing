class_name MovementBody
extends CharacterBody3D

var tuning: MovementTuning = preload("res://resources/movement.tres")
var collider: CollisionShape3D
var dash_left: float = 0.0
var dash_wait: float = 0.0
var slide_left: float = 0.0
var slide_wait: float = 0.0
var slide_buffer_left: float = 0.0
var jump_left: float = 0.0
var coyote_left: float = 0.0
var air_dash_used: bool = false
var dash_direction := Vector3.FORWARD
var crouched: bool = false
var step_rise: float = 0.0
var step_grace: float = 0.0
var carried_momentum: bool = false

func _ready() -> void:
 collider = CollisionShape3D.new()
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.3
 capsule.height = 1.8
 collider.shape = capsule
 collider.position.y = 0.9
 add_child(collider)
 floor_snap_length = 0.35
 floor_max_angle = deg_to_rad(46.0)
 floor_constant_speed = true

# Commands contain local move axes and button edges; rendering never owns velocity.
func simulate(command: Dictionary, delta: float) -> void:
 var grounded := is_on_floor() or step_grace > 0.0
 step_grace = maxf(0.0, step_grace - delta)
 floor_snap_length = 0.0 if step_grace > 0.0 else 0.35
 step_rise = 0.0
 dash_wait = maxf(0.0, dash_wait - delta)
 slide_wait = maxf(0.0, slide_wait - delta)
 slide_buffer_left = maxf(0.0, slide_buffer_left - delta)
 if command.get("slide", false):
  slide_buffer_left = 0.14
 jump_left = maxf(0.0, jump_left - delta)
 coyote_left = tuning.coyote_time if grounded else maxf(0.0, coyote_left - delta)
 if grounded:
  air_dash_used = false
 if command.get("jump", false):
  jump_left = tuning.jump_buffer
 var axis: Vector2 = command.get("move", Vector2.ZERO)
 var wish := (basis * Vector3(axis.x, 0.0, axis.y)).limit_length(1.0)
 wish.y = 0.0
 var horizontal := Vector3(velocity.x, 0.0, velocity.z)
 var normal := get_floor_normal() if grounded else Vector3.UP
 var on_ramp := is_on_floor() and normal.y < 0.995 and normal.y >= cos(floor_max_angle)
 if command.get("dash", false) and dash_wait <= 0.0 and (grounded or not air_dash_used):
  dash_direction = wish.normalized() if wish.length_squared() > 0.01 else -basis.z
  dash_left = tuning.dash_duration
  dash_wait = tuning.dash_cooldown
  slide_left = 0.0
  carried_momentum = true
  if not grounded:
   air_dash_used = true
 if slide_buffer_left > 0.0 and grounded and dash_left <= 0.0 and slide_wait <= 0.0:
  if horizontal.length() > 2.0:
   slide_left = tuning.slide_duration
   slide_buffer_left = 0.0
   slide_wait = tuning.slide_cooldown
   horizontal = horizontal.normalized() * minf(tuning.momentum_cap, maxf(tuning.slide_speed, horizontal.length() + tuning.slide_boost))
   if on_ramp:
    horizontal = horizontal.limit_length(11.5)
   carried_momentum = true
 var sliding := slide_left > 0.0
 var jumping := jump_left > 0.0 and coyote_left > 0.0
 if jumping:
  step_grace = 0.0
  var height := tuning.slide_jump_height if sliding else tuning.jump_height
  # Half-step compensation keeps the measured apex close to the configured height.
  velocity.y = sqrt(2.0 * tuning.gravity * height) + 0.5 * tuning.gravity * delta
  jump_left = 0.0
  coyote_left = 0.0
  slide_left = 0.0
  grounded = false
 elif grounded:
  velocity.y = 0.0
 if not grounded:
  velocity.y -= tuning.gravity * delta
 if dash_left > 0.0:
  horizontal = dash_direction * tuning.dash_speed
  dash_left = maxf(0.0, dash_left - delta)
  if dash_left < 0.000001:
   dash_left = 0.0
 elif sliding and grounded:
  # Downhill gravity builds speed. Uphill momentum is deliberately arcade-like:
  # friction slows it, without gravity canceling a basic ramp slide.
  var slope_force := Vector3.DOWN.slide(normal) * tuning.gravity * (0.35 if on_ramp else 1.0)
  if slope_force.dot(horizontal) > 0.0:
   horizontal += Vector3(slope_force.x, 0.0, slope_force.z) * delta
  var speed := maxf(0.0, horizontal.length() - tuning.slide_friction * delta)
  if wish.length_squared() > 0.01:
   var direction := horizontal.normalized()
   if on_ramp:
    # Ramp slides follow travel direction, with only gentle steering.
    var turn := direction.signed_angle_to(wish.normalized(), Vector3.UP)
    var turn_limit := deg_to_rad(20.0) * delta
    direction = direction.rotated(Vector3.UP, clampf(turn, -turn_limit, turn_limit))
   else:
    direction = direction.slerp(wish.normalized(), minf(1.0, tuning.slide_steering * delta))
   horizontal = direction * speed
  else:
   horizontal = horizontal.normalized() * speed
  horizontal = horizontal.limit_length(11.5 if on_ramp else tuning.momentum_cap)
  # Slopes no longer refresh the slide indefinitely.
  slide_left = maxf(0.0, slide_left - delta)
  if speed < 2.0:
   slide_left = 0.0
 elif grounded:
  # Normal walking is firm. Earned overspeed gets a short landing window for chaining.
  if wish.length_squared() < 0.001:
   horizontal = Vector3.ZERO
   carried_momentum = false
  else:
   var speed := move_toward(horizontal.length(), tuning.ground_speed, (tuning.momentum_ground_drag if carried_momentum else tuning.ground_acceleration) * delta)
   horizontal = wish.normalized() * speed
   carried_momentum = carried_momentum and speed > tuning.ground_speed + 0.01
 else:
  # Air control never erases earned overspeed or accelerates forward without a limit.
  var speed_before := horizontal.length()
  if wish.length_squared() > 0.01:
   var add_speed := maxf(0.0, tuning.ground_speed - horizontal.dot(wish))
   horizontal += wish * minf(add_speed, tuning.air_acceleration * delta)
  horizontal = horizontal.limit_length(maxf(tuning.air_cap, speed_before) if carried_momentum else tuning.air_cap)
 velocity.x = horizontal.x
 velocity.z = horizontal.z
 _set_crouched(slide_left > 0.0 and not jumping)
 if grounded and not jumping:
  _try_step(horizontal * delta)
 move_and_slide()
 # Walking/sliding off a ramp should drop like a stair edge, not launch upward.
 if on_ramp and not is_on_floor() and not jumping and velocity.y > 0.0:
  velocity.y = 0.0
 if not is_on_floor() and not jumping:
  slide_left = 0.0

func _try_step(motion: Vector3) -> void:
 if motion.length_squared() < 0.00001:
  return
 var wall := KinematicCollision3D.new()
 if not test_move(global_transform, motion, wall):
  return
 # Walkable slopes must keep floor snapping instead of entering stair grace.
 if wall.get_normal().y >= cos(floor_max_angle):
  return
 var raised := global_transform
 var up := Vector3.UP * tuning.step_height
 if test_move(raised, up):
  return
 raised.origin += up
 if test_move(raised, motion):
  return
 # A capsule's rounded bottom first contacts the riser corner, whose normal
 # is not a usable floor normal. Probe the tread ahead, then sweep clearance.
 var probe := global_position + motion + motion.normalized() * 0.33
 var query := PhysicsRayQueryParameters3D.create(probe + Vector3.UP * (tuning.step_height + 0.03), probe - Vector3.UP * 0.04)
 query.exclude = [get_rid()]
 var landing := get_world_3d().direct_space_state.intersect_ray(query)
 if landing.is_empty() or landing.normal.y < cos(floor_max_angle):
  return
 var rise: float = landing.position.y - global_position.y + 0.002
 if rise <= 0.005 or rise > tuning.step_height + 0.001:
  return
 var destination := global_transform
 destination.origin.y += rise
 if test_move(destination, motion):
  return
 global_position.y += rise
 step_rise = rise
 # The center of a capsule needs a few centimeters to reach the tread.
 # Suppress downward snapping only during that short, validated traversal.
 step_grace = 0.085
 floor_snap_length = 0.0

func _set_crouched(value: bool) -> void:
 if value == crouched:
  return
 if not value:
  var query := PhysicsShapeQueryParameters3D.new()
  var standing := CapsuleShape3D.new()
  standing.radius = 0.3
  standing.height = 1.76 # Ignore existing floor contact; retain full head clearance.
  query.shape = standing
  query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 0.92)
  query.exclude = [get_rid()]
  if not get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
   return
 crouched = value
 (collider.shape as CapsuleShape3D).height = 1.0 if value else 1.8
 collider.position.y = 0.5 if value else 0.9

func reset_at(point: Vector3) -> void:
 global_position = point
 velocity = Vector3.ZERO
 dash_left = 0.0
 dash_wait = 0.0
 slide_left = 0.0
 slide_wait = 0.0
 slide_buffer_left = 0.0
 jump_left = 0.0
 coyote_left = 0.0
 air_dash_used = false
 carried_momentum = false
 step_rise = 0.0
 step_grace = 0.0
 _set_crouched(false)
