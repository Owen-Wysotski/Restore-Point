extends State

var actor : Node3D

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	#prevents enemies from randomly spawning in already facing the player
	#NOTE: this only works because the player spawns in the top left. For finished generation, this will have to be changed
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_pos = Vector2(player.global_position.x,player.global_position.z)
		if circle_intersects_polygon(player_pos, 0.2,PackedVector2Array(actor.vision_area.final_points)) and !player.has_moved:
			actor.look_at(Vector3(actor.global_position.x,0.0,actor.global_position.z) + Vector3(1,actor.global_position.y,1),Vector3.UP)
			return
	
	
	if player:
		var player_pos = Vector2(player.global_position.x,player.global_position.z)
		if circle_intersects_polygon(player_pos, 0.2,PackedVector2Array(actor.vision_area.final_points)):
			transition.emit("Engaged")

func physics_update(_delta: float) -> void:
	pass

func enter(_previous_state_path: String, _data := {}) -> void:
	pass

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
