extends Node

@onready var m := $"/root/Main"

const PORT := 8888
var enet_peer := ENetMultiplayerPeer.new()


func prepare(type: int, ip: String = "localhost"):
	
	if type == 0: # SERVER
		
		if m.cnvl.world_menu.world_list_chooser.text != "choose save:":
			m.chgen.load_world()
		else:
			m.chgen.create_world()
		
		enet_peer.create_server(PORT)
		multiplayer.multiplayer_peer = enet_peer
		multiplayer.peer_connected.connect(add_player)
		multiplayer.peer_disconnected.connect(remove_player)
		add_player(multiplayer.get_unique_id())
		
		start_game()
	
	else: # CLIENT
		enet_peer.create_client(ip, PORT)
		multiplayer.multiplayer_peer = enet_peer
		
		#enet_peer.peer_connected.connect(_client_connected_to_server)


func add_player(peer_id: int):
	var player: CharacterBody3D = load("res://src/player/player.tscn").instantiate()
	player.name = str(peer_id)
	m.player_spawner.add_child(player)
	player.mouse_sensor_scale = m.sets.pixelation
	player.position = Vector3(0, m.sets.chunk_height + 10, 0)
	
	if peer_id == 1:
		m.player = player
	else:
		start_game.rpc_id(peer_id)


func remove_player(peer_id: int):
	var player: CharacterBody3D = m.player_spawner.get_node_or_null(str(peer_id))
	if player:
		player.queue_free()


@rpc("any_peer", "call_local")
func start_game():
	
	if multiplayer.get_unique_id() != 1:
		m.player = m.player_spawner.get_node_or_null(str(multiplayer.get_unique_id()))
		m.chgen._start_world_gen()
	
	$"../BlockPlacingDestroing".arm_anim_player = m.player.get_node_or_null("Head/RightArm/Visual/AnimationPlayer")
	
	m.hud.show()
	m.hud.hotbar.update()
	m.gui.current_menu = "game"
	m.gui.update_menu()
