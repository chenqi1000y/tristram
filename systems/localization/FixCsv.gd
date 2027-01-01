@tool
extends EditorScript

func _run():
	var dir = DirAccess.open("res://systems/localization/translations")
	if not dir:
		return
	dir.list_dir_begin()
	var regex = RegEx.new()
	regex.compile("\".*?\"")
	while true:
		var fileName = dir.get_next()
		if fileName == "":
			break
		if not fileName.begins_with(".") and not fileName.ends_with(".import"):
			if fileName.ends_with(".position"):
				dir.remove("res://systems/localization/translations/" + fileName)
			else:
				var start = fileName.find("_") + 1
				var code = fileName.substr(start, fileName.rfind(".") - start)
				var lines: = []
				var file = FileAccess.open("res://systems/localization/translations/" + fileName, FileAccess.READ)
				if not FileAccess.get_open_error():
					var line = file.get_line()
					if line.count(",") == 1:
						print("not processing " + fileName + ", seems already processed")
						file.close()
						continue
					print("processing " + fileName)
					while not file.eof_reached():
						line = file.get_line()
						while line.count("\"") < 6 and not file.eof_reached():
							line += "\n" + file.get_line()
						var firstComma = line.find(",")
						var p1 = line.substr(0, firstComma)
						var p2 = line.substr(firstComma + 1)
						p2 = p2.substr(0, p2.find("\",\"") + 1)
						line = p1.replace("\"", "") + "," + p2
						lines.append(line)
				file.close()
				file = FileAccess.open("res://systems/localization/translations/" + fileName, FileAccess.WRITE_READ)
				if not FileAccess.get_open_error():
					file.store_string("keys," + code + "\n")
					for line in lines:
						file.store_string(line + "\n")
				file.close()

	var lines: = []
	var file = FileAccess.open("res://systems/localization/localization.csv", FileAccess.READ)
	if not FileAccess.get_open_error():
		while not file.eof_reached():
			var line = file.get_line()
			while line.count("\"") % 2 != 0 and not file.eof_reached():
				line += "\n" + file.get_line()
			var firstComma = line.find(",")
			var p1 = line.substr(0, firstComma)
			var p2 = line.substr(firstComma)
			p2 = p2.substr(0, p2.rfind(","))
			line = p1 + p2
			lines.append(line)
	file.close()

	file = FileAccess.open("res://systems/localization/translations/localization_en_US.csv", FileAccess.WRITE_READ)
	lines.pop_front()
	if not FileAccess.get_open_error():
		file.store_string("keys,en_US\n")
		for line in lines:
			file.store_string(line + "\n")
	file.close()
