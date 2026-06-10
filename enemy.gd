extends CharacterBody3D

@onready var player = get_node("../Player")
@onready var mesh = $MeshInstance3D
const SPEED = 5.0
var enemy_health=600
const JUMP_VELOCITY = 4.5
@onready var area = $Area3D
const cooldown=1.5
var damage_timer=0.0

var is_attacking = false
var has_position_been_set=false
var can_damage=true

func _physics_process(delta: float) -> void:
	update_progress_bar()
	if has_position_been_set==false:
		place_in_position()
		has_position_been_set=true
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if !can_damage:
		damage_timer -= delta
		
		if damage_timer <= 0:
			can_damage = true
	"""
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	"""

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	"""
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	"""
	move_and_slide()
	sense_player()
	
func place_in_position():
	global_position=Vector3(261.39,60.166,-21)
	

func sense_player():
	var player_detected = false
	var bodies = area.get_overlapping_bodies()
	for body in bodies:
		if body.name == "Player":
			player_detected = true
	if player_detected:
		if is_attacking:
			return
		
		var material = StandardMaterial3D.new()
		material.albedo_color = Color.RED
		mesh.material_override = material
		var direction = (
			player.global_position - global_position
		).normalized()
		#print(direction)
		var distance = global_position.distance_to(
			player.global_position
		)
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		var gamble_attack=randf()
		if gamble_attack < 0.7:
			if distance<33: 
				is_attacking=true
				await get_tree().create_timer(1.0).timeout
				damage()
				is_attacking=false
				print("MEOW")
		else:
			if distance < 33:
				is_attacking=true
				slam_attack()
				print("SUCK")
				is_attacking=false
				
	else:
		var material = StandardMaterial3D.new()
		material.albedo_color = Color.BLUE
		mesh.material_override = material

func damage():
	if can_damage:
		player.health -= 20
		can_damage=false
		damage_timer=cooldown
		
	
func slam_attack():
	
	$arm1.rotation_degrees.x = -90
	$arm2.rotation_degrees.x = -90
	velocity.y+= 10
	$slam.play()
	await get_tree().create_timer(0.5).timeout
	$arm1.rotation_degrees.x = 0
	$arm2.rotation_degrees.x = 0
	player.velocity.y += 30
	
func update_progress_bar():
	$SubViewport/ProgressBar.value=enemy_health
