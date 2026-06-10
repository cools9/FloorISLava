extends CharacterBody3D

@export var camera: Camera3D
@onready var enemy = get_node("../Enemy")
@onready var lava = get_node("../lava2")
@onready var lava_rumble = $lava_rumble
@onready var lava_timer=$CanvasLayer/Label
var health_timer=5
var health=100
const SPEED = 10
const JUMP_VELOCITY = 4.5
var has_not_shaked_once = true
var sensitivity=0.1
var rotation_x=0
var rotation_y=0
var has_not_played_rumbling_audio_once=true
var is_sliding=false
var sliding_timer=0
var sliding_direction=Vector3.ZERO

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
func _ready() -> void:
	$lava_noises.play()

func _physics_process(delta: float) -> void:
	
	if lava.timer > 0:
		$CanvasLayer/Label.text=str(snapped(lava.timer, 0.1))
	else:
		$CanvasLayer/Label.text=str(0)
	
	update_health_bar()
	#var overlapping = $Area3D.get_overlapping_bodies()
	if health <= 0:
		get_tree().change_scene_to_file("res://death_scene.tscn")
		return

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#print(overlapping)
	health_timer -= delta
	if health_timer <= 0:
		health_timer=5
		health+=10
		health_regen()
	if has_not_played_rumbling_audio_once == true && lava.is_lava_rising==true:
		lava_rumble.play()
		has_not_played_rumbling_audio_once=false
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_pressed("slide") and !is_sliding:
		is_sliding=true
		sliding_timer=0.5
		camera.position.y=0.5
		sliding_direction=direction
		#camera.position.y=1.09544
	
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		#print("jump")
	
	if Input.is_action_just_pressed("left_click"):
		if is_instance_valid(enemy):
			damage_enemy()
	
	if is_sliding:
		sliding_timer -= delta
		velocity.x = sliding_direction.x * 30
		velocity.z = sliding_direction.z * 30
		if sliding_timer <= 0:
			is_sliding = false
			camera.position.y = 1.09544
	
	if !is_sliding:
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			#print("working ig")
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		#print("yayayaya")
	#print(global_position.x, " ", global_position.y," ",global_position.z)

	if global_position.y<-100:
		global_position=Vector3(0.2927,0.8540,0.0)

	check_what_im_standing_on()
	move_and_slide()
	
	
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion:
		rotation_y -= event.relative.x * sensitivity
		rotation_x -= event.relative.y * sensitivity
		
		rotation_x=clamp(rotation_x,-90,90)
		
		rotation_degrees.y=rotation_y
		camera.rotation_degrees.x=rotation_x
		
		if lava.is_lava_rising==true && has_not_shaked_once==true:
			camera.rotation_degrees.x=randf_range(-5, 5)
			has_not_shaked_once=false
			
func check_what_im_standing_on():
	if is_on_floor():
		for i in range(get_slide_collision_count()):
			var collision = get_slide_collision(i)
			if collision.get_normal().y > 0.5: 
				var collider = collision.get_collider()
				if collider.name != null:
					if collider.name == "StaticBody3D":
						health=0
						#global_position=Vector3(-0.59,6.04,-7.5695)
						#lava.reset()
				
				

func health_regen():
	if health >100:
		health=100
	elif health<0 || health==0:
		lava.reset()
		health=100
		global_position=Vector3(-0.59,6.04,-7.5695)
		
	

func update_health_bar():
	$SubViewport/ProgressBar.value=health
	
var has_not_been_freed=true
func damage_enemy():
	var distance = global_position.distance_to(
		enemy.global_position
	)
	if enemy.enemy_health > 0:
		#print(distance)
		if distance < 30:
			enemy.enemy_health -= 20
			print("DAMDMAMDAMDMAAGE")
	else:
		if health > 0 && has_not_been_freed==true:
			enemy.queue_free()
			has_not_been_freed=false
			get_tree().change_scene_to_file("res://victory.tscn")
		
	
