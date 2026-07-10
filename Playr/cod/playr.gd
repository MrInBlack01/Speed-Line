extends CharacterBody2D

# Motion settings
var SPEED = 220
const JUMP_VELOCITY = -550.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite = $AnimatedSprite2D

var base_speed = 200
var speed_multiplier = 1.0
var time_passed = 0.0
var is_slowed_down = false
var slow_down_timer = 0.0
const SLOW_DOWN_DURATION = 2.0
const SLOW_DOWN_MULTIPLIER = 0.5
var auto_move = true
var move_dir = 1

func _physics_process(delta):
	if is_slowed_down:
		slow_down_timer -= delta
		if slow_down_timer <= 0:
			end_slow_down()
	
	time_passed += delta
	check_speed_boost()
	
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("mouse_click")) and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animated_sprite.play("jump")
	
	if auto_move:
		velocity.x = move_dir * SPEED
		animated_sprite.flip_h = false
		if is_on_floor():
			animated_sprite.play("run")
		else:
			animated_sprite.play("jump")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if is_on_floor():
			animated_sprite.play("idle")
	
	move_and_slide()
	
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("set_scroll_direction"):
		bg.set_scroll_direction(move_dir)
	if bg and bg.has_method("increase_speed"):
		bg.increase_speed(speed_multiplier)
	
	update_obstacle_speeds()

func check_speed_boost():
	var boost_intervals = int(time_passed) / 20
	var new_multiplier = 1.0 + (boost_intervals * 0.20)
	if new_multiplier > speed_multiplier and not is_slowed_down:
		speed_multiplier = new_multiplier
		SPEED = base_speed * speed_multiplier
		show_speed_boost_effect()
		accelerate_background()

func accelerate_background():
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("increase_speed"):
		bg.increase_speed(speed_multiplier)

func show_speed_boost_effect():
	animated_sprite.modulate = Color(1, 0.7, 0.7)
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.5)

func update_obstacle_speeds():
	var obstacles = get_tree().get_nodes_in_group("obstacles")
	for obstacle in obstacles:
		if obstacle.has_method("set_scroll_speed"):
			obstacle.set_scroll_speed(SPEED)

func slow_down():
	if not is_slowed_down:
		is_slowed_down = true
		slow_down_timer = SLOW_DOWN_DURATION
		var speed_before_slowdown = SPEED
		SPEED *= SLOW_DOWN_MULTIPLIER
		speed_multiplier *= SLOW_DOWN_MULTIPLIER
		show_slow_down_effect()
		var bg = get_node("/root/level/BG")
		if bg and bg.has_method("increase_speed"):
			bg.increase_speed(speed_multiplier)

func end_slow_down():
	is_slowed_down = false
	SPEED = base_speed * speed_multiplier / SLOW_DOWN_MULTIPLIER
	speed_multiplier /= SLOW_DOWN_MULTIPLIER
	animated_sprite.modulate = Color.WHITE
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("increase_speed"):
		bg.increase_speed(speed_multiplier)

func show_slow_down_effect():
	animated_sprite.modulate = Color(0.7, 0.7, 1.0)
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.5)

func set_speed(new_speed):
	SPEED = new_speed
	base_speed = new_speed

func get_speed():
	return SPEED

func increase_speed(multiplier):
	if not is_slowed_down:
		speed_multiplier *= multiplier
		SPEED = base_speed * speed_multiplier
		accelerate_background()

func reset_speed():
	SPEED = base_speed
	speed_multiplier = 1.0
	time_passed = 0.0
	is_slowed_down = false
	var bg = get_node("/root/level/BG")
	if bg and bg.has_method("increase_speed"):
		bg.increase_speed(1.0)

func set_auto_move(enabled):
	auto_move = enabled
	if not enabled:
		velocity.x = 0
		if is_on_floor():
			animated_sprite.play("idle")
