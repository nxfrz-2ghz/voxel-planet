extends Node

@onready var m := $"/root/Main"

var current_menu: String = "main_menu"


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ESC"):
		
		if current_menu == "main_menu":
			get_tree().quit()
		
		if current_menu == "game":
			current_menu = "in_game_menu"
			m.game = false
		elif current_menu == "in_game_menu":
			current_menu = "game"
			m.game = true
		
		if current_menu in ["world_menu", "settings"]:
			current_menu = "main_menu"
		
		
		update_menu()


func update_menu():
	
	m.cnvl.main_menu.hide()
	m.cnvl.settings.hide()
	m.cnvl.in_game_menu.hide()
	m.cnvl.world_menu.hide()
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	m.game = false
	
	# Lock/Unlock Mouse
	if current_menu == "game":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		m.game = true
	
	elif current_menu == "main_menu":
		m.cnvl.main_menu.show()
	elif current_menu == "settings":
		m.cnvl.settings.show()
	elif current_menu == "in_game_menu":
		m.cnvl.in_game_menu.show()
	elif current_menu == "world_menu":
		m.cnvl.world_menu.show()
	
