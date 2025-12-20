extends Node3D

#@onready var inventory := $Scripts/InventoryController
@onready var env := $Environment
@onready var sets := $Scripts/SettingsController
@onready var chgen := $Scripts/ChunkGenerator
@onready var file := $Scripts/FileSystemAccess
@onready var cnvl := $GUI
@onready var hud := $HUD
@onready var connection := $Scripts/ConnectionController
@onready var player_spawner := $Environment/SubViewportContainer/SubViewport

@onready var gui := $Scripts/GUIController

var player: CharacterBody3D

var game := false

func _ready() -> void:
	gui.update_menu()
