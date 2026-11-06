extends StaticBody3D

var health: int = 100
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

func take_hit(damage: int = 20) -> void:
 if restore_left > 0.0:
  return
 health = maxi(0, health - damage)
 mesh.scale = Vector3(1.0, 0.6 + health * 0.004, 1.0)
 if health <= 0:
  mesh.hide()
  collision_layer = 0
  restore_left = 2.0

func _physics_process(delta: float) -> void:
 if restore_left <= 0.0:
  return
 restore_left -= delta
 if restore_left <= 0.0:
  health = 100
  collision_layer = 1
  mesh.scale = Vector3.ONE
  mesh.show()
