extends CanvasLayer

var player: MovementBody
var readout: Label
var menu: PanelContainer
var status: Label
var slots: Array[Label] = []

func _ready() -> void:
 var center := Label.new()
 center.text = "+"
 center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 center.position -= Vector2(6, 14)
 center.add_theme_font_size_override("font_size", 24)
 add_child(center)
 readout = Label.new()
 readout.position = Vector2(28, 25)
 readout.add_theme_font_size_override("font_size", 18)
 add_child(readout)
 var help := Label.new()
 help.text = "WASD move   SPACE jump   SHIFT dash   CTRL/C slide   1–4 equip   LMB attack   R reload   T reset   ESC settings"
 help.position = Vector2(28, 690)
 help.add_theme_font_size_override("font_size", 14)
 var bar := HBoxContainer.new()
 bar.position = Vector2(28, 620)
 bar.add_theme_constant_override("separation", 8)
 add_child(bar)
 for i in range(4):
  var panel := PanelContainer.new()
  panel.custom_minimum_size = Vector2(135, 48)
  var label := Label.new()
  label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  label.add_theme_font_size_override("font_size", 17)
  panel.add_child(label)
  slots.append(label)
  bar.add_child(panel)
 add_child(help)
 menu = PanelContainer.new()
 menu.position = Vector2(380, 170)
 menu.custom_minimum_size = Vector2(520, 330)
 add_child(menu)
 var column := VBoxContainer.new()
 column.add_theme_constant_override("separation", 15)
 menu.add_child(column)
 status = Label.new()
 status.text = "DASHING / OFFLINE PROTOTYPE 0.2"
 column.add_child(status)
 slider(column, "Mouse sensitivity", 0.0005, 0.008, Preferences.sensitivity, func(v: float): Preferences.sensitivity = v)
 slider(column, "Vertical FOV", 55.0, 100.0, Preferences.vertical_fov, func(v: float): Preferences.vertical_fov = v)
 slider(column, "Volume (audio not implemented yet)", 0.0, 1.0, Preferences.volume, func(v: float): Preferences.volume = v)
 var fullscreen := CheckButton.new()
 fullscreen.text = "Fullscreen"
 fullscreen.toggled.connect(func(on: bool): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED))
 column.add_child(fullscreen)
 var resume := Button.new()
 resume.text = "Resume"
 resume.pressed.connect(toggle_menu)
 column.add_child(resume)
 menu.hide()

func slider(parent: VBoxContainer, title: String, low: float, high: float, value: float, callback: Callable) -> void:
 var label := Label.new()
 label.text = title
 parent.add_child(label)
 var control := HSlider.new()
 control.min_value = low
 control.max_value = high
 control.step = (high - low) / 1000.0
 control.value = value
 control.value_changed.connect(callback)
 parent.add_child(control)

func _input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"):
  toggle_menu()

func toggle_menu() -> void:
 menu.visible = not menu.visible
 player.paused = menu.visible
 Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if menu.visible else Input.MOUSE_MODE_CAPTURED
 if not menu.visible:
  Preferences.save()

func _process(_delta: float) -> void:
 var speed := Vector2(player.velocity.x, player.velocity.z).length()
 var mode := "SLIDE" if player.crouched else ("DASH" if player.dash_left > 0.0 else "MOVE")
 var loadout: Loadout = player.inventory
 var weapon := "%s  %02d / %d" % [loadout.weapon().name, loadout.rounds[loadout.selected], loadout.weapon().magazine]
 if loadout.selected >= 2:
  weapon = loadout.weapon().name
 if loadout.reload_left > 0.0:
  weapon += "  RELOADING"
 readout.text = "DASHING / RANGE 0.2\n%.1f m/s   %s   Dash %.1fs\n%s%s" % [speed, mode, player.dash_wait, weapon, "   HIT" if player.hit_left > 0.0 else ""]
 for i in range(4):
  slots[i].text = "%d  %s" % [i + 1, Loadout.WEAPONS[i].name]
  slots[i].modulate = Color("f3d68f") if i == loadout.selected else Color("929992")
