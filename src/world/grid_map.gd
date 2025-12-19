extends GridMap

func place_block(world_coordinate: Vector3, block_index: int):
	var map_coordinate = local_to_map(world_coordinate)
	set_cell_item(map_coordinate, block_index)

func destroy_block(world_coordinate: Vector3):
	var map_coordinate = local_to_map(world_coordinate)
	set_cell_item(map_coordinate, -1)
