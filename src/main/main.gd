extends Node3D

#@onready var inventory := $Scripts/InventoryController
@onready var env := $Environment
@onready var sets := $Scripts/SettingsController
@onready var chgen := $Scripts/ChunkGenerator
@onready var file := $Scripts/FileSystemAccess
@onready var cnvl := $GUI
@onready var hud := $HUD

@onready var gui := $Scripts/GUIController

var player: CharacterBody3D

var game := false

func _ready() -> void:
	gui.update_menu()


func start_game() -> void:
	if cnvl.world_menu.world_list_chooser.text != "choose save:":
		chgen.load_world()
	else:
		chgen.create_world()
	
	$Environment/SubViewportContainer/SubViewport.add_child(load("res://src/player/player.tscn").instantiate())
	player = get_node_or_null("Environment/SubViewportContainer/SubViewport/Player")
	player.mouse_sensor_scale = sets.pixelation
	player.scale = Vector3.ONE * 2
	player.position = Vector3(0, sets.chunk_height + 10, 0)
	
	hud.show()
	hud.hotbar.update()
	
	gui.current_menu = "game"
	gui.update_menu()
