extends GridMap

@onready var m := $"/root/Main"

@rpc("any_peer", "call_local")
func place_block(world_coordinate: Vector3, block_index: int):
	var map_coordinate = local_to_map(world_coordinate)
	
	# Проверяем загружен ли чанк, где находится блок
	var chunk_x = int(floor(world_coordinate.x / m.sets.chunk_size))
	var chunk_z = int(floor(world_coordinate.z / m.sets.chunk_size))
	var chunk_pos = Vector2i(chunk_x, chunk_z)
	
	# Если чанк не загружен, то не размещаем блок
	if not m.chgen.loaded_chunks.has(chunk_pos):
		return
	
	set_cell_item(map_coordinate, block_index)

@rpc("any_peer", "call_local")
func destroy_block(world_coordinate: Vector3):
	var map_coordinate = local_to_map(world_coordinate)
	
	# Проверяем загружен ли чанк, где находится блок
	var chunk_x = int(floor(world_coordinate.x / m.sets.chunk_size))
	var chunk_z = int(floor(world_coordinate.z / m.sets.chunk_size))
	var chunk_pos = Vector2i(chunk_x, chunk_z)
	
	# Если чанк не загружен, то не удаляем блок
	if not m.chgen.loaded_chunks.has(chunk_pos):
		return
	
	set_cell_item(map_coordinate, -1)
