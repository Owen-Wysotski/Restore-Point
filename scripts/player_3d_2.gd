extends CharacterBody3D


var speed_level : int = 2
@export var speed := 5.0
@export var vision_calculator : Node2D
@export var camera: Camera3D
@export var animation_tree: AnimationTree
var distance_to_target = Vector3.ZERO

func _ready() -> void:
	Signals.emit_signal("speed_change",speed_level)

func get_input() -> void:
	var input_direction := Input.get_vector("left", "right", "up", "down")
	
	if Input.is_action_just_pressed("scroll_down"):
		if speed_level > 1:
			speed_level -= 1
			Signals.emit_signal("speed_change",speed_level)
	if Input.is_action_just_pressed("scroll_up"):
		if speed_level < 4:
			speed_level += 1
			Signals.emit_signal("speed_change",speed_level)
	
	speed = speed_level*3
	
	velocity = Vector3(input_direction.x, 0.0, input_direction.y) * speed
	look_at_mouse()

func look_at_mouse() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := Vector3.DOWN
	
	var plane := Plane(Vector3.UP, global_position.y)
	var result = plane.intersects_ray(ray_origin + camera.global_position-global_position, ray_dir)
	
	if result == null:
		return
	
	var target: Vector3 = result
	look_at(target, Vector3.UP)
	distance_to_target = global_position-target

func update_locomotion(velocity: Vector3, delta: float) -> void:
	var direction := velocity.normalized()
	var local_direction := global_transform.basis.inverse() * direction
	var blend_position := Vector2(local_direction.x, -local_direction.z)
	var current_position := Vector2(animation_tree.get("parameters/blend_position"))
	var smoothing := 10.0
	var weight := 1.0 - exp(-smoothing * delta)
	animation_tree.set("parameters/TimeScale/scale", 3.0) 
	animation_tree.set("parameters/blend_position", current_position.lerp(blend_position, weight))

func _physics_process(delta: float) -> void:
	get_input()
	move_and_slide()
	vision_calculator.calculate()
	camera.sync_camera()
	update_locomotion(velocity, delta)
