extends Node

@onready var m := $"/root/Main"


func _on_play_button_pressed() -> void:
	m.gui.current_menu = "world_menu"
	m.gui.update_menu()
	m.cnvl.world_menu.scan_worlds()


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_restart_game_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_start_world_menu_button_pressed() -> void:
	m.connection.prepare(0)


func _on_save_settings_button_pressed() -> void:
	m.sets.save_settings()
	m.sets.apply_settings()
	m.gui.current_menu = "main_menu"
	m.gui.update_menu()


func _on_open_settings_button_pressed() -> void:
	m.gui.current_menu = "settings"
	m.gui.update_menu()


func _on_reset_game_button_pressed() -> void:
	m.file.rm_dir(m.chgen.SAVE_DIR)
	m.sets.gen_config()
	_on_exit_button_pressed()


func _on_exit_to_main_menu_button_pressed() -> void:
	m.gui.current_menu = "main_menu"
	m.gui.update_menu()


func _on_save_game_button_pressed() -> void:
	m.chgen.save_world()


func _on_delete_world_button_pressed() -> void:
	if m.cnvl.world_menu.world_list_chooser.text != "choose save:":
		m.file.rm_dir(m.cnvl.world_menu.WORLDS_PATH + m.cnvl.world_menu.world_list_chooser.text)
		m.cnvl.world_menu.scan_worlds()


func _on_join_world_button_pressed() -> void:
	m.connection.prepare(1)
