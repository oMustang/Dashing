extends Node3D

# Each scene contains the pack's matching arms, weapon, textures and baked clips.
const MODELS = [preload("res://assets/game/retro/rifle.glb"), preload("res://assets/game/retro/pistol.glb")]
var model: Node3D
var animation: AnimationPlayer
var clips: Dictionary = {}
var slot: int = -1
var was_reloading: bool = false

func _ready() -> void:
 equip(0)

func equip(new_slot: int) -> void:
 if slot == new_slot:
  return
 slot = new_slot
 was_reloading = false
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

func animate(_delta: float, reloading: bool, reload_fraction: float, _sliding: bool) -> void:
 if animation == null:
  return
 if reloading and clips.has("reload"):
  if not was_reloading:
   _play("reload")
  # Inventory remains authoritative: synchronize the entire authored reload.
  animation.speed_scale = 0.0
  var clip: Animation = animation.get_animation(clips["reload"])
  animation.seek(clampf(reload_fraction, 0.0, 1.0) * clip.length, true)
 elif was_reloading:
  _play("idle")
 was_reloading = reloading

func attack() -> void:
 if animation == null or was_reloading:
  return
 _play("fire")
 # Restart on every shot, including consecutive automatic-fire shots.
 animation.seek(0.0, true)
