extends Area2D

var scroll_speed = 200

func _ready():
	add_to_group("obstacles")
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	position.x -= scroll_speed * delta
	if position.x < -100:
		queue_free()

func _on_body_entered(body):
	if body.name == "playr":
		if body.has_method("slow_down"):
			body.slow_down()
		activate_bot_movement()
		queue_free()

func activate_bot_movement():
	var bot = get_tree().get_first_node_in_group("bots")
	if bot == null:
		bot = get_node("/root/level/bot")
	if bot and bot.has_method("start_moving_forward"):
		bot.start_moving_forward()
