extends CharacterBody3D

@export var speed := 5.0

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
	var ray_dir := camera.project_ray_normal(mouse_pos)

	var plane := Plane(Vector3.UP, global_position.y)
	var hit = plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		return

	var target: Vector3 = hit
	if target.distance_squared_to(global_position) > 0.0001:
		look_at(target, Vector3.UP)

func _physics_process(_delta: float) -> void:
	get_input()
	move_and_slide()
