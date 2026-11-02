extends Node

@onready var camera : Camera3D

func _ready() -> void:
	update_viewport_size()
	get_tree().root.size_changed.connect(update_viewport_size)

func update_viewport_size() -> void:
	self.size = get_tree().root.get_viewport().get_visible_rect().size
	pass
