extends Control

@export var fade_speed := 2.0

func _process(delta: float) -> void:
	modulate.a-=delta*2
	if modulate.a == 0:
		queue_free()
