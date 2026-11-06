extends Node3D

const SHELLS = preload("res://assets/game/retro/extras/projectiles.glb")
const DEBRIS = preload("res://assets/game/retro/extras/wallhit_debris.glb")
var pieces: Dictionary = {}

func _ready() -> void:
 for scene in [SHELLS, DEBRIS]:
  var instance: Node3D = scene.instantiate()
  for mesh: MeshInstance3D in instance.find_children("*", "MeshInstance3D", true, false):
   pieces[String(mesh.name)] = mesh.mesh
  instance.free()

func shot(camera: Camera3D, slot: int) -> void:
 var shell: String = ["5.56mm_Shell_Mesh", "9mm_Shell_Mesh", "BuckShot_Shell_Mesh", "9mm_Shell_Mesh"][slot]
 _piece(shell, camera.to_global(Vector3(0.16, -0.16, -0.35)), camera.global_basis.x * randf_range(0.5, 1.1) + Vector3.UP * 0.6, 0.055 if slot == 2 else 0.035, 0.7)

func impact(point: Vector3, normal: Vector3) -> void:
 for i in range(3):
  _piece("Debris0%d" % (i + 1), point + normal * 0.015, normal * randf_range(0.3, 0.9) + Vector3(randf_range(-0.4, 0.4), randf_range(0.0, 0.6), randf_range(-0.4, 0.4)), 0.025, 0.45)

func _piece(key: String, origin: Vector3, velocity: Vector3, size: float, lifetime: float, material: Material = null) -> void:
 if not pieces.has(key):
  return
 var body := Node3D.new()
 var mesh := MeshInstance3D.new()
 mesh.mesh = pieces[key]
 mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 if material != null:
  mesh.material_override = material
 var bounds := mesh.mesh.get_aabb()
 mesh.scale = Vector3.ONE * size / maxf(bounds.size[bounds.size.max_axis_index()], 0.001)
 mesh.position = -bounds.get_center() * mesh.scale
 body.add_child(mesh)
 add_child(body)
 body.global_position = origin
 var tween := create_tween()
 tween.tween_method(func(t: float):
  body.global_position = origin + velocity * t + Vector3.DOWN * 1.5 * t * t
  body.rotation = Vector3(t * 6.0, t * 4.0, 0.0)
  if material != null:
   body.scale = Vector3.ONE * (1.0 + t * 3.0)
 , 0.0, lifetime, lifetime)
 tween.tween_callback(body.queue_free)
