extends SceneTree

var failures: int = 0

func _initialize() -> void:
 run.call_deferred()

func check(condition: bool, description: String) -> void:
 print("PASS " if condition else "FAIL ", description)
 if not condition:
  failures += 1

func run() -> void:
 var world := Node3D.new()
 root.add_child(world)
 var floor_body := StaticBody3D.new()
 var floor_shape := CollisionShape3D.new()
 var box := BoxShape3D.new()
 box.size = Vector3(100, 1, 100)
 floor_shape.shape = box
 floor_body.position.y = -0.5
 floor_body.add_child(floor_shape)
 world.add_child(floor_body)
 var body := MovementBody.new()
 world.add_child(body)
 body.reset_at(Vector3(0, 0.01, 0))
 await physics_frame
 for i in range(10):
  body.simulate({}, 1.0 / 60.0)
  await physics_frame
 for i in range(60):
  body.simulate({"move": Vector2(0, -1)}, 1.0 / 60.0)
  await physics_frame
 check(absf(Vector2(body.velocity.x, body.velocity.z).length() - 7.0) < 0.01, "ground speed 7 m/s")
 for i in range(60):
  body.simulate({"move": Vector2(1, -1).normalized()}, 1.0 / 60.0)
  await physics_frame
 check(Vector2(body.velocity.x, body.velocity.z).length() < 7.01, "no diagonal speed boost")
 var base_y := body.position.y
 var apex := base_y
 for i in range(80):
  body.simulate({"jump": i == 0}, 1.0 / 60.0)
  apex = maxf(apex, body.position.y)
  await physics_frame
 print("MEASURE jump apex m: ", apex - base_y)
 check(absf(apex - base_y - 1.3) / 1.3 < 0.05, "jump apex within 5 percent")
 body.reset_at(Vector3.ZERO)
 await physics_frame
 for i in range(5):
  body.simulate({}, 1.0 / 60.0)
  await physics_frame
 var dash_start := body.position
 for i in range(9):
  body.simulate({"dash": i == 0}, 1.0 / 60.0)
  await physics_frame
 var distance := body.position.distance_to(dash_start)
 print("MEASURE dash distance m: ", distance)
 check(absf(distance - 2.4) < 0.12, "dash travels 2.4m in 9 ticks")
 var wall := StaticBody3D.new()
 var wall_shape := CollisionShape3D.new()
 var wall_box := BoxShape3D.new()
 wall_box.size = Vector3(5, 4, 0.1)
 wall_shape.shape = wall_box
 wall.add_child(wall_shape)
 wall.position = Vector3(0, 1, -1)
 world.add_child(wall)
 body.reset_at(Vector3.ZERO)
 await physics_frame
 for i in range(12):
  body.simulate({"dash": i == 0}, 1.0 / 60.0)
  await physics_frame
 check(body.position.z > -0.66, "dash cannot tunnel through thin static wall")
 body.reset_at(Vector3.ZERO)
 check(body.velocity == Vector3.ZERO and body.dash_wait == 0 and body.slide_left == 0, "respawn clears movement state")
 world.queue_free()
 await process_frame
 quit(failures)
