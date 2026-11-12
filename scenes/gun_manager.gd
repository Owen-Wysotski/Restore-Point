extends Node3D

@export var casings : Node3D
@export var audio : AudioStreamPlayer3D

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		casings.spawn_casing()
		audio.pitch_scale = randf_range(0.95,1.05)
		audio.play()

#func shoot(start:Vector3, end):
	#var query := PhysicsRayQueryParameters3D.new()
	#query.from = start
	#query.collision_mask = vision_mask
	#points = PackedVector2Array([start,get_global_mouse_position()])
	#
	#var dir3 := start - Vector3(get_global_mouse_position().x,0,get_global_mouse_position().y)
	#query.to = dir3
