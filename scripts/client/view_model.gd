extends Node3D

var assembly: Node3D
var arms: Node3D
var skeleton: Skeleton3D
var animation: AnimationPlayer
var weapon_mesh: Node3D
var flash: MeshInstance3D
var slot: int = -1
var kick: float = 0.0
var flash_left: float = 0.0
var equip_left: float = 0.0

func _ready() -> void:
 assembly = Node3D.new()
 add_child(assembly)
 arms = preload("res://assets/game/arms_runtime.glb").instantiate()
 assembly.add_child(arms)
 arms.rotation.y = PI
 arms.scale = Vector3.ONE * 1.15
 arms.position = Vector3(0.0, -1.743155 * 1.15, -0.18)
 skeleton = arms.find_children("*", "Skeleton3D", true, false)[0]
 animation = arms.find_children("*", "AnimationPlayer", true, false)[0]
 animation.active = false
 var material := StandardMaterial3D.new()
 material.albedo_texture = preload("res://assets/game/gloves.png")
 material.roughness = 1.0
 material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 for mesh: MeshInstance3D in arms.find_children("*", "MeshInstance3D", true, false):
  mesh.material_override = material
  mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 flash = MeshInstance3D.new()
 var sphere := SphereMesh.new()
 sphere.radius = 0.022
 sphere.height = 0.11
 flash.mesh = sphere
 var glow := StandardMaterial3D.new()
 glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 glow.albedo_color = Color(1.0, 0.73, 0.29)
 flash.material_override = glow
 assembly.add_child(flash)
 flash.hide()
 equip(0)

func equip(new_slot: int) -> void:
 if slot == new_slot:
  return
 slot = new_slot
 if is_instance_valid(weapon_mesh):
  assembly.remove_child(weapon_mesh)
  weapon_mesh.queue_free()
 arms.visible = slot != 3
 flash.hide()
 if slot == 3:
  return
 if slot < 2:
  weapon_mesh = load("res://assets/game/%s.glb" % ("rifle" if slot == 0 else "pistol")).instantiate()
 else:
  weapon_mesh = _knife()
 assembly.add_child(weapon_mesh)
 weapon_mesh.position = Vector3(0.23, -0.22, -0.58) if slot == 0 else Vector3(0.23, -0.22, -0.43)
 if slot == 2:
  weapon_mesh.position = Vector3(0.27, -0.21, -0.39)
  weapon_mesh.rotation.x = deg_to_rad(-25.0)
 for mesh: MeshInstance3D in weapon_mesh.find_children("*", "MeshInstance3D", true, false):
  mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 _pose_hands()
 flash.position = Vector3(0.23, -0.15, -1.02) if slot == 0 else Vector3(0.23, -0.17, -0.54)
 equip_left = 0.15

func _pose_hands() -> void:
 # Reuse the author's finger curl; solve upper/lower arms to our own grips.
 animation.active = true
 animation.play("grab_R")
 animation.advance(0.55)
 skeleton.force_update_all_bone_transforms()
 var right: Dictionary = {}
 for i in range(skeleton.get_bone_count()):
  if skeleton.get_bone_name(i).ends_with("_R"):
   right[i] = skeleton.get_bone_pose(i)
 animation.play("grab_L")
 animation.advance(0.55)
 skeleton.force_update_all_bone_transforms()
 animation.stop(true)
 animation.active = false
 for i in right:
  skeleton.set_bone_pose(i, right[i])
 skeleton.force_update_all_bone_transforms()
 var right_grip := Vector3(-0.20, 1.50, 0.18)
 var left_grip := Vector3(-0.19, 1.49, 0.36) if slot == 0 else Vector3(-0.18, 1.49, 0.19)
 if slot == 2:
  right_grip = Vector3(-0.235, 1.51, 0.18)
  left_grip = Vector3(0.30, 1.28, 0.05)
 _solve_arm("R", right_grip, Vector3(-0.5, 1.15, 0.1))
 _solve_arm("L", left_grip, Vector3(0.4, 1.12, 0.2))

