extends State

var actor : Node3D
var timer : = 0.0
@export var shot_interval : float

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	
	var player = get_tree().get_first_node_in_group("player")
	
	if actor.alive:
		timer += _delta
		if timer >= shot_interval:
			timer = 0.0
			actor.gun_manager.shoot()
		var target = Vector3(player.global_position.x, actor.global_position.y, player.global_position.z)
		actor.look_at(target,Vector3.UP)
	
	if player:
		var player_pos = Vector2(player.global_position.x,player.global_position.z)
		if not circle_intersects_polygon(player_pos, 0.2,PackedVector2Array(actor.vision_area.final_points)):
			transition.emit("Pursuing")

func physics_update(_delta: float) -> void:
	pass

func enter(previous_state_path: String, data := {}) -> void:
	print("entered")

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
