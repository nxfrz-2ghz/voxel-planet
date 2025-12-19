extends Node


func rm_dir(dir_path):
	var dir = DirAccess.open(dir_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			# Игнорируем специальные записи "." и ".."
			if file_name != "." and file_name != "..":
				var full_path = dir_path.path_join(file_name)
				if dir.current_is_dir():
					# Рекурсивный вызов для подпапки
					rm_dir(full_path)
				else:
					# Удаление файла
					DirAccess.remove_absolute(full_path)
			
			# Переход к следующему элементу должен быть в любом случае, 
			# после обработки текущего элемента (файла или папки).
			file_name = dir.get_next()
			
		dir.list_dir_end()
		# После удаления всего содержимого, удаляем саму папку
		DirAccess.remove_absolute(dir_path)
	else:
		print("Не удалось открыть директорию: " + dir_path)
