extends CanvasLayer

@onready var time_label: Label
@onready var new_record_label: Label

func _ready():
	await get_tree().process_frame
	setup_labels()
	display_final_time()
	check_new_record()

func setup_labels():
	time_label = $TimeLabel
	if time_label == null:
		time_label = Label.new()
		time_label.name = "TimeLabel"
		time_label.position = Vector2(450, 267)
		time_label.size = Vector2(400, 60)
		time_label.add_theme_font_size_override("font_size", 33)
		add_child(time_label)
	
	new_record_label = $NewRecordLabel
	if new_record_label == null:
		new_record_label = Label.new()
		new_record_label.name = "NewRecordLabel"
		new_record_label.position = Vector2(200, 220)
		new_record_label.size = Vector2(400, 40)
		new_record_label.add_theme_font_size_override("font_size", 36)
		new_record_label.add_theme_color_override("font_color", Color.GREEN)
		new_record_label.text = "NEW RECORD!"
		add_child(new_record_label)

func display_final_time():
	var final_time = 0.0
	if has_node("/root/GlobalVars"):
		var global_vars = get_node("/root/GlobalVars")
		final_time = global_vars.game_time
		var minutes = int(final_time) / 60
		var seconds = int(final_time) % 60
		var time_text = "Your time: %02d:%02d" % [minutes, seconds]
		time_label.text = time_text
	else:
		time_label.text = "Your time: 00:00"

func check_new_record():
	if has_node("/root/GlobalVars"):
		var global_vars = get_node("/root/GlobalVars")
		if new_record_label:
			new_record_label.visible = (global_vars.game_time > global_vars.best_time)

func _on_menu_button_pressed():
	get_tree().change_scene_to_file("res://Menu/scenes/menu.tscn")

func _on_restart_button_pressed():
	get_tree().change_scene_to_file("res://Level/scenes/level.tscn")
