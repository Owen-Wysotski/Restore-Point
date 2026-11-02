extends StaticBody3D

@export var collision_polygon: CollisionPolygon3D

func get_footprint_corners() -> PackedVector2Array:
	var new_poly = []
	for point in collision_polygon.polygon:
		new_poly.append(point+Vector2(global_position.x,global_position.z))
	
	return new_poly
