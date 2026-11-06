class_name Loadout
extends RefCounted

const WEAPONS: Array[Dictionary] = [
 {"name": "RIFLE", "magazine": 30, "interval": 0.1, "reload": 1.6, "damage": 20, "range": 120.0, "automatic": true},
 {"name": "PISTOL", "magazine": 12, "interval": 0.23, "reload": 1.25, "damage": 25, "range": 80.0, "automatic": false},
 {"name": "EMPTY", "magazine": 0, "interval": 0.0, "reload": 0.0, "damage": 0, "range": 0.0, "automatic": false},
 {"name": "EMPTY", "magazine": 0, "interval": 0.0, "reload": 0.0, "damage": 0, "range": 0.0, "automatic": false}
]
var selected: int = 0
var rounds: Array[int] = [30, 12, 0, 0]
var reload_left: float = 0.0
var attack_wait: float = 0.0

func weapon() -> Dictionary:
 return WEAPONS[selected]

func select(slot: int) -> bool:
 if slot < 0 or slot >= WEAPONS.size() or slot == selected:
  return false
 selected = slot
 reload_left = 0.0 # Switching cancels reload; it never fills either magazine.
 attack_wait = maxf(attack_wait, 0.15)
 return true

func tick(delta: float) -> void:
 attack_wait = maxf(0.0, attack_wait - delta)
 if reload_left > 0.0:
  reload_left = maxf(0.0, reload_left - delta)
  if reload_left <= 0.0:
   rounds[selected] = weapon().magazine

func reload() -> void:
 if weapon().magazine > 0 and rounds[selected] < weapon().magazine and reload_left <= 0.0:
  reload_left = weapon().reload

func attack() -> bool:
 if weapon().damage <= 0 or attack_wait > 0.0 or reload_left > 0.0:
  return false
 if weapon().magazine > 0:
  if rounds[selected] <= 0:
   return false
  rounds[selected] -= 1
 attack_wait = weapon().interval
 return true

func reset() -> void:
 selected = 0
 rounds = [30, 12, 0, 0]
 reload_left = 0.0
 attack_wait = 0.0
