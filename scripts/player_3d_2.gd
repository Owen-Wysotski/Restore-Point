extends CharacterBody3D


var speed_level : int = 2
@export var speed := 5.0
@export var turn_speed : float = 10.0
@export var vision_calculator : Node2D
@export var camera: Camera3D
@export var animation_tree: AnimationTree
var distance_to_target = Vector3.ZERO
@export var crosshair : Node2D

var mouse_pos_3D : Vector3
var has_moved = false

@export var default_accuracy := 0.5
@export var turn_inaccuracy := 10.0

@export var gun_manager : Node3D
@export var health := 5.0
@export var footsteps : Node3D

@export var trail_material:Material


var accuracy : float = 0.0 #angle in degrees that shots vary from center line (plus or minus)

func _ready() -> void:
	Signals.emit_signal("speed_change",speed_level)
	animation_tree.set("parameters/TimeScale/scale", speed_level)

func get_input() -> void:
	var input_direction := Input.get_vector("left", "right", "up", "down")
	if input_direction != Vector2.ZERO:
		has_moved = true
	
	if Input.is_action_just_pressed("scroll_down"):
		if speed_level > 1:
			speed_level -= 1
			animation_tree.set("parameters/TimeScale/scale", 1.5 + (speed_level-1)*0.5)
			Signals.emit_signal("speed_change",speed_level)
	if Input.is_action_just_pressed("scroll_up"):
		if speed_level < 4:
			speed_level += 1
			animation_tree.set("parameters/TimeScale/scale", speed_level)
			Signals.emit_signal("speed_change",speed_level)
	
	speed = speed_level*3
	
	velocity = Vector3(input_direction.x, 0.0, input_direction.y) * speed

func look_at_mouse(delta) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := cam.project_ray_origin(mouse_pos)
	var ray_dir := Vector3.DOWN
	
	var plane := Plane(Vector3.UP, global_position.y)
	var result = plane.intersects_ray(ray_origin, ray_dir)
	
	if result == null:
		return
	
	mouse_pos_3D = result
	var to_target := mouse_pos_3D - global_position
	to_target.y = 0.0
	var diff = -to_target.signed_angle_to(-global_transform.basis.z, Vector3.UP)
	var angle_change = 0
	
	accuracy = deg_to_rad(default_accuracy)
	if diff > turn_speed* delta or diff < -turn_speed* delta:
		accuracy += deg_to_rad(turn_inaccuracy)
	
	
	angle_change = clampf(diff, -turn_speed * delta, turn_speed * delta)
	rotation.y += angle_change

func update_locomotion(_velocity: Vector3, delta: float) -> void:
	var direction := _velocity.normalized()
	var local_direction := global_transform.basis.inverse() * direction
	var blend_position := Vector2(local_direction.x, -local_direction.z)
	var current_position := Vector2(animation_tree.get("parameters/BlendSpace2D/blend_position"))
	var smoothing := 10.0
	var weight := 1.0 - exp(-smoothing * delta)
	animation_tree.set("parameters/BlendSpace2D/blend_position", current_position.lerp(blend_position, weight))

func save_dist():
	distance_to_target = global_position - mouse_pos_3D

func move(_delta: float) -> void:
	get_input()
	
	var start = global_position
	move_and_slide()
	footsteps.moved(start.distance_to(global_position))
	
func aim(delta: float) -> void:
	look_at_mouse(delta)
	save_dist()
	update_locomotion(velocity, delta)
	gun_manager.update(delta)

func damage(amount, _location, normal, direction):
	health -= amount
	Signals.emit_signal("health_change", -amount)
	Signals.emit_signal("player_shot", Vector2(direction.x,direction.z).normalized())
