class_name MovementBody
extends CharacterBody3D

var tuning: MovementTuning = preload("res://resources/movement.tres")
var collider: CollisionShape3D
var dash_left: float = 0.0
var dash_wait: float = 0.0
var slide_left: float = 0.0
var jump_left: float = 0.0
var coyote_left: float = 0.0
var air_dash_used: bool = false
var dash_direction := Vector3.FORWARD
var crouched: bool = false

func _ready() -> void:
 collider = CollisionShape3D.new()
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.3
 capsule.height = 1.8
 collider.shape = capsule
 collider.position.y = 0.9
 add_child(collider)
 floor_snap_length = 0.25
 floor_max_angle = deg_to_rad(46.0)

# Input is a command, independent of input devices or frame rendering.
# Network prediction/reconciliation will consume this interface in Milestone 2.
func simulate(command: Dictionary, delta: float) -> void:
 var grounded := is_on_floor()
 dash_wait = maxf(0.0, dash_wait - delta)
 jump_left = maxf(0.0, jump_left - delta)
 coyote_left = tuning.coyote_time if grounded else maxf(0.0, coyote_left - delta)
 if grounded:
  air_dash_used = false
 if command.get("jump", false):
  jump_left = tuning.jump_buffer
 var axis: Vector2 = command.get("move", Vector2.ZERO)
 var wish := basis * Vector3(axis.x, 0.0, axis.y)
 wish.y = 0.0
 wish = wish.limit_length(1.0)
 if command.get("dash", false) and dash_wait <= 0.0 and (grounded or not air_dash_used):
  dash_direction = wish.normalized() if wish.length_squared() > 0.01 else -basis.z
  dash_left = tuning.dash_duration
  dash_wait = tuning.dash_cooldown
  slide_left = 0.0
  if not grounded:
   air_dash_used = true
 if command.get("slide", false) and grounded and dash_left <= 0.0:
  var horizontal := Vector3(velocity.x, 0.0, velocity.z)
  if horizontal.length() > 3.0:
   slide_left = tuning.slide_duration
   horizontal = horizontal.normalized() * maxf(tuning.slide_speed, horizontal.length())
   velocity.x = horizontal.x
   velocity.z = horizontal.z
 slide_left = maxf(0.0, slide_left - delta)
 _set_crouched(slide_left > 0.0)
 if jump_left > 0.0 and coyote_left > 0.0:
  velocity.y = sqrt(2.0 * tuning.gravity * tuning.jump_height)
  jump_left = 0.0
  coyote_left = 0.0
  slide_left = 0.0
  grounded = false
 if not grounded:
  velocity.y -= tuning.gravity * delta
 if dash_left > 0.0:
  velocity.x = dash_direction.x * tuning.dash_speed
  velocity.z = dash_direction.z * tuning.dash_speed
  dash_left = maxf(0.0, dash_left - delta)
  if dash_left < 0.000001:
   dash_left = 0.0
 elif slide_left > 0.0:
  var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(Vector3.ZERO, tuning.slide_friction * delta)
  velocity.x = horizontal.x
  velocity.z = horizontal.z
 else:
  var horizontal := Vector3(velocity.x, 0.0, velocity.z)
  if grounded:
   var rate := tuning.ground_acceleration if wish.length_squared() > 0.0 else tuning.ground_friction
   horizontal = horizontal.move_toward(wish * tuning.ground_speed, rate * delta)
  else:
   horizontal = (horizontal + wish * tuning.air_acceleration * delta).limit_length(tuning.air_cap)
  velocity.x = horizontal.x
  velocity.z = horizontal.z
 move_and_slide()

func _set_crouched(value: bool) -> void:
 if value == crouched:
  return
 if not value:
  var query := PhysicsShapeQueryParameters3D.new()
  var standing := CapsuleShape3D.new()
  standing.radius = 0.3
  standing.height = 1.8
  query.shape = standing
  query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 0.9)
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
 jump_left = 0.0
 coyote_left = 0.0
 air_dash_used = false
 _set_crouched(false)
