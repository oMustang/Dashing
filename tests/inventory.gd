extends SceneTree
var failures: int = 0
func check(condition: bool, message: String) -> void:
 print("PASS " if condition else "FAIL ", message)
 if not condition:
  failures += 1
func _initialize() -> void:
 var loadout := Loadout.new()
 check(loadout.selected == 0 and loadout.rounds[0] == 30,"starts with loaded primary")
 check(loadout.attack(),"primary fires")
 check(not loadout.attack(),"fire cadence blocks immediate repeat")
 loadout.select(1)
 loadout.tick(0.3)
 check(loadout.rounds[1] == 12 and loadout.attack(),"pistol has independent magazine")
 loadout.reload()
 loadout.tick(0.4)
 loadout.select(0)
 loadout.tick(2.0)
 check(loadout.rounds[0] == 29 and loadout.rounds[1] == 11,"switching cancels reload without filling either weapon")
 loadout.select(2)
 loadout.tick(0.3)
 check(not loadout.attack() and loadout.rounds[2] == 0,"third slot is empty and cannot attack")
 loadout.select(3)
 loadout.tick(1.0)
 check(not loadout.attack(),"empty slot cannot attack")
 loadout.reload()
 check(loadout.reload_left == 0.0,"empty slot cannot reload")
 loadout.reset()
 check(loadout.selected == 0 and loadout.rounds == [30,12,0,0],"reset restores loadout")
 quit(failures)
