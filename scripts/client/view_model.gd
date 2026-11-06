extends Node3D

# Each scene contains the pack's matching arms, weapon, textures and baked clips.
const MODELS = [preload("res://assets/game/retro/rifle.glb"), preload("res://assets/game/retro/pistol.glb"), preload("res://assets/game/retro/shotgun.glb"), preload("res://assets/game/retro/smg.glb")]
var model: Node3D
var animation: AnimationPlayer
var clips: Dictionary = {}
var slot: int = -1
var was_reloading: bool = false
var reload_clip: String = ""

func _ready() -> void:
 equip(0)

func equip(new_slot: int) -> void:
 if slot == new_slot:
  return
 slot = new_slot
 was_reloading = false
 reload_clip = ""
 animation = null
 clips.clear()
 if is_instance_valid(model):
  remove_child(model)
  model.queue_free()
  model = null
 if slot < 0 or slot >= MODELS.size():
  return
 model = MODELS[slot].instantiate()
 add_child(model)
 var players := model.find_children("*", "AnimationPlayer", true, false)
 if players.is_empty():
  return
 animation = players[0]
 for clip in animation.get_animation_list():
  var short_name: String = String(clip).get_file()
  clips[short_name] = clip
 for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
  mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 animation.animation_finished.connect(_finished)
 _play("draw")

func _play(name: String) -> void:
 if animation == null or not clips.has(name):
  return
 animation.speed_scale = 1.0
 animation.play(clips[name])
 animation.advance(0.0)

func _finished(_name: StringName) -> void:
 if not was_reloading:
  _play("idle")

func animate(_delta: float, reloading: bool, reload_fraction: float, _sliding: bool, stage: String = "reload") -> void:
 if animation == null:
  return
 if reloading:
  var name := stage
  # The first shell includes the reach and insertion within its one-second cycle.
  var fraction := reload_fraction
  if slot == 2 and stage == "reloadstart":
   name = "reloadstart" if fraction < 0.35 else "reloadstep"
   fraction = fraction / 0.35 if fraction < 0.35 else (fraction - 0.35) / 0.65
  if clips.has(name):
   if not was_reloading or reload_clip != name:
    _play(name)
   animation.speed_scale = 0.0
   var clip: Animation = animation.get_animation(clips[name])
   animation.seek(clampf(fraction, 0.0, 1.0) * clip.length, true)
   reload_clip = name
 elif was_reloading:
  _play("idle")
 was_reloading = reloading

func attack() -> void:
 was_reloading = false
 if animation == null:
  return
 _play("fire")
 if slot == 2:
  animation.speed_scale = animation.get_animation(clips["fire"]).length / 1.0
 animation.seek(0.0, true)
