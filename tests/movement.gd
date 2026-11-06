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
 # Release/reversal must be firm even after high-speed travel.
 body.reset_at(Vector3(10,0.01,3))
 await physics_frame
 for i in range(10):
  body.simulate({"move": Vector2(0,-1)},1.0/60.0)
  await physics_frame
 body.simulate({},1.0/60.0)
 check(Vector2(body.velocity.x,body.velocity.z).length() < 0.001,"walking stops on release without drifting")
 body.simulate({"move": Vector2(1,0)},1.0/60.0)
 body.simulate({"move": Vector2(-1,0)},1.0/60.0)
 check(body.velocity.x < 0 and absf(body.velocity.z) < 0.001,"ground direction reverses without lateral drift")
 for i in range(1,9):
  add_box(world,Vector3(10,i*0.12,1-i*0.55),Vector3(3,i*0.24,0.55))
 body.reset_at(Vector3(10,0.01,2))
 await physics_frame
 var top := 0.0
 for i in range(70):
  body.simulate({"move":Vector2(0,-1)},1.0/60.0)
  top = maxf(top,body.position.y)
  await physics_frame
 print("MEASURE stair climb height: ",top," z: ",body.position.z)
 check(top > 1.8 and body.position.z < -3.0,"walks up eight 24cm steps without jumping")
 body.reset_at(Vector3(0,0.01,4))
 await physics_frame
 for i in range(10):
  body.simulate({"move":Vector2(0,-1)},1.0/60.0)
  await physics_frame
 body.simulate({"slide":true,"move":Vector2(0,-1)},1.0/60.0)
 await physics_frame
 var slide_speed := Vector2(body.velocity.x,body.velocity.z).length()
 body.simulate({"jump":true,"move":Vector2(0,-1)},1.0/60.0)
 await physics_frame
 check(Vector2(body.velocity.x,body.velocity.z).length() >= slide_speed-0.05 and body.velocity.y > 0,"slide-jump preserves speed")
 var ramp := add_box(world,Vector3(20,1,0),Vector3(4,0.3,7))
 ramp.rotation.x = deg_to_rad(16)
 body.reset_at(Vector3(20,3,-2))
 await physics_frame
 for i in range(90):
  body.simulate({},1.0/60.0)
  await physics_frame
 body.velocity = Vector3(0,0,9)
 var fastest := 0.0
 for i in range(30):
  body.simulate({"slide":i==0,"move":Vector2(0,1)},1.0/60.0)
  fastest = maxf(fastest,Vector2(body.velocity.x,body.velocity.z).length())
  await physics_frame
 print("MEASURE downhill speed: ",fastest)
 check(fastest > 10.5,"downhill slope builds speed beyond entry boost")
 body.reset_at(Vector3(20,3,2))
 await physics_frame
 for i in range(90):
  body.simulate({},1.0/60.0)
  await physics_frame
 body.velocity = Vector3(0,0,-16)
 var launch_y := 0.0
 for i in range(35):
  body.simulate({"slide":i==0,"move":Vector2(0,-1)},1.0/60.0)
  if not body.is_on_floor():
   launch_y = maxf(launch_y,body.velocity.y)
  await physics_frame
 print("MEASURE ramp exit vertical speed: ",launch_y)
 check(launch_y > 1.0,"uphill slide leaves ramp with upward tangent momentum")
 # Descending should remain grounded, and overhead clearance must prevent stepping.
 body.reset_at(Vector3(10,1.93,-3.4))
 await physics_frame
 for i in range(80):
  body.simulate({"move":Vector2(0,1)},1.0/60.0)
  await physics_frame
 check(body.position.y < 0.03 and body.is_on_floor(),"walks back down staircase to floor")
 add_box(world,Vector3(30,0.12,0),Vector3(3,0.24,1))
 add_box(world,Vector3(30,2.1,0),Vector3(4,0.3,5))
 body.reset_at(Vector3(30,0.01,2))
 await physics_frame
 var blocked_height := 0.0
 for i in range(40):
  body.simulate({"move":Vector2(0,-1)},1.0/60.0)
  blocked_height = maxf(blocked_height,body.position.y)
  await physics_frame
 check(blocked_height < 0.05,"low ceiling blocks unsafe step-up")
 add_box(world,Vector3(-20,1.4,0),Vector3(4,0.4,4))
 body.reset_at(Vector3(-20,0.01,0))
 body._set_crouched(true) # Enter low tunnel in a physically valid crouched state.
 await physics_frame
 for i in range(5):
  body.simulate({},1.0/60.0)
  await physics_frame
 body._set_crouched(true)
 body._set_crouched(false)
 check(body.crouched,"cannot stand through tunnel ceiling")
 body.position.x = -25
 await physics_frame
 body._set_crouched(false)
 check(not body.crouched,"stands again after clearing tunnel")
 world.queue_free()
 await process_frame
 quit(failures)

func add_box(world: Node3D, at: Vector3, size: Vector3) -> StaticBody3D:
 var obstacle := StaticBody3D.new()
 var shape := BoxShape3D.new()
 shape.size = size
 var collision := CollisionShape3D.new()
 collision.shape = shape
 obstacle.add_child(collision)
 obstacle.position = at
 world.add_child(obstacle)
 return obstacle
