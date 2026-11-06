extends SceneTree
func _initialize() -> void:
 call_deferred("verify")
func verify() -> void:
 var view = Node3D.new()
 view.set_script(load("res://scripts/client/view_model.gd"))
 root.add_child(view)
 for slot in range(4):
  view.equip(slot)
  if slot < 2:
   assert(view.model.find_children("*", "MeshInstance3D", true, false).size() >= 2, "Arms and gun meshes must be present")
   print("SLOT ",slot," clips ",view.animation.get_animation_list())
   assert(view.clips.has("reload") and view.clips.has("fire"))
   view.animate(0.016,true,0.5,false)
   view.animate(0.016,false,0.0,false)
   view.attack()
 print("PASS viewmodel scenes and animation bindings")
 quit()
