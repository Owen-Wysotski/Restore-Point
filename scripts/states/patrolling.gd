extends State

var actor : Node3D

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_pos = Vector2(player.global_position.x,player.global_position.z)
		if circle_intersects_polygon(player_pos, 0.2,PackedVector2Array(actor.vision_area.final_points)):
			transition.emit("Engaged")

func physics_update(_delta: float) -> void:
	if actor.alive:
		var destination = actor.nav.get_next_path_position()
		var local_destination = destination - actor.global_position
		local_destination.y = 0
		destination.y=actor.global_position.y
		var direction = local_destination.normalized()
	
		actor.velocity = 5.0*direction
		actor.look_at(destination,Vector3.UP)
		actor.move_and_slide()
	

func enter(previous_state_path: String, data := {}) -> void:
	var player = get_tree().get_first_node_in_group("player")
	actor.nav.target_position = NavigationServer3D.region_get_random_point(actor.nav_region.get_rid(),1,true)
	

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

func _on_navigation_agent_3d_navigation_finished() -> void:
	transition.emit("Scanning")
