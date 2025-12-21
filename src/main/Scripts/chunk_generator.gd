extends Node

@onready var m := $"/root/Main"

const TERRAIN_HEIGHT := 0.1 # 1 - 100%. Это до какой высоты в процентах генерируется поверхность
const SAVE_DIR := "user://worlds/" # Директория для сохранения чанков

@export var height_noise_scale: float = 0.01
@export var biom_noise_scale: float = 0.001

var plr_pos: Vector3

@export var current_seed: int
var current_name: String

const UNLOAD_OPS_PER_FRAME := 1024
var loaded_chunks: Dictionary = {}
var chunks_unload_queue: Array = []

var height_noise: FastNoiseLite
var biom_noise: FastNoiseLite

const TREE_TEMPLATE := [
	[0,0,0,4],
	[0,1,0,4],
	[0,2,0,4],
	[-1,3,0,1],[0,3,0,1],[1,3,0,1],[0,3,-1,1],[0,3,1,1],
	[-1,4,0,1],[0,4,0,1],[1,4,0,1],[0,4,-1,1],[0,4,1,1],
	[0,5,0,1]
]


func _add_template_to_chunk(blocks_data: Array, chunk_pos: Vector2i, origin: Vector3i, template: Array) -> void:
	var chunk_world_x = chunk_pos.x * m.sets.chunk_size
	var chunk_world_z = chunk_pos.y * m.sets.chunk_size
	for rel in template:
		var ax = origin.x + int(rel[0])
		var ay = origin.y + int(rel[1])
		var az = origin.z + int(rel[2])
		# if block is within current chunk bounds, append
		if ax >= chunk_world_x and ax < chunk_world_x + m.sets.chunk_size and az >= chunk_world_z and az < chunk_world_z + m.sets.chunk_size and ay >= 0 and ay < m.sets.chunk_height:
			blocks_data.append([ax, ay, az, int(rel[3])])


func create_world():
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)
	
	# SET SEED
	if m.cnvl.world_menu.world_seed.text:
		current_seed = int(m.cnvl.world_menu.world_seed.text)
	else:
		current_seed = randi()
	
	# SET WORLD NAME
	if m.cnvl.world_menu.world_name.text:
		current_name = m.cnvl.world_menu.world_name.text
	else:
		current_name = str(current_seed)
	
	_start_world_gen()



func load_world():
	current_name = m.cnvl.world_menu.world_list_chooser.text
	
	var file_access: FileAccess = FileAccess.open("user://worlds/" + current_name + "/seed.txt", FileAccess.READ)
	current_seed = int(file_access.get_as_text())
	file_access.close()
	
	_start_world_gen()


func save_world():
	for chunk_pos in loaded_chunks:
		_save_chunk_data_to_file.rpc_id(1, chunk_pos, _scan_chunk(chunk_pos))


func _start_world_gen():
	height_noise = FastNoiseLite.new()
	height_noise.seed = current_seed * 73856093
	height_noise.frequency = height_noise_scale
	
	biom_noise = FastNoiseLite.new()
	biom_noise.seed = current_seed * 19349663
	biom_noise.frequency = biom_noise_scale


func check_and_save_seed():
	var file_path := "user://worlds/" + current_name + "/seed.txt"
	
	# Если сид не сохранен, то сохраняем его
	if !FileAccess.open(file_path, FileAccess.READ):
		var file := FileAccess.open(file_path, FileAccess.WRITE)
		file.store_string(str(current_seed))
		file.close()


# Формирует имя файла для чанка
func get_chunk_filename(chunk_pos: Vector2i) -> String:
	return SAVE_DIR + current_name + "/chunks/" + "chunk_%d_%d.dat" % [chunk_pos.x, chunk_pos.y]


# Определяет тип блока в зависимости от высоты
func get_block_type(y: int, max_height: int) -> int:
	if y == max_height:
		return 1  # Трава на поверхности
	elif y >= max_height - 2:
		return 2  # Земля под травой
	else:
		return 3  # Камень внизу


@rpc("any_peer", "call_local")
func _save_chunk_data_to_file(chunk_pos: Vector2i, blocks_data: Array) -> void:
	
	# Если этот чанк существует и он не изменился, то мы не перезаписываем файл
	var load_chunks_data = _load_chunk_data_from_file(chunk_pos)
	if load_chunks_data:
		if blocks_data == load_chunks_data: return
	
	var file_path = get_chunk_filename(chunk_pos)
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(blocks_data))
		file.close()
	else:
		# Если нет папки, куда сохранять чанк, то создается нужная папка и функция повторно вызвается
		var dir = DirAccess.open(SAVE_DIR)
		if not dir.dir_exists(current_name):
			dir.make_dir_recursive(current_name + "/chunks")
	check_and_save_seed()


