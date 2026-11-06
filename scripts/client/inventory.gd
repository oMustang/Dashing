class_name Loadout
extends RefCounted

const WEAPONS: Array[Dictionary] = [
 {"name": "RIFLE", "magazine": 30, "interval": 0.1, "reload": 3.5, "damage": 20, "range": 120.0, "automatic": true},
 {"name": "PISTOL", "magazine": 12, "interval": 0.23, "reload": 1.7, "damage": 25, "range": 80.0, "automatic": false},
 {"name": "SHOTGUN", "magazine": 6, "interval": 1.0, "reload": 1.0, "damage": 15, "range": 45.0, "automatic": false, "pellets": 8},
 {"name": "UZI", "magazine": 32, "interval": 0.075, "reload": 2.8, "damage": 12, "range": 70.0, "automatic": true}
]
var selected: int = 0
var rounds: Array[int] = [30, 12, 6, 32]
var reload_left: float = 0.0
var attack_wait: float = 0.0
var reload_stage: String = ""

func weapon() -> Dictionary:
 return WEAPONS[selected]

func select(slot: int) -> bool:
 if slot < 0 or slot >= WEAPONS.size() or slot == selected:
  return false
 selected = slot
 reload_left = 0.0
 reload_stage = ""
 attack_wait = maxf(attack_wait, 0.15)
 return true

func tick(delta: float) -> void:
 attack_wait = maxf(0.0, attack_wait - delta)
 # Carry excess time across shells so loading is independent of frame rate.
 while reload_left > 0.0 and delta >= reload_left:
  delta -= reload_left
  reload_left = 0.0
  if selected == 2:
   if reload_stage == "reloadend":
    reload_stage = ""
   else:
    rounds[selected] += 1
    reload_stage = "reloadend" if rounds[selected] == weapon().magazine else "reloadstep"
    reload_left = 1.0
  else:
   rounds[selected] = weapon().magazine
   reload_stage = ""
 if reload_left > 0.0:
  reload_left -= delta

func reload() -> void:
 if rounds[selected] < weapon().magazine and reload_left <= 0.0 and attack_wait <= 0.0:
  reload_left = weapon().reload
  reload_stage = "reloadstart" if selected == 2 else "reload"

func attack() -> bool:
 if attack_wait > 0.0:
  return false
 if reload_left > 0.0:
  if selected != 2 or rounds[2] <= 0:
   return false
  reload_left = 0.0
  reload_stage = ""
 if rounds[selected] <= 0:
  return false
 rounds[selected] -= 1
 attack_wait = weapon().interval
 return true

func reset() -> void:
 selected = 0
 rounds = [30, 12, 6, 32]
 reload_left = 0.0
 reload_stage = ""
 attack_wait = 0.0
