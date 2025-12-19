extends HBoxContainer

@onready var inv := $"../../Scripts/InventoryController"

@onready var slot_chooser := $SlotChooser

@onready var s0 := $"0"
@onready var s1 := $"1"
@onready var s2 := $"2"
@onready var s3 := $"3"
@onready var s4 := $"4"
@onready var s5 := $"5"
@onready var s6 := $"6"
@onready var s7 := $"7"
@onready var s8 := $"8"
@onready var s9 := $"9"

const items_textures := [
	preload("res://res/textures/blocks_preview/void.png"),
	preload("res://res/textures/blocks_preview/placeholder.png"),
	preload("res://res/textures/blocks_preview/grass.png"),
	preload("res://res/textures/blocks_preview/dirt.png"),
	preload("res://res/textures/blocks_preview/cobblestone.png"),
	preload("res://res/textures/blocks_preview/metal.png"),
	]


func set_slot(slot: int):
	match slot:
		0: slot_chooser.position = s0.position
		1: slot_chooser.position = s1.position
		2: slot_chooser.position = s2.position
		3: slot_chooser.position = s3.position
		4: slot_chooser.position = s4.position
		5: slot_chooser.position = s5.position
		6: slot_chooser.position = s6.position
		7: slot_chooser.position = s7.position
		8: slot_chooser.position = s8.position
		9: slot_chooser.position = s9.position

func update():
	s0.texture = items_textures[inv.items.find(inv.inventory[0])]
	s1.texture = items_textures[inv.items.find(inv.inventory[1])]
	s2.texture = items_textures[inv.items.find(inv.inventory[2])]
	s3.texture = items_textures[inv.items.find(inv.inventory[3])]
	s4.texture = items_textures[inv.items.find(inv.inventory[4])]
	s5.texture = items_textures[inv.items.find(inv.inventory[5])]
	s6.texture = items_textures[inv.items.find(inv.inventory[6])]
	s7.texture = items_textures[inv.items.find(inv.inventory[7])]
	s8.texture = items_textures[inv.items.find(inv.inventory[8])]
	s9.texture = items_textures[inv.items.find(inv.inventory[9])]
