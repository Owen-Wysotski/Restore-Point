extends Camera3D

@export var player: CharacterBody3D

func sync_camera():
	if player:
		global_position.x = player.global_position.x
		global_position.z = player.global_position.z
