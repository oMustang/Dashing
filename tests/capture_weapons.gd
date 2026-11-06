extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 root.size = Vector2i(1280,720)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 var player = main.get_child(0).get_children().filter(func(n): return n is CharacterBody3D)[0]
 for slot in range(4):
  player.select_slot(slot)
  await create_timer(1.2).timeout
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://builds/slot_%d.png" % slot)
  player._attack()
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://builds/fx_%d.png" % slot)
  await create_timer(0.8).timeout
 quit()
