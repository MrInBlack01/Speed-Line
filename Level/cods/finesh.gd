extends Area2D

func _ready():
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D):
	if area.name == "bot" or area.name == "playr":
		var level_node = get_node("/root/level")
		if level_node and level_node.has_method("stop_background_music"):
			level_node.stop_background_music()
		
		if level_node:
			var game_time = 0.0
			if level_node.has_method("get_game_time"):
				game_time = level_node.get_game_time()
				
				if has_node("/root/GlobalVars"):
					var global_vars = get_node("/root/GlobalVars")
					global_vars.game_time = game_time
					global_vars.update_best_time(game_time)
		
		call_deferred("change_to_game_over")

func change_to_game_over():
	get_tree().change_scene_to_file("res://Level/scenes/game_over.tscn")
