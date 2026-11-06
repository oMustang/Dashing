extends Node

func _ready() -> void:
 _bind_inputs()
 var args := OS.get_cmdline_user_args()
 if "--server" in args or "--connect" in args:
  var session := Node.new()
  session.name = "Session"
  session.set_script(preload("res://scripts/server/session.gd"))
  add_child(session)
  var error: Error
  if "--server" in args:
   error = session.start_server()
  else:
   var index := args.find("--connect")
   if index + 1 >= args.size():
    push_error("Usage: --connect ADDRESS")
    get_tree().quit(1)
    return
   error = session.connect_to_server(args[index + 1])
  if error != OK:
   push_error("ENet startup failed: %s" % error_string(error))
   get_tree().quit(1)
  return
 if DisplayServer.get_name() == "headless":
  print("Offline range running headlessly; visual/feel checks are not validated.")
 var arena := Node3D.new()
 arena.set_script(load("res://scripts/range/range.gd"))
 add_child(arena)
 var player := CharacterBody3D.new()
 player.set_script(load("res://scripts/client/player.gd"))
 arena.add_child(player)
 player.respawn()
 var hud := CanvasLayer.new()
 hud.set_script(load("res://scripts/client/hud.gd"))
 hud.player = player
 add_child(hud)

func _bind_inputs() -> void:
 var keys := {"forward": KEY_W, "back": KEY_S, "left": KEY_A, "right": KEY_D, "jump": KEY_SPACE, "dash": KEY_SHIFT, "slide": KEY_CTRL, "reload": KEY_R, "reset": KEY_T, "pause": KEY_ESCAPE, "slot_1": KEY_1, "slot_2": KEY_2, "slot_3": KEY_3, "slot_4": KEY_4}
 for action in keys:
  InputMap.add_action(action)
  var event := InputEventKey.new()
  event.physical_keycode = keys[action]
  InputMap.action_add_event(action, event)
 InputMap.add_action("fire")
 var mouse := InputEventMouseButton.new()
 mouse.button_index = MOUSE_BUTTON_LEFT
 InputMap.action_add_event("fire", mouse)

 # C is an alternative slide binding for easier slide-jump chaining.
 var slide_key := InputEventKey.new()
 slide_key.physical_keycode = KEY_C
 InputMap.action_add_event("slide", slide_key)
