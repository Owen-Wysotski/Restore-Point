extends CanvasLayer

@export var camera: Camera3D

func _process(_delta: float) -> void:
	var vp_size := get_viewport().get_visible_rect().size
	
	var pixels_per_unit = vp_size.y / camera.size
	
	var basis := Transform2D(camera.global_rotation.y,
			Vector2(pixels_per_unit, pixels_per_unit), 0.0, Vector2.ZERO)
	
	var cam_xz := Vector2(camera.global_position.x, camera.global_position.z)
	
	var t := basis
	t.origin = vp_size * 0.5 - basis * cam_xz
	transform = t