func _solve_arm(side: String, target: Vector3, bend_hint: Vector3) -> void:
 var upper := skeleton.find_bone("upper_arm_" + side)
 var lower := skeleton.find_bone("forearm_" + side)
 var hand := skeleton.find_bone("hand_" + side)
 var shoulder := skeleton.get_bone_global_pose(upper).origin
 var elbow := skeleton.get_bone_global_pose(lower).origin
 var wrist := skeleton.get_bone_global_pose(hand).origin
 var length_a := shoulder.distance_to(elbow)
 var length_b := elbow.distance_to(wrist)
 var direction := (target - shoulder).normalized()
 var distance := clampf(shoulder.distance_to(target), 0.05, length_a + length_b - 0.001)
 target = shoulder + direction * distance
 var along := (length_a * length_a - length_b * length_b + distance * distance) / (2.0 * distance)
 var perpendicular := (bend_hint - shoulder).slide(direction).normalized()
 var new_elbow := shoulder + direction * along + perpendicular * sqrt(maxf(0.0, length_a * length_a - along * along))
 _point_bone(upper, lower, new_elbow)
 _point_bone(lower, hand, target)
 var hand_pose := skeleton.get_bone_global_pose(hand)
 hand_pose.basis = Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)) if side == "R" else Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
 skeleton.set_bone_global_pose(hand, hand_pose)
 skeleton.force_update_all_bone_transforms()

func _point_bone(bone: int, child: int, destination: Vector3) -> void:
 var pose := skeleton.get_bone_global_pose(bone)
 var from := (skeleton.get_bone_global_pose(child).origin - pose.origin).normalized()
 var to := (destination - pose.origin).normalized()
 pose.basis = Basis(Quaternion(from, to)) * pose.basis
 skeleton.set_bone_global_pose(bone, pose)
 skeleton.force_update_all_bone_transforms()

func animate(delta: float, reloading: bool, reload_fraction: float, sliding: bool) -> void:
 kick = move_toward(kick, 0.0, delta * 9.0)
 flash_left = maxf(0.0, flash_left - delta)
 equip_left = maxf(0.0, equip_left - delta)
 flash.visible = flash_left > 0.0 and slot < 2
 var reload_dip := sin(reload_fraction * PI) if reloading else 0.0
 assembly.position = Vector3(0.0, -reload_dip * 0.18 - equip_left - (0.035 if sliding else 0.0), kick * 0.025)
 assembly.rotation = Vector3(kick * 0.04 - reload_dip * 0.55, 0.0, -reload_dip * 0.2)
 if slot == 2:
  assembly.rotation.x -= kick * 0.85

func attack() -> void:
 kick = 1.0
 flash_left = 0.045 if slot < 2 else 0.0

func _knife() -> Node3D:
 var node := Node3D.new()
 var handle := MeshInstance3D.new()
 var grip := CylinderMesh.new()
 grip.top_radius = 0.019
 grip.bottom_radius = 0.022
 grip.height = 0.12
 grip.radial_segments = 8
 handle.mesh = grip
 var dark := StandardMaterial3D.new()
 dark.albedo_color = Color("30332d")
 dark.roughness = 1.0
 handle.material_override = dark
 node.add_child(handle)
 var blade := MeshInstance3D.new()
 var points := PackedVector3Array([Vector3(-0.023,0.06,0),Vector3(0.023,0.06,0),Vector3(0.016,0.22,0),Vector3(0,0.30,0),Vector3(-0.016,0.22,0),Vector3(0,0.15,0.007)])
 var surface := SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for face in [[0,1,5],[1,2,5],[2,3,5],[3,4,5],[4,0,5]]:
  for index in face:
   surface.add_vertex(points[index])
 surface.generate_normals()
 blade.mesh = surface.commit()
 var metal := StandardMaterial3D.new()
 metal.albedo_color = Color("696f69")
 metal.roughness = 0.85
 metal.cull_mode = BaseMaterial3D.CULL_DISABLED
 blade.material_override = metal
 node.add_child(blade)
 return node