func _load_chunk_data_from_file(chunk_pos: Vector2i):
	var file_path = get_chunk_filename(chunk_pos)
	
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var content = file.get_as_text()
			file.close()
			
			var json_result = JSON.parse_string(content)
			if json_result is Array:
				return json_result
			else:
				return []
	
	return []


func _scan_chunk(chunk_pos: Vector2i) -> Array:
	
	var blocks_data: Array = []
	
	var world_x = chunk_pos.x * m.sets.chunk_size
	var world_z = chunk_pos.y * m.sets.chunk_size
	
	for x in range(m.sets.chunk_size):
		for z in range(m.sets.chunk_size):
			for y in range(m.sets.chunk_height):
				var cell_pos := Vector3i(world_x + x, y, world_z + z)
				var item_id: int = m.env.gridmap.get_cell_item(cell_pos)
				if item_id != -1:
					blocks_data.append([cell_pos.x, cell_pos.y, cell_pos.z, item_id])
				#m.env.gridmap.set_cell_item(Vector3i(world_x + x, y, world_z + z), -1)
	
	return blocks_data


func enqueue_unload_chunk(chunk_pos: Vector2i) -> void:
	# Don't enqueue if already queued or not loaded
	for item in chunks_unload_queue:
		if item.chunk_pos == chunk_pos:
			return
	if not loaded_chunks.has(chunk_pos):
		return

	var world_x = chunk_pos.x * m.sets.chunk_size
	var world_z = chunk_pos.y * m.sets.chunk_size

	chunks_unload_queue.append({
		"chunk_pos": chunk_pos,
		"world_x": world_x,
		"world_z": world_z,
		"x": 0,
		"z": 0,
		"y": 0,
		"blocks_data": []
	})


func _process_unload_queue(max_ops_per_frame: int = UNLOAD_OPS_PER_FRAME) -> void:
	if !chunks_unload_queue:
		return

	var ops = max_ops_per_frame

	while ops > 0 and chunks_unload_queue:
		var item = chunks_unload_queue[0]
		var cx = item.world_x
		var cz = item.world_z
		var x = item.x
		var z = item.z
		var y = item.y
		var blocks_data = item.blocks_data

		while ops > 0:
			var cell_pos := Vector3i(cx + x, y, cz + z)
			var item_id: int = m.env.gridmap.get_cell_item(cell_pos)
			if item_id != -1:
				blocks_data.append([cell_pos.x, cell_pos.y, cell_pos.z, item_id])
			m.env.gridmap.set_cell_item(cell_pos, -1)

			ops -= 1
			y += 1
			if y >= m.sets.chunk_height:
				y = 0
				z += 1
				if z >= m.sets.chunk_size:
					z = 0
					x += 1
					if x >= m.sets.chunk_size:
						# finished this chunk
						async_save_chunk.rpc_id(1, item.chunk_pos, blocks_data)
						loaded_chunks.erase(item.chunk_pos)
						chunks_unload_queue.remove_at(0)
						break

		# if we broke out without finishing chunk, save progress back
		if chunks_unload_queue and chunks_unload_queue[0].chunk_pos == item.chunk_pos:
			chunks_unload_queue[0].x = x
			chunks_unload_queue[0].z = z
			chunks_unload_queue[0].y = y
			chunks_unload_queue[0].blocks_data = blocks_data


