extends Node3D

@export var casing : PackedScene
@export var player : CharacterBody3D

func spawn_casing():
	var instance = casing.instantiate()
	get_tree().root.add_child(instance)
	instance.position = global_position
	
	var player_angle = Vector2.from_angle(-player.rotation.y + randfn(0.0,0.1) + PI/4)
	var angle = Vector3(player_angle.x,0.0,player_angle.y)
	
	instance.rotation += player.rotation
	instance.apply_central_force((Vector3.UP *  (randf()* 50.0 + 50.0)) + (angle * (randf()* 150.0 + 100.0)))
	instance.apply_torque(Vector3(0,randf()*200,0))
