extends MeshInstance3D

var rise_speed = 0.5
var timer = 16.0

var is_lava_rising = false

func _process(delta):
	if not is_lava_rising:
		timer -= delta
		if timer <= 0:
			is_lava_rising = true
	else:
		global_position.y += rise_speed * delta


func reset():
	global_position.y = 1.343
	timer = 16.0
	is_lava_rising = false
