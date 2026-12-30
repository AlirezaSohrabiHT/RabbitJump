extends RefCounted
# Plain local data only. Keep the previous valid save as recovery backup.
static func valid(data: Variant) -> bool:
	return data is Dictionary and data.get("version") == 1 and (data.get("best") is float or data.get("best") is int) and is_finite(float(data.best)) and data.best >= 0 and data.best <= 1000000000 and data.best == int(data.best) and data.get("music") is bool and data.get("sound") is bool

static func load_data(path: String) -> Dictionary:
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate):
			continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(candidate)) == OK and valid(parser.data):
			return parser.data
	return {}

static func save_data(path: String, data: Dictionary) -> Error:
	if not valid(data):
		return ERR_INVALID_DATA
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	if not file.store_string(JSON.stringify(data)):
		file.close()
		return ERR_FILE_CANT_WRITE
	file.close()
	if FileAccess.file_exists(path):
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(path)) == OK and valid(parser.data):
			var backup_error := DirAccess.copy_absolute(path, path + ".bak")
			if backup_error != OK:
				return backup_error
	return DirAccess.rename_absolute(path + ".tmp", path)
