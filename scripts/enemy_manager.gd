extends Node3D

@export var material:Material 
@export var material2:Material
@export var trail_material: Material
@export var make_enemies_visible :bool = false

@export var camera : Camera3D
@export var nav_region : NavigationRegion3D
@export var enemy_counter : RichTextLabel

func create_children():
	for child in get_children():
		if not make_enemies_visible:
			child.mesh.set_surface_override_material(0,material)
			child.mesh2.set_surface_override_material(0,material2)
			child.trail_material = trail_material
		child.camera = camera
		child.wsl.camera = camera
		child.nav_region = nav_region
	enemy_counter.set_count(get_children().size())


func update(delta):
	for child in get_children():
		pass
		child.update(delta)
