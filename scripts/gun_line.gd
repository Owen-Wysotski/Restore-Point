extends Line2D

var timer : float = 0.0
@export_flags_3d_physics var vision_mask := 1
@export var actor : Node3D

# Called when the node enters the scene tree for the first time.
func shoot(start:Vector3, end):
	timer = 0.05
	show()
	var query := PhysicsRayQueryParameters3D.new()
	query.from = start
	query.collision_mask = vision_mask
	points = PackedVector2Array([start,get_global_mouse_position()])
	
	var dir3 := start - Vector3(get_global_mouse_position().x,0,get_global_mouse_position().y)
	query.to = dir3
	

func _process(delta: float) -> void:
	timer-=delta
	if timer <= 0:
		hide()
