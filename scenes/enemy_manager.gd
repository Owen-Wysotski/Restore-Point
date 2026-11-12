extends Node3D

@export var material:Material 
@export var material2:Material

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		child.mesh.set_surface_override_material(0,material)
		child.mesh2.set_surface_override_material(0,material2)
