extends Node2D

@onready var game_timer = $GameTimer
@onready var timer_label = $TimerLabel
@onready var player = $playr
@onready var bot = $bot
@onready var background_music = $BackgroundMusic

const BASE_SPEED = 200
var speed_boost_times = [180, 120, 60, 30]
var boosts_applied = []

@onready var obstacle_timer = Timer.new()
var obstacle_scene = preload("res://Level/scenes/ston.tscn")
var min_obstacle_distance = 400
var max_obstacle_distance = 750
var last_obstacle_x = 0

@onready var start_timer = Timer.new()
@onready var start_label = Label.new()
var game_started = false
var game_time_elapsed: float = 0.0

var music_volume: float = 0.5

func _ready():
	play_background_music()
	setup_start_timer()
	setup_obstacle_timer()

func play_background_music():
	if background_music and not background_music.playing:
		set_music_volume(music_volume)
		background_music.play()

func stop_background_music():
	if background_music and background_music.playing:
		background_music.stop()

func set_music_volume(volume: float):
	if background_music:
		music_volume = volume
		var db_volume = linear_to_db(volume)
		background_music.volume_db = db_volume

func get_music_volume() -> float:
	return music_volume

func setup_start_timer():
	add_child(start_timer)
	start_timer.wait_time = 3.0
	start_timer.one_shot = true
	start_timer.timeout.connect(_on_start_timer_timeout)
	
	start_label.text = "3"
	start_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	start_label.add_theme_font_size_override("font_size", 72)
	start_label.modulate = Color.YELLOW
	var viewport_size = get_viewport().get_visible_rect().size
	start_label.position = Vector2(viewport_size.x / 2 - 50, viewport_size.y / 2 - 50)
	start_label.size = Vector2(100, 100)
	add_child(start_label)
	
	start_timer.start()
	stop_all_movements()

func _on_start_timer_timeout():
	game_started = true
	start_label.visible = false
	start_all_movements()
	start_obstacle_timer()

func stop_all_movements():
	if player and player.has_method("set_auto_move"):
		player.set_auto_move(false)
	
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("set_scroll_enabled"):
		bg.set_scroll_enabled(false)
	elif bg and bg.has_method("stop_scroll"):
		bg.stop_scroll()
	
	if bot and bot.has_method("set_movement_enabled"):
		bot.set_movement_enabled(false)

func start_all_movements():
	if player and player.has_method("set_auto_move"):
		player.set_auto_move(true)
	
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("set_scroll_enabled"):
		bg.set_scroll_enabled(true)
	elif bg and bg.has_method("start_scroll"):
		bg.start_scroll()
	
	if bot and bot.has_method("set_movement_enabled"):
		bot.set_movement_enabled(true)

func setup_obstacle_timer():
	add_child(obstacle_timer)
	obstacle_timer.timeout.connect(_on_obstacle_timer_timeout)

func start_obstacle_timer():
	if not game_started:
		return
	
	var random_delay = randf_range(1.0, 3.0)
	obstacle_timer.start(random_delay)

func _on_obstacle_timer_timeout():
	if not game_started:
		return
	
	spawn_obstacle()
	
	if player and is_instance_valid(player):
		var next_delay = randf_range(min_obstacle_distance / player.SPEED, max_obstacle_distance / player.SPEED)
		obstacle_timer.start(next_delay)
	else:
		obstacle_timer.start(2.0)

func spawn_obstacle():
	if not game_started:
		return
	
	if obstacle_scene:
		var obstacle = obstacle_scene.instantiate()
		add_child(obstacle)
		var viewport_size = get_viewport().get_visible_rect().size
		obstacle.position = Vector2(viewport_size.x + 100, 610)
		last_obstacle_x = obstacle.position.x

func _process(_delta):
	if not game_started:
		var time_left = start_timer.time_left
		var seconds = int(time_left) + 1
		start_label.text = str(seconds)
		return
	
	game_time_elapsed += _delta
	update_timer_display()
	check_speed_boosts()

func update_timer_display():
	var total_seconds = int(game_time_elapsed)
	var minutes = total_seconds / 60
	var seconds = total_seconds % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func check_speed_boosts():
	for boost_time in speed_boost_times:
		if game_time_elapsed >= boost_time and not boost_time in boosts_applied:
			apply_speed_boost()
			boosts_applied.append(boost_time)

func apply_speed_boost():
	if player and is_instance_valid(player):
		player.increase_speed(1.20)

func stop_all_timers():
	if obstacle_timer:
		obstacle_timer.stop()
	if start_timer:
		start_timer.stop()

func _input(event):
	if not game_started:
		return
	
	if event.is_action_pressed("ui_focus_next"):
		game_started = false
		stop_all_movements()
		stop_all_timers()

func save_game_time():
	if has_node("/root/GlobalVars"):
		get_node("/root/GlobalVars").game_time = game_time_elapsed

func get_game_time() -> float:
	return game_time_elapsed

func save_final_time():
	if has_node("/root/GlobalVars"):
		var global_vars = get_node("/root/GlobalVars")
		global_vars.game_time = game_time_elapsed
