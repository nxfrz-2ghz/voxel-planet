extends PanelContainer

@onready var world_list_chooser := $"VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/Load World/Choose World"
@onready var world_name := $"VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/Create World/VBoxContainer/Name"
@onready var world_seed := $"VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/Create World/VBoxContainer/Seed"

const WORLDS_PATH := "user://worlds/"


func scan_worlds():
	world_list_chooser.clear()
	world_list_chooser.add_item("choose save:")
	
	var dir_access = DirAccess.open(WORLDS_PATH)
	if dir_access:
		dir_access.list_dir_begin()
		var entry_name = dir_access.get_next()
		
		while entry_name != "":
			if dir_access.current_is_dir():
				world_list_chooser.add_item(entry_name)
			entry_name = dir_access.get_next()
		dir_access.list_dir_end()
