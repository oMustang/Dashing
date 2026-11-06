extends MovementBody

var camera: Camera3D
var paused: bool = false
var pitch: float = 0.0
var yaw: float = 0.0
var eye_height: float = 1.62
var hit_left: float = 0.0
var view: Node3D
var inventory := Loadout.new()
var stair_camera_offset: float = 0.0
var effects: Node3D

func _ready() -> void:
 super._ready()
 camera = Camera3D.new()
 camera.position.y = 1.62
 camera.top_level = true
 camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
 camera.near = 0.035
 camera.keep_aspect = Camera3D.KEEP_HEIGHT
 add_child(camera)
 camera.current = true
 effects = Node3D.new()
 effects.set_script(preload("res://scripts/client/combat_fx.gd"))
 add_child(effects)
 view = Node3D.new()
 view.set_script(preload("res://scripts/client/view_model.gd"))
 camera.add_child(view)
 Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
 if paused:
  return
 if event is InputEventMouseMotion:
  yaw -= event.relative.x * Preferences.sensitivity
  pitch = clampf(pitch - event.relative.y * Preferences.sensitivity, -1.5, 1.5)
 if event is InputEventMouseButton and event.pressed:
  if event.button_index == MOUSE_BUTTON_WHEEL_UP:
   select_slot(posmod(inventory.selected - 1, 4))
  elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
   select_slot((inventory.selected + 1) % 4)
 for slot in range(4):
  if event.is_action_pressed("slot_%d" % (slot + 1)):
   select_slot(slot)

func select_slot(slot: int) -> void:
 if inventory.select(slot):
  view.equip(slot)

func _physics_process(delta: float) -> void:
 if paused:
  return
 rotation.y = yaw
 var command := {
  "move": Input.get_vector("left", "right", "forward", "back"),
  "jump": Input.is_action_just_pressed("jump"),
  "dash": Input.is_action_just_pressed("dash"),
  "slide": Input.is_action_just_pressed("slide"),
  "crouch": Input.is_action_pressed("slide")
 }
 simulate(command, delta)
 stair_camera_offset = maxf(stair_camera_offset - step_rise, -tuning.step_height * 2.0)
 inventory.tick(delta)
 hit_left = maxf(0.0, hit_left - delta)
 if Input.is_action_just_pressed("reload"):
  inventory.reload()
 var fire := Input.is_action_pressed("fire") if inventory.weapon().automatic else Input.is_action_just_pressed("fire")
 if fire and inventory.attack():
  _attack()
 if global_position.y < -8.0 or Input.is_action_just_pressed("reset"):
  respawn()

func _process(delta: float) -> void:
 if paused:
  return
 # Render position between physics ticks; sample look directly, without mouse lag.
 stair_camera_offset = move_toward(stair_camera_offset, 0.0, delta * 2.8)
 eye_height = move_toward(eye_height, (0.85 if crouched else 1.62) + stair_camera_offset, delta * 5.5)
 camera.global_position = get_global_transform_interpolated().origin + Vector3.UP * eye_height
 camera.global_rotation = Vector3(pitch, yaw, 0.0)
 camera.fov = Preferences.vertical_fov
 var reload_fraction := 1.0 - inventory.reload_left / maxf(inventory.weapon().reload, 0.001)
 view.animate(delta, inventory.reload_left > 0.0, reload_fraction, slide_left > 0.0, inventory.reload_stage)

func _attack() -> void:
 view.attack()
 effects.shot(camera, inventory.selected)
 var start := camera.global_position
 var pellets: int = inventory.weapon().get("pellets", 1)
 for pellet in range(pellets):
  var direction := -camera.global_basis.z
  if pellets > 1:
   direction = (direction + camera.global_basis.x * randf_range(-0.055, 0.055) + camera.global_basis.y * randf_range(-0.055, 0.055)).normalized()
  var end: Vector3 = start + direction * inventory.weapon().range
  var query := PhysicsRayQueryParameters3D.create(start, end)
  query.exclude = [get_rid()]
  var result := get_world_3d().direct_space_state.intersect_ray(query)
  if not result.is_empty():
   effects.impact(result.position, result.normal)
   if result.collider.has_method("take_hit"):
    result.collider.take_hit(inventory.weapon().damage)
    hit_left = 0.12
func respawn() -> void:
 reset_at(Vector3(0.0, 0.05, 10.0))
 rotation = Vector3.ZERO
 pitch = 0.0
 yaw = 0.0
 reset_physics_interpolation()
 eye_height = 1.62
 camera.rotation = Vector3.ZERO
 camera.global_position = global_position + Vector3.UP * 1.62
 stair_camera_offset = 0.0
 inventory.reset()
 view.equip(0)
 hit_left = 0.0
