extends StaticBody3D

var hits: int = 0
var restore_left: float = 0.0
var mesh: MeshInstance3D

func _ready() -> void:
 var shape := BoxShape3D.new()
 shape.size = Vector3(0.65, 1.3, 0.2)
 var collision := CollisionShape3D.new()
 collision.shape = shape
 add_child(collision)
 mesh = MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = shape.size
 mesh.mesh = box
 var material := StandardMaterial3D.new()
 material.albedo_color = Color("ad593d")
 mesh.material_override = material
 add_child(mesh)

func take_hit() -> void:
 if restore_left > 0.0:
  return
 hits += 1
 mesh.scale = Vector3(1.0, 1.0 - hits * 0.08, 1.0)
 if hits >= 5:
  mesh.hide()
  collision_layer = 0
  restore_left = 2.0

func _physics_process(delta: float) -> void:
 if restore_left <= 0.0:
  return
 restore_left -= delta
 if restore_left <= 0.0:
  hits = 0
  collision_layer = 1
  mesh.scale = Vector3.ONE
  mesh.show()
