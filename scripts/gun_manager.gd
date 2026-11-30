extends Node3D

@export var casings : Node3D
@export var audio : AudioStreamPlayer3D
@export var actor : Node3D
@export_flags_3d_physics var collision_mask := 1
@export var hit_particles: PackedScene
@export var max_range : float
@export var debug = false

func update(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		casings.spawn_casing()
		shoot()

func shoot():
	var space := actor.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.from = actor.global_position + Vector3.UP
	query.collision_mask = collision_mask
	
	var dir3 := -actor.transform.basis.z 
	var rotated = dir3.rotated(Vector3.UP, randf_range(-actor.accuracy,actor.accuracy))
	query.to = actor.global_position + Vector3.UP + rotated * max_range
	
	var result := space.intersect_ray(query)
	
	if result.is_empty():
		return
	
	var particles = hit_particles.instantiate()
	get_tree().root.add_child(particles)
	particles.position = result.position
	particles.emitting = true
	
	if result.collider.is_in_group("enemy"):
		result.collider.damage(1,result.position,result.normal)
	
	if result.collider.is_in_group("player"):
		result.collider.damage(1,result.position,result.normal,rotated)
	
	audio.pitch_scale = randf_range(0.95,1.05)
	audio.play()
