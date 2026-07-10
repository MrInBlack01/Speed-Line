extends Area2D

# Motion settings
@export var first_move_distance: float = 550
@export var subsequent_move_distance: float = 120
@export var move_speed: float = 200

var is_moving: bool = false
var is_returning: bool = false
var original_position: Vector2
var current_target_position: Vector2
var animated_sprite: AnimatedSprite2D
var is_first_move: bool = true
var force_run_animation: bool = false

func _ready():
	original_position = position
	animated_sprite = $AnimatedSprite2D
	if animated_sprite:
		animated_sprite.play("idle")

func start_moving_forward():
	var move_dist = first_move_distance if is_first_move else subsequent_move_distance
	
	if is_moving and not is_returning:
		current_target_position += Vector2(move_dist, 0)
		is_first_move = false
		return
	
	if is_moving and is_returning:
		is_returning = false
		current_target_position = position + Vector2(move_dist, 0)
		is_first_move = false
		return
	
	if not is_moving:
		is_moving = true
		is_returning = false
		current_target_position = position + Vector2(move_dist, 0)
		if animated_sprite:
			animated_sprite.play("run")
		if is_first_move:
			is_first_move = false

func start_moving_back():
	is_moving = true
	is_returning = true
	current_target_position = original_position
	if animated_sprite:
		animated_sprite.play("run")

func _process(delta):
	if force_run_animation:
		if animated_sprite and animated_sprite.animation != "run":
			animated_sprite.play("run")
	else:
		if animated_sprite and animated_sprite.animation != "idle":
			animated_sprite.play("idle")
		return
	
	if is_moving:
		position = position.move_toward(current_target_position, move_speed * delta)
		if position.distance_to(current_target_position) < 1.0:
			position = current_target_position
			if is_returning:
				is_moving = false
				is_returning = false
			else:
				wait_and_return()

func wait_and_return():
	is_moving = false
	await get_tree().create_timer(30.0).timeout
	if not is_moving:
		start_moving_back()

func reset_bot():
	position = original_position
	is_moving = false
	is_returning = false
	current_target_position = original_position
	is_first_move = true
	force_run_animation = false
	if animated_sprite:
		animated_sprite.play("idle")

func get_bot_state():
	return {
		"is_moving": is_moving,
		"is_returning": is_returning,
		"current_position": position,
		"target_position": current_target_position,
		"original_position": original_position,
		"is_first_move": is_first_move,
		"force_run_animation": force_run_animation
	}

func set_movement_enabled(enabled):
	if not enabled:
		force_run_animation = false
		is_moving = false
		is_returning = false
		if animated_sprite:
			animated_sprite.play("idle")
	else:
		force_run_animation = true
		if animated_sprite:
			animated_sprite.play("run")
