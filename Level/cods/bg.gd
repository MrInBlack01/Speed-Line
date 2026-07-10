extends ParallaxBackground

var scroll_speed = 500
var direction := 0
var speed_multiplier = 1.0
var scroll_enabled = true

func set_scroll_direction(dir):
	direction = dir

func _process(delta):
	if scroll_enabled:
		scroll_offset.x += -direction * scroll_speed * speed_multiplier * delta

func increase_speed(multiplier):
	speed_multiplier = multiplier

func set_scroll_speed(new_speed):
	scroll_speed = new_speed

func get_current_speed():
	return scroll_speed * speed_multiplier

func set_scroll_enabled(enabled):
	scroll_enabled = enabled

func stop_scroll():
	set_scroll_enabled(false)

func start_scroll():
	set_scroll_enabled(true)
