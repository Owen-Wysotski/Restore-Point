extends CharacterBody3D

@export var speed := 5.0
@export var vision_calculator : Node2D
@export var camera: Camera3D
var distance_to_target = Vector3.ZERO

func get_input() -> void:
	var input_direction := Input.get_vector("left", "right", "up", "down")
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
	var hit = plane.intersects_ray(ray_origin + camera.global_position-global_position, ray_dir)
	if hit == null:
		return
	
	var target: Vector3 = hit
	look_at(target, Vector3.UP)
	distance_to_target = global_position-target 

func _physics_process(_delta: float) -> void:
	get_input()
	move_and_slide()
	vision_calculator.calculate()
	camera.sync_camera()
