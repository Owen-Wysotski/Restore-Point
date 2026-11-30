extends Control

@export var indicator_scene : PackedScene

func _init() -> void:
	Signals.connect("player_shot",update_ui)

func update_ui(direction):
	var indicator = indicator_scene.instantiate()
	add_child(indicator)
	indicator.rotation = direction.angle()
