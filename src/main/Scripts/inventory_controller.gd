extends Node

@onready var m := $"/root/Main"

const blocks := [
	"placeholder",
	"grass",
	"dirt",
	"cobblestone",
	"metal"
]

const items := [
	"void",
	"placeholder",
	"grass",
	"dirt",
	"cobblestone",
	"metal"
]

var inventory = []
var current_hotbar_item: int = 0


func _ready() -> void:
	inventory.append("placeholder")
	inventory.append("grass")
	inventory.append("dirt")
	inventory.append("cobblestone")
	inventory.append("metal")
	for i in range(10):
		inventory.append("void")


func _input(_event: InputEvent) -> void:
	if !m.game: return
	
	if Input.is_action_pressed("down_mouse_wheel"):
		current_hotbar_item += 1
		if current_hotbar_item > 9:
			current_hotbar_item -= 10
		m.player.arm.change_item(items.find(inventory[current_hotbar_item]))
		m.hud.hotbar.set_slot(current_hotbar_item)

	if Input.is_action_pressed("up_mouse_wheel"):
		current_hotbar_item -= 1
		if current_hotbar_item < 0:
			current_hotbar_item += 10
		m.player.arm.change_item(items.find(inventory[current_hotbar_item]))
		m.hud.hotbar.set_slot(current_hotbar_item)


func get_current_item_id() -> int:
	return blocks.find(inventory[current_hotbar_item])
