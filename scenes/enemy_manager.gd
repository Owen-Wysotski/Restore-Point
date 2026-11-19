extends Node3D

@export var material:Material 
@export var material2:Material
@export var make_enemies_visible :bool = false

func _ready() -> void:
	for child in get_children():
		if not make_enemies_visible:
			child.mesh.set_surface_override_material(0,material)
			child.mesh2.set_surface_override_material(0,material2)
