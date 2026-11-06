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
var ground_carry_left: float = 0.0
var was_grounded: bool = false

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
 if grounded and not was_grounded and carried_momentum:
  ground_carry_left = tuning.landing_chain_window
 was_grounded = grounded
 step_grace = maxf(0.0, step_grace - delta)
 ground_carry_left = maxf(0.0, ground_carry_left - delta)
 floor_snap_length = 0.0 if step_grace > 0.0 else 0.35
 step_rise = 0.0
 dash_wait = maxf(0.0, dash_wait - delta)
 slide_wait = maxf(0.0, slide_wait - delta)
 slide_buffer_left = maxf(0.0, slide_buffer_left - delta)
 jump_left = maxf(0.0, jump_left - delta)
 coyote_left = tuning.coyote_time if grounded else maxf(0.0, coyote_left - delta)
 if grounded:
  air_dash_used = false
 if command.get("jump", false):
  jump_left = tuning.jump_buffer
 if command.get("slide", false):
  slide_buffer_left = tuning.slide_buffer
  # A fresh crouch press can cut the ascent for a quicker return to a slide.
  if not grounded and tuning.air_slide_cuts_jump:
   velocity.y = minf(velocity.y, 0.0)

 var axis: Vector2 = command.get("move", Vector2.ZERO)
 var wish := (basis * Vector3(axis.x, 0.0, axis.y)).limit_length(1.0)
 wish.y = 0.0
 var horizontal := Vector3(velocity.x, 0.0, velocity.z)
 var normal := get_floor_normal() if is_on_floor() else Vector3.UP
 var on_ramp := is_on_floor() and normal.y < 0.995 and normal.y >= cos(floor_max_angle)
 var crouch_held: bool = command.get("crouch", false)

 # Preserve the existing dash binding and ability rules.
 if command.get("dash", false) and dash_wait <= 0.0 and (grounded or not air_dash_used):
  dash_direction = wish.normalized() if wish.length_squared() > 0.01 else -basis.z
  dash_left = tuning.dash_duration
  dash_wait = tuning.dash_cooldown
  slide_left = 0.0
  carried_momentum = true
  if not grounded:
   air_dash_used = true

 if slide_buffer_left > 0.0 and grounded and dash_left <= 0.0 and slide_wait <= 0.0:
  if horizontal.length() >= tuning.slide_min_speed:
   slide_left = tuning.slide_duration
   slide_wait = tuning.slide_cooldown
   slide_buffer_left = 0.0
   horizontal = horizontal.normalized() * minf(tuning.momentum_cap, maxf(tuning.slide_speed, horizontal.length() + tuning.slide_boost))
   carried_momentum = true

 var sliding := slide_left > 0.0
 var ramp_up_speed: float = maxf(0.0, -normal.dot(horizontal) / maxf(normal.y, 0.1)) if on_ramp else 0.0
 var jumping := jump_left > 0.0 and coyote_left > 0.0
 if jumping:
  step_grace = 0.0
  var height := tuning.slide_jump_height if sliding else tuning.jump_height
  var ramp_boost := minf(ramp_up_speed * tuning.ramp_jump_transfer, tuning.ramp_jump_boost_cap) if sliding else 0.0
  velocity.y = sqrt(2.0 * tuning.gravity * height) + 0.5 * tuning.gravity * delta + ramp_boost
  if not sliding and not carried_momentum and wish.length_squared() > 0.01:
   horizontal = wish * tuning.ground_speed
  slide_left = 0.0
  jump_left = 0.0
  coyote_left = 0.0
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
  # Slide heading follows earned travel, not unrestricted camera steering.
  var slope_force := Vector3.DOWN.slide(normal) * tuning.gravity * tuning.slide_slope_force
  var downhill := on_ramp and slope_force.dot(horizontal) > 0.5
  if downhill:
   horizontal += Vector3(slope_force.x, 0.0, slope_force.z) * delta
  var speed := maxf(0.0, horizontal.length() - tuning.slide_friction * delta)
  var direction := horizontal.normalized()
  if wish.length_squared() > 0.01 and direction.length_squared() > 0.01:
   var turn := direction.signed_angle_to(wish.normalized(), Vector3.UP)
   var limit := deg_to_rad(tuning.slide_steering) * delta
   direction = direction.rotated(Vector3.UP, clampf(turn, -limit, limit))
  horizontal = (direction * speed).limit_length(tuning.momentum_cap)
  slide_left = maxf(0.0, slide_left - delta)
  if downhill and speed > tuning.ground_speed:
   slide_left = maxf(slide_left, 0.1)
  if speed < tuning.slide_min_speed:
   slide_left = 0.0
 elif grounded:
  if wish.length_squared() < 0.001:
   # Firm stops apply to walking, not to an active slide.
   horizontal = Vector3.ZERO
   carried_momentum = false
   ground_carry_left = 0.0
  else:
   var target_speed := tuning.crouch_speed if crouch_held else tuning.ground_speed
   var speed := horizontal.length()
   if not carried_momentum or crouch_held or speed <= target_speed:
    speed = move_toward(minf(speed, target_speed), target_speed, tuning.ground_acceleration * delta)
   elif ground_carry_left <= 0.0:
    speed = move_toward(speed, target_speed, tuning.momentum_ground_drag * delta)
   horizontal = wish.normalized() * speed
   carried_momentum = carried_momentum and speed > target_speed + 0.01
 else:
  horizontal = _air_move(horizontal, wish, delta)

 velocity.x = horizontal.x
 velocity.z = horizontal.z
 _set_crouched(not jumping and grounded and (slide_left > 0.0 or crouch_held))
 if grounded and not jumping:
  _try_step(horizontal * delta)
 move_and_slide()
 # Walking stays grounded normally; only an active slide transfers the ramp tangent.
 if on_ramp and not is_on_floor() and not jumping:
  if sliding and not is_on_ceiling():
   velocity.y = clampf(maxf(velocity.y, ramp_up_speed), 0.0, tuning.ramp_glide_lift_cap)
  elif velocity.y > 0.0:
   velocity.y = 0.0
 if not is_on_floor() and step_grace <= 0.0:
  slide_left = 0.0

func _air_move(horizontal: Vector3, wish: Vector3, delta: float) -> Vector3:
 if wish.length_squared() < 0.001:
  return horizontal
 var speed := horizontal.length()
 if speed < 0.1:
  return wish * minf(tuning.ground_speed, tuning.air_acceleration * delta)
 var direction := horizontal / speed
 var turn := direction.signed_angle_to(wish.normalized(), Vector3.UP)
 var limit := deg_to_rad(tuning.air_turn_rate) * delta
 direction = direction.rotated(Vector3.UP, clampf(turn, -limit, limit))
 # Steering changes heading without discarding a slide-jump's speed.
 if not carried_momentum:
  speed = move_toward(speed, tuning.ground_speed, tuning.air_acceleration * delta)
 return direction * minf(speed, maxf(tuning.momentum_cap, tuning.dash_speed) if carried_momentum else tuning.air_cap)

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
 ground_carry_left = 0.0
 was_grounded = false
 step_rise = 0.0
 step_grace = 0.0
 _set_crouched(false)
