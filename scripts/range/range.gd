extends Node3D

var materials: Dictionary = {}

func _ready() -> void:
 for surface in ["concrete", "brick", "steel", "wood"]:
  var material := StandardMaterial3D.new()
  material.albedo_texture = load("res://assets/game/surfaces/%s.png" % surface)
  material.roughness = 1.0
  material.uv1_triplanar = true
  material.uv1_world_triplanar = true
  material.uv1_scale = Vector3.ONE * 0.55
  material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  materials[surface] = material
 var environment := WorldEnvironment.new()
 var settings := Environment.new()
 settings.background_mode = Environment.BG_COLOR
 settings.background_color = Color("7e898e")
 settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 settings.ambient_light_color = Color("b6b4a2")
 settings.ambient_light_energy = 0.65
 environment.environment = settings
 add_child(environment)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-55.0, -25.0, 0.0)
 sun.light_color = Color("fff1d3")
 sun.light_energy = 1.1
 sun.shadow_enabled = true
 add_child(sun)
 block(Vector3(0, -0.5, 0), Vector3(40, 1, 36), Color("77766b"))
 block(Vector3(-20, 2, 0), Vector3(1, 4, 36), Color("a29a7c"))
 block(Vector3(20, 2, 0), Vector3(1, 4, 36), Color("a29a7c"))
 block(Vector3(0, 2, -18), Vector3(40, 4, 1), Color("a29a7c"))
 block(Vector3(0, 2, 18), Vector3(40, 4, 1), Color("a29a7c"))
 for i in range(1, 9):
  block(Vector3(-11, i * 0.12, 4 - i * 0.55), Vector3(3.5, i * 0.24, 0.55), Color("8a897a"))
 block(Vector3(-11, 0.96, -3), Vector3(3.5, 1.92, 5), Color("8a897a"))
 add_ramp(Vector3(11, 0, -2))
 block(Vector3(11, 0.8, -8), Vector3(4, 1.6, 5), Color("8a897a"))
 # Rough depot dressing made from original primitives and authored tiling surfaces.
 for x in [-14.0, -7.0, 0.0, 7.0, 14.0]:
  block(Vector3(x, 0.08, -17.3), Vector3(0.16, 0.16, 1.0), Color("5b655a"))
 block(Vector3(-19.4, 1.45, 4), Vector3(0.16, 2.9, 2), Color("5b655a"))
 for z in [-10.0, 2.0, 12.0]:
  block(Vector3(19.4, 1.8, z), Vector3(0.12, 1.2, 2), Color("5b655a"))
 for x in [-17.0, 16.5]:
  block(Vector3(x, 0.65, -12), Vector3(1.4, 1.3, 1.4), Color("70583e"))
 for x in [-5.0, 5.0]:
  block(Vector3(x, 0.8, -4), Vector3(2, 1.6, 2), Color("5b655a"))
 # A low tunnel tests slide clearance and safe standing under ceilings.
 block(Vector3(11, 1.45, 8), Vector3(4, 0.5, 6), Color("6b6e66"))
 block(Vector3(8.7, 0.8, 8), Vector3(0.5, 1.6, 6), Color("6b6e66"))
 block(Vector3(13.3, 0.8, 8), Vector3(0.5, 1.6, 6), Color("6b6e66"))
 for x in [-6.0, -3.0, 0.0, 3.0, 6.0]:
  var target := StaticBody3D.new()
  target.set_script(preload("res://scripts/range/target.gd"))
  target.position = Vector3(x, 1.2, -13)
  add_child(target)
 sign_at("DASHING / MOVEMENT RANGE", Vector3(0, 3.1, -17.4))
 sign_at("STAIRS", Vector3(-11, 3.1, -6))
 sign_at("RAMP", Vector3(11, 3.1, -6))
 sign_at("SLIDE", Vector3(11, 2.2, 5))

func block(at: Vector3, size: Vector3, color: Color) -> StaticBody3D:
 var body := StaticBody3D.new()
 body.position = at
 var shape := BoxShape3D.new()
 shape.size = size
 var collision := CollisionShape3D.new()
 collision.shape = shape
 body.add_child(collision)
 var mesh := MeshInstance3D.new()
 var box := BoxMesh.new()
 box.size = size
 mesh.mesh = box
 var surface := "concrete"
 if color == Color("a29a7c"):
  surface = "brick"
 elif color == Color("5b655a") or color == Color("6b6e66"):
  surface = "steel"
 elif color == Color("70583e"):
  surface = "wood"
 mesh.material_override = materials[surface]
 body.add_child(mesh)
 add_child(body)
 return body

func sign_at(words: String, at: Vector3) -> void:
 var label := Label3D.new()
 label.text = words
 label.position = at
 label.font_size = 48
 label.pixel_size = 0.008
 label.modulate = Color("f1e5bb")
 add_child(label)

func add_ramp(at: Vector3) -> void:
 # Solid wedge: flush with the floor at its toe and the landing at its top.
 var points := PackedVector3Array([Vector3(-2,0,3.5),Vector3(2,0,3.5),Vector3(-2,0,-3.5),Vector3(2,0,-3.5),Vector3(-2,1.6,-3.5),Vector3(2,1.6,-3.5)])
 var body := StaticBody3D.new()
 body.position = at
 var shape := ConvexPolygonShape3D.new()
 shape.points = points
 var collision := CollisionShape3D.new()
 collision.shape = shape
 body.add_child(collision)
 var surface := SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for face in [[0,4,5],[0,5,1],[0,2,4],[1,5,3],[2,3,5],[2,5,4],[0,1,3],[0,3,2]]:
  for index in face:
   surface.add_vertex(points[index])
 surface.generate_normals()
 var mesh := MeshInstance3D.new()
 mesh.mesh = surface.commit()
 mesh.material_override = materials["concrete"]
 body.add_child(mesh)
 add_child(body)
