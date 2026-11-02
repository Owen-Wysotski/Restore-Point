extends CanvasLayer

@export var camera: Camera3D

func _process(_delta: float) -> void:
	var vp_size := get_viewport().get_visible_rect().size
	
	var pixels_per_unit: float
	if camera.keep_aspect == Camera3D.KEEP_WIDTH:
		pixels_per_unit = vp_size.x / camera.size
	else:
		pixels_per_unit = vp_size.y / camera.size
	
	var basis_xf := Transform2D(camera.global_rotation.y,
			Vector2(pixels_per_unit, pixels_per_unit), 0.0, Vector2.ZERO)
	
	var cam_xz := Vector2(camera.global_position.x, camera.global_position.z)
	
	var t := basis_xf
	t.origin = vp_size * 0.5 - basis_xf * cam_xz
	transform = t
