extends Node

@onready var pixelation_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/pixelation/LineEdit"
@onready var fog_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/fog/CheckButton"
@onready var shadows_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/shadows/CheckButton"
@onready var vsync_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/vsync/CheckButton"
@onready var fullscreen_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/fullscreen/CheckButton"
@onready var chunk_load_distance_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/chunk_load_distance/LineEdit"
@onready var chunk_unload_distance_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/chunk_unload_distance/LineEdit"
@onready var camera_view_distance_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/camera_far/LineEdit"
@onready var chunk_size_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/chunk_size/LineEdit"
@onready var chunk_height_ctrl := $"../../GUI/Settings/MarginContainer/VBoxContainer/chunk_height/LineEdit"

const SAVE_FILE := "user://settings.cfg"

@export var pixelation: int = 1
@export var fog := false
@export var shadows := false
@export var vsync := true
@export var fullscreen := false
@export var chunk_load_distance: int = 2
@export var chunk_unload_distance: int = 2
@export var camera_view_distance: int = 500
@export var chunk_size: int = 16
@export var chunk_height: int = 128


func _ready() -> void:
	load_settings()
	apply_settings()


func gen_config():
	var config := ConfigFile.new()
	
	config.set_value("Settings", "pixelation", 1)
	config.set_value("Settings", "fog", false)
	config.set_value("Settings", "shadows", false)
	config.set_value("Settings", "vsync", true)
	config.set_value("Settings", "fullscreen", false)
	config.set_value("Settings", "chunk_load_distance", 2)
	config.set_value("Settings", "chunk_unload_distance", 2)
	config.set_value("Settings", "camera_view_distance", 500)
	config.set_value("Settings", "chunk_size", 16)
	config.set_value("Settings", "chunk_height", 128)
	
	config.save(SAVE_FILE)


func load_settings():
	# Gen conf if not exist
	var config := ConfigFile.new()
	var err := config.load(SAVE_FILE)
	if err != OK:
		gen_config()
	
	# Load conf
	config = ConfigFile.new()
	if config.load(SAVE_FILE) == OK:
		
		pixelation = int(config.get_value("Settings", "pixelation", 1))
		fog = config.get_value("Settings", "fog", false)
		shadows = config.get_value("Settings", "shadows", false)
		vsync = int(config.get_value("Settings", "vsync", true))
		fullscreen = config.get_value("Settings", "fullscreen", false)
		chunk_load_distance = config.get_value("Settings", "chunk_load_distance", 2)
		chunk_unload_distance = config.get_value("Settings", "chunk_unload_distance", 2)
		camera_view_distance = config.get_value("Settings", "camera_view_distance", 500)
		chunk_size = config.get_value("Settings", "chunk_size", 16)
		chunk_height = config.get_value("Settings", "chunk_height", 128)
		
		pixelation_ctrl.text = str(pixelation)
		fog_ctrl.button_pressed = fog
		shadows_ctrl.button_pressed = shadows
		vsync_ctrl.button_pressed = vsync
		fullscreen_ctrl.button_pressed = fullscreen
		chunk_load_distance_ctrl.text = str(chunk_load_distance)
		chunk_unload_distance_ctrl.text = str(chunk_unload_distance)
		camera_view_distance_ctrl.text = str(camera_view_distance)
		chunk_size_ctrl.text = str(chunk_size)
		chunk_height_ctrl.text = str(chunk_height)



func save_settings():
	pixelation = int(pixelation_ctrl.text)
	fog = fog_ctrl.button_pressed
	shadows = shadows_ctrl.button_pressed
	vsync = vsync_ctrl.button_pressed
	fullscreen = fullscreen_ctrl.button_pressed
	chunk_load_distance = int(chunk_load_distance_ctrl.text)
	chunk_unload_distance = int(chunk_unload_distance_ctrl.text)
	camera_view_distance = int(camera_view_distance_ctrl.text)
	chunk_size = int(chunk_size_ctrl.text)
	chunk_height = int(chunk_height_ctrl.text)
	
	var config := ConfigFile.new()
	
	config.set_value("Settings", "pixelation", pixelation)
	config.set_value("Settings", "fog", fog)
	config.set_value("Settings", "shadows", shadows)
	config.set_value("Settings", "vsync", vsync)
	config.set_value("Settings", "fullscreen", fullscreen)
	config.set_value("Settings", "chunk_load_distance", chunk_load_distance)
	config.set_value("Settings", "chunk_unload_distance", chunk_unload_distance)
	config.set_value("Settings", "camera_view_distance", camera_view_distance)
	config.set_value("Settings", "chunk_size", chunk_size)
	config.set_value("Settings", "chunk_height", chunk_height)
	
	config.save(SAVE_FILE)


func apply_settings():
	$"../../Environment/SubViewportContainer".stretch_shrink = pixelation
	if !vsync: DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if fullscreen: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	$"../../Environment/SubViewportContainer/SubViewport/World/WorldEnvironment".environment.fog_enabled = fog
	$"../../Environment/SubViewportContainer/SubViewport/World/DirectionalLight3D".shadow_enabled = shadows
