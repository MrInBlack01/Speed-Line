extends Node

var game_time: float = 0.0
var best_time: float = 0.0

func _ready():
	load_best_time()

func save_best_time():
	var save_data = {
		"best_time": best_time
	}
	var file = FileAccess.open("user://best_time.save", FileAccess.WRITE)
	if file:
		file.store_var(save_data)

func load_best_time():
	if FileAccess.file_exists("user://best_time.save"):
		var file = FileAccess.open("user://best_time.save", FileAccess.READ)
		if file:
			var save_data = file.get_var()
			best_time = save_data.get("best_time", 0.0)
	else:
		best_time = 0.0

func update_best_time(new_time: float):
	if new_time > best_time:
		best_time = new_time
		save_best_time()
		return true
	return false
