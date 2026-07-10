extends Node2D

@onready var best_time_label: Label
@onready var YourSprite = $FonInfo

func _ready():
	await get_tree().process_frame
	setup_best_time_label()
	display_best_time()

func setup_best_time_label():
	best_time_label = find_child("BestTimeLabel", true, false)
	if best_time_label == null:
		best_time_label = Label.new()
		best_time_label.name = "BestTimeLabel"
		best_time_label.position = Vector2(200, 150)
		best_time_label.size = Vector2(400, 50)
		best_time_label.add_theme_font_size_override("font_size", 36)
		best_time_label.add_theme_color_override("font_color", Color.GOLD)
		add_child(best_time_label)

func display_best_time():
	if has_node("/root/GlobalVars"):
		var global_vars = get_node("/root/GlobalVars")
		var best_time = global_vars.best_time
		var minutes = int(best_time) / 60
		var seconds = int(best_time) % 60
		var time_text = "Best Time: %02d:%02d" % [minutes, seconds]
		if best_time_label:
			best_time_label.text = time_text

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Level/scenes/level.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_button_pressed() -> void:
	YourSprite.visible = !YourSprite.visible

func _on_info_pressed() -> void:
	YourSprite.visible = !YourSprite.visible
