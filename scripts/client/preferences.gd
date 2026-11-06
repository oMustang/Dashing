extends Node

var sensitivity: float = 0.0025
var vertical_fov: float = 75.0
var volume: float = 0.7

func _ready() -> void:
 var config := ConfigFile.new()
 if config.load("user://settings.cfg") == OK:
  sensitivity = clampf(float(config.get_value("controls", "sensitivity", sensitivity)), 0.0005, 0.008)
  vertical_fov = clampf(float(config.get_value("video", "vertical_fov", vertical_fov)), 55.0, 100.0)
  volume = clampf(float(config.get_value("audio", "volume", volume)), 0.0, 1.0)
 apply()

func apply() -> void:
 AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))

func save() -> void:
 var config := ConfigFile.new()
 config.set_value("controls", "sensitivity", sensitivity)
 config.set_value("video", "vertical_fov", vertical_fov)
 config.set_value("audio", "volume", volume)
 config.save("user://settings.cfg")
 apply()
