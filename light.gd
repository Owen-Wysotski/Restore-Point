extends Node2D

@export var colliders: Array[Node2D]
@export var vision_shape: Polygon2D
@export var debug:=false

@export var fov_angle : float = 2*PI/3
@export var vision_range : float = 2000
var points: Array[Array]
var target_pos: Array[Vector2]
var left_edge
var right_edge

const ANGLE_OFFSET = 0.01 

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	populate_points()
	raycasts()
	draw_shape()
	if debug:
		queue_redraw()

func populate_points():
	points.clear()
	var player_angle = global_rotation
	left_edge = player_angle - fov_angle/2
	right_edge = player_angle + fov_angle/2
	
	points.append([global_position, left_edge])
	points.append([global_position, right_edge])
	
	for collider in colliders:
		var collider_global = collider.global_position
		
		for point in collider.get_child(0).polygon:
			var pointpos = collider_global + point
			var base_angle = global_position.angle_to_point(pointpos)
			
			if fposmod(base_angle - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle])
			if fposmod(base_angle - ANGLE_OFFSET - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle - ANGLE_OFFSET])
			if fposmod(base_angle + ANGLE_OFFSET - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle + ANGLE_OFFSET])
				
	points.sort_custom(sort_ascending)

func sort_ascending(a, b):
	return fposmod(a[1] - left_edge, PI*2) < fposmod(b[1] - left_edge, PI*2)

func raycasts():
	target_pos.clear()
	target_pos.append(Vector2.ZERO)

	var space_state = get_world_2d().direct_space_state
	
	for point in points:
		var angle = point[1]
		var direction = Vector2.from_angle(angle)
		var to_pos = global_position + (direction * vision_range)
		
		var query = PhysicsRayQueryParameters2D.create(global_position, to_pos)
		
		query.collide_with_bodies = true 
		query.exclude = [self.get_parent()]
		
		var result = space_state.intersect_ray(query)
		
		if result:
			target_pos.append(to_local(result["position"]))
		else:
			target_pos.append(to_local(to_pos))
	
	target_pos.append(Vector2.ZERO)

func draw_shape():
	if target_pos.size() < 3:
		return
	
	#change points to be relative to player's transform
	var adjusted_targets : Array[Vector2]
	for item in target_pos:
		var xform = Transform2D(global_rotation, global_position)
		adjusted_targets.append(xform * item)
	
	#prevents floating point errors causing close proximity points to overlap and fail to draw
	#Note: this needs to be the last thing you do after determining each point's true position. adjusting them after can reintroduce floating point erorrs
	var new_targets : Array[Vector2]
	for item in adjusted_targets:
		var x = snapped(item.x, 0.001)
		var y = snapped(item.y, 0.001)
		var target = Vector2(x,y)
		if !new_targets.has(target):
			new_targets.append(Vector2(x,y))
	
	vision_shape.update_vision(new_targets)

func _draw():
	if debug:
		var last_point = target_pos[0]
		for point in target_pos:
			draw_circle(point,3,Color.HOT_PINK,true)
			draw_line(last_point,point,Color.BLUE)
			last_point = point
