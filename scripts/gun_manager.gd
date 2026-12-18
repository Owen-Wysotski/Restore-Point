extends Node3D

@export var casings : Node3D
@export var audio : AudioStreamPlayer3D
@export var actor : Node3D
@export_flags_3d_physics var collision_mask := 1
@export var hit_particles: PackedScene
@export var max_range : float
@export var debug = false
@export var trail_scene: PackedScene
@export var tracer_speed := 700.0
@export var fade_time := 0.6

func update(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		casings.spawn_casing()
		shoot()

func shoot():
	var space := actor.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	var origin := actor.global_position + Vector3.UP
	query.from = origin
	query.collision_mask = collision_mask

	var dir3 := -actor.transform.basis.z
	var rotated = dir3.rotated(Vector3.UP, randf_range(-actor.accuracy, actor.accuracy))
	query.to = origin + rotated * max_range

	var result := space.intersect_ray(query)
	var end_point: Vector3 = query.to if result.is_empty() else result.position

	_spawn_trail(origin, end_point)

	audio.pitch_scale = randf_range(0.95, 1.05)
	audio.play()

	if result.is_empty():
		return

	var particles = hit_particles.instantiate()
	get_tree().root.add_child(particles)
	particles.position = result.position
	particles.emitting = true

	if result.collider.is_in_group("enemy"):
		result.collider.damage(1, result.position, result.normal)

	if result.collider.is_in_group("player"):
		result.collider.damage(1, result.position, result.normal, rotated)

func _spawn_trail(from: Vector3, to: Vector3) -> void:
	if trail_scene == null:
		return

	var trail := trail_scene.instantiate() as Trail3D
	if "trail_material" in actor:
		trail.material = actor.trail_material
	get_tree().root.add_child(trail)
	trail.global_position = from
	trail.emitting = true

	await get_tree().process_frame
	await get_tree().process_frame

	var duration := from.distance_to(to) / tracer_speed
	var tween := trail.create_tween()
	tween.tween_property(trail, "global_position", to, duration)
	await tween.finished

	trail.global_position = to
	await get_tree().process_frame
	
	var fade := trail.create_tween()
	fade.tween_property(trail, "color:a", 0.0, fade_time)
	await fade.finished

	if is_instance_valid(trail):
		trail.queue_free()
