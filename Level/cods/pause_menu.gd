extends CanvasLayer

var continue_btn: Button
var restart_btn: Button
var menu_btn: Button
var volume_slider: HSlider

func _ready():
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	create_pause_interface()
	call_deferred("connect_to_pause_button")

func connect_to_pause_button():
	var pause_button = get_node_or_null("/root/level/PauseButton")
	if pause_button:
		if not pause_button.is_connected("pressed", Callable(self, "_on_level_pause_button_pressed")):
			pause_button.pressed.connect(_on_level_pause_button_pressed)

func _on_level_pause_button_pressed():
	toggle_pause()

func create_pause_interface():
	for child in get_children():
		child.queue_free()
	
	var pause_panel = Control.new()
	pause_panel.name = "PausePanel"
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_panel)
	
	var screen_size = get_viewport().get_visible_rect().size
	pause_panel.size = Vector2(300, 400)
	pause_panel.position = Vector2(screen_size.x/2 - 150, screen_size.y/2 - 200)
	
	var background = ColorRect.new()
	background.color = Color(0.1, 0.1, 0.1, 0.9)
	background.size = pause_panel.size
	background.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.add_child(background)
	
	var title = Label.new()
	title.text = "PAUSE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.size = Vector2(300, 60)
	title.position = Vector2(0, 20)
	title.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.add_child(title)
	
	continue_btn = Button.new()
	continue_btn.text = "CONTINUE"
	continue_btn.size = Vector2(250, 50)
	continue_btn.position = Vector2(25, 100)
	continue_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	continue_btn.focus_mode = Control.FOCUS_ALL
	pause_panel.add_child(continue_btn)
	
	restart_btn = Button.new()
	restart_btn.text = "RESTART"
	restart_btn.size = Vector2(250, 50)
	restart_btn.position = Vector2(25, 160)
	restart_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	restart_btn.focus_mode = Control.FOCUS_ALL
	pause_panel.add_child(restart_btn)
	
	menu_btn = Button.new()
	menu_btn.text = "MENU"
	menu_btn.size = Vector2(250, 50)
	menu_btn.position = Vector2(25, 220)
	menu_btn.process_mode = Node.PROCESS_MODE_ALWAYS
	menu_btn.focus_mode = Control.FOCUS_ALL
	pause_panel.add_child(menu_btn)
	
	var volume_label = Label.new()
	volume_label.text = "MUSIC VOLUME:"
	volume_label.position = Vector2(25, 290)
	volume_label.size = Vector2(250, 30)
	volume_label.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.add_child(volume_label)
	
	volume_slider = HSlider.new()
	volume_slider.size = Vector2(250, 20)
	volume_slider.position = Vector2(25, 320)
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.1
	volume_slider.value = 0.5
	volume_slider.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_panel.add_child(volume_slider)
	
	call_deferred("connect_signals")

func connect_signals():
	continue_btn.pressed.connect(_on_continue_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	var new_paused_state = not get_tree().paused
	get_tree().paused = new_paused_state
	visible = new_paused_state
	
	if new_paused_state:
		var level = get_node("/root/level")
		if level and level.has_method("get_music_volume"):
			var volume = level.get_music_volume()
			volume_slider.value = volume
		continue_btn.grab_focus()

func _on_continue_pressed():
	toggle_pause()

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Menu/scenes/menu.tscn")

func _on_volume_changed(value):
	var level = get_node("/root/level")
	if level and level.has_method("set_music_volume"):
		level.set_music_volume(value)
