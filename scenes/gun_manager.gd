extends Node3D

@export var casings : Node3D
@export var audio : AudioStreamPlayer3D

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		casings.spawn_casing()
		audio.pitch_scale = randf_range(0.95,1.05)
		audio.play()