@rpc("any_peer", "call_local")
func _generate_chunk_data(chunk_pos: Vector2i) -> void:
	var blocks_data: Array = []
	
	var world_x = chunk_pos.x * m.sets.chunk_size
	var world_z = chunk_pos.y * m.sets.chunk_size
	
	var rng := RandomNumberGenerator.new()
	rng.seed = current_seed * chunk_pos.x + chunk_pos.y
	
	for x in range(m.sets.chunk_size):
		for z in range(m.sets.chunk_size):
			var height_noise_value = height_noise.get_noise_2d(
				world_x + x,
				world_z + z
			)
			var biom_noise_value = biom_noise.get_noise_2d(
				world_x + x,
				world_z + z
			)
			
			var height = int((height_noise_value + 1.0) * TERRAIN_HEIGHT * m.sets.chunk_height)
			height = clamp(height, 0, m.sets.chunk_height - 1)
			
			for y in range(height + 1):
				var cell_pos := Vector3i(world_x + x, y, world_z + z)
				var item_id: int = get_block_type(y, height)
				# Сохраняем данные в упрощенном формате: [x, y, z, id] для экономии места при сохранении
				blocks_data.append([cell_pos.x, cell_pos.y, cell_pos.z, item_id])
			
			if rng.randf() < 0.02 - biom_noise_value / 10:
				# place tree base at surface (height)
				var base = Vector3i(world_x + x, height + 1, world_z + z)
				_add_template_to_chunk(blocks_data, chunk_pos, base, TREE_TEMPLATE)
	
	call_deferred("set_chunk_blocks", blocks_data)
	#return blocks_data


@rpc("any_peer", "call_local")
func set_chunk_blocks(blocks_data: Array) -> void:
	for block_data in blocks_data:
		m.env.gridmap.set_cell_item(Vector3i(block_data[0], block_data[1], block_data[2]), block_data[3])


func unload_distant_chunks(center_pos: Vector3, max_distance: int = 0) -> void:
	var chunk_x = int(floor(center_pos.x / m.sets.chunk_size))
	var chunk_z = int(floor(center_pos.z / m.sets.chunk_size))
	
	var chunks_to_remove = []
	
	for chunk_pos in loaded_chunks.keys():
		var distance = max(
			abs(chunk_pos.x - chunk_x),
			abs(chunk_pos.y - chunk_z)
		)
		
		if distance > max_distance:
			chunks_to_remove.append(chunk_pos)
			# enqueue chunk for incremental main-thread read + async save
			enqueue_unload_chunk(chunk_pos)



@rpc("any_peer", "call_local")
func _get_chunk_blocks_from_server(chunk_pos: Vector2i, peer_id: int):
	# Сначала пытаемся загрузить сохраненные данные
	var blocks_data: Array
	
	if chunk_pos in loaded_chunks:
		blocks_data = _scan_chunk(chunk_pos)
	else:
		blocks_data = _load_chunk_data_from_file(chunk_pos)
	
	# Если данные загружены, отправляем их игроку
	if blocks_data:
		rpc_id(peer_id, "set_chunk_blocks", blocks_data)
	else:
		# Если файла нет, генерируем новый чанк
		rpc_id(peer_id, "_generate_chunk_data", chunk_pos)


func generate_chunk(chunk_pos: Vector2i) -> void:
	if loaded_chunks.has(chunk_pos): return
	loaded_chunks[chunk_pos] = true
	
	if multiplayer.get_unique_id() != 1:
		rpc_id(1, "_get_chunk_blocks_from_server", chunk_pos, multiplayer.get_unique_id())
	
	else:
		var blocks_data: Array = _load_chunk_data_from_file(chunk_pos)
		if blocks_data:
			set_chunk_blocks(blocks_data)
		else:
			WorkerThreadPool.add_task(Callable(self, "_generate_chunk_data").bind(chunk_pos))
		
		#var generated_data = _generate_chunk_data(chunk_pos)
		#set_chunk_blocks(generated_data)


# Функции generate_chunks_around и _physics_process остаются без изменений
func generate_chunks_around(center_pos: Vector3, radius: int = 0) -> void:
	# ... (код без изменений)
	var chunk_x = int(floor(center_pos.x / m.sets.chunk_size))
	var chunk_z = int(floor(center_pos.z / m.sets.chunk_size))
	
	for x in range(chunk_x - radius, chunk_x + radius + 1):
		for z in range(chunk_z - radius, chunk_z + radius + 1):
			generate_chunk(Vector2i(x, z))


@rpc("any_peer", "call_local")
func async_save_chunk(chunk_pos: Vector2i, blocks_data: Array):
	WorkerThreadPool.add_task(Callable(self, "_save_chunk_data_to_file").bind(chunk_pos, blocks_data))


func _physics_process(_delta: float) -> void:
	if !m.game: return
	
	if m.player.velocity != Vector3.ZERO:
		plr_pos = m.player.position / 2
		generate_chunks_around(plr_pos, m.sets.chunk_load_distance)
		unload_distant_chunks(plr_pos, m.sets.chunk_unload_distance)

	# process incremental unload queue a limited number of operations per frame
	_process_unload_queue()
