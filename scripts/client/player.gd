extends MovementBody

var camera: Camera3D
var paused: bool = false
var pitch: float = 0.0
var ammo: int = 30
var reload_left: float = 0.0
var shot_wait: float = 0.0
var hit_left: float = 0.0
var view: Node3D

func _ready() -> void:
 super._ready()
 camera = Camera3D.new()
 camera.position.y = 1.62
 camera.near = 0.04
 camera.keep_aspect = Camera3D.KEEP_HEIGHT
 add_child(camera)
 camera.current = true
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseMotion and not paused:
  rotate_y(-event.relative.x * Preferences.sensitivity)
  pitch = clampf(pitch - event.relative.y * Preferences.sensitivity, -1.5, 1.5)
  camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
 if paused:
  return
 var command := {
  "move": Input.get_vector("left", "right", "forward", "back"),
  "jump": Input.is_action_just_pressed("jump"),
  "dash": Input.is_action_just_pressed("dash"),
  "slide": Input.is_action_just_pressed("slide")
 }
 simulate(command, delta)
 camera.position.y = move_toward(camera.position.y, 0.85 if crouched else 1.62, delta * 7.0)
 camera.fov = Preferences.vertical_fov
 shot_wait = maxf(0.0, shot_wait - delta)
 hit_left = maxf(0.0, hit_left - delta)
 if reload_left > 0.0:
  reload_left = maxf(0.0, reload_left - delta)
  if reload_left <= 0.0:
   ammo = 30
 elif Input.is_action_just_pressed("reload") and ammo < 30:
  reload_left = 1.6
 elif Input.is_action_pressed("fire") and shot_wait <= 0.0 and ammo > 0:
  _fire()
 if global_position.y < -8.0 or Input.is_action_just_pressed("reset"):
  respawn()

func _fire() -> void:
 ammo -= 1
 shot_wait = 0.1
 var start := camera.global_position
 var end := start - camera.global_basis.z * 120.0
 var query := PhysicsRayQueryParameters3D.create(start, end)
 query.exclude = [get_rid()]
 var result := get_world_3d().direct_space_state.intersect_ray(query)
 if not result.is_empty() and result.collider.has_method("take_hit"):
  result.collider.take_hit()
  hit_left = 0.12

func respawn() -> void:
 reset_at(Vector3(0.0, 0.05, 10.0))
 rotation = Vector3.ZERO
 pitch = 0.0
 camera.rotation = Vector3.ZERO
 camera.position.y = 1.62
 ammo = 30
 reload_left = 0.0
 shot_wait = 0.0
 hit_left = 0.0
