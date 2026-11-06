extends Node

const BUILD := "dashing-0.1-godot4.7.2"
const PORT := 27877
var serving: bool = false
var ending: bool = false
var accepted: Dictionary = {}
var pending: Dictionary = {}

func start_server() -> Error:
 var peer := ENetMultiplayerPeer.new()
 var result := peer.create_server(PORT, 4)
 if result != OK:
  return result
 multiplayer.multiplayer_peer = peer
 serving = true
 multiplayer.peer_connected.connect(func(id: int): pending[id] = Time.get_ticks_msec())
 multiplayer.peer_disconnected.connect(func(id: int):
  pending.erase(id)
  accepted.erase(id)
  print("Peer disconnected: ", id))
 print("Dashing transport server listening UDP ", PORT, " build ", BUILD)
 return OK

func connect_to_server(address: String) -> Error:
 var peer := ENetMultiplayerPeer.new()
 var result := peer.create_client(address, PORT)
 if result != OK:
  return result
 multiplayer.multiplayer_peer = peer
 multiplayer.connected_to_server.connect(func(): hello.rpc_id(1, BUILD))
 multiplayer.connection_failed.connect(func(): _end_client("Connection failed"))
 multiplayer.server_disconnected.connect(func(): _end_client("Server disconnected"))
 get_tree().create_timer(8.0).timeout.connect(func():
  if not accepted.has(1):
   _end_client("Connection/handshake timed out"))
 return OK

func _process(_delta: float) -> void:
 if not serving:
  return
 for id in pending.keys():
  if Time.get_ticks_msec() - int(pending[id]) > 5000:
   pending.erase(id)
   (multiplayer.multiplayer_peer as ENetMultiplayerPeer).disconnect_peer(id)

@rpc("any_peer", "call_remote", "reliable")
func hello(build: String) -> void:
 if not serving:
  return
 var id := multiplayer.get_remote_sender_id()
 if not pending.has(id):
  return
 pending.erase(id)
 var valid := build == BUILD
 if valid:
  accepted[id] = true
  print("Handshake accepted: ", id)
 verdict.rpc_id(id, valid)
 # A rejected peer remains unaccepted and is disconnected after its verdict is sent.
 if not valid:
  get_tree().create_timer(0.5).timeout.connect(func():
   (multiplayer.multiplayer_peer as ENetMultiplayerPeer).disconnect_peer(id))

@rpc("authority", "call_remote", "reliable")
func verdict(valid: bool) -> void:
 if valid:
  accepted[1] = true
  print("Transport connected. Gameplay replication is not implemented.")
 else:
  _end_client("Build mismatch")

func _end_client(reason: String) -> void:
 if ending:
  return
 ending = true
 set_process(false)
 print(reason)
 multiplayer.multiplayer_peer.close()
 get_tree().quit(1)

func _exit_tree() -> void:
 multiplayer.multiplayer_peer.close()
