extends CPUParticles3D

@export var health: float = 3.0

func _on_finished() -> void:
	queue_free()
