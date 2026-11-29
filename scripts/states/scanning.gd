extends State

var actor : Node3D

var timer := 0.0
var start_angle 

@export var scan_speed : float
func handle_input(_event: InputEvent) -> void:
	pass

func update(delta: float) -> void:
	
	
	actor.rotate_y(delta*scan_speed)
	timer+=delta*scan_speed
	
	if timer >= 2*PI:
		transition.emit("Patrolling")
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_pos = Vector2(player.global_position.x,player.global_position.z)
		if circle_intersects_polygon(player_pos, 0.2,PackedVector2Array(actor.vision_area.final_points)):
			transition.emit("Engaged")

func physics_update(_delta: float) -> void:
	pass

func enter(_previous_state_path: String, _data := {}) -> void:
	start_angle = actor.rotation
	timer = 0.0

func exit() -> void:
	pass

func circle_intersects_polygon(circle_center: Vector2, radius: float, polygon: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(circle_center, polygon):
		return true
	
	var point_count := polygon.size()
	
	for i in range(point_count):
		var edge_start := polygon[i]
		var edge_end := polygon[(i + 1) % point_count]
		var closest_point := Geometry2D.get_closest_point_to_segment(circle_center, edge_start, edge_end)
		if circle_center.distance_to(closest_point) <= radius:
			return true
	return false
