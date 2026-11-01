extends StaticBody3D
class_name VisionWall

@export var footprint := Vector2(4, 0.5)   # x/z size, matches BoxShape3D

var proxy: StaticBody2D

func _exit_tree() -> void:
	if proxy:
		proxy.queue_free()

func get_footprint_corners() -> PackedVector2Array:
	var shape_node: CollisionShape3D = $CollisionShape3D
	var size: Vector3 = shape_node.shape.size
	var t: Transform3D = shape_node.global_transform
	var out := PackedVector2Array()
	for sx in [-0.5, 0.5]:
		for sz in [-0.5, 0.5]:
			var p: Vector3 = t * Vector3(sx * size.x, 0.0, sz * size.z)
			out.append(Vector2(p.x, p.z))   # 3D (x, z) -> 2D (x, y)
	return out
