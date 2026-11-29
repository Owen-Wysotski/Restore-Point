extends Node2D

@export var actor: Node3D
@export_flags_3d_physics var vision_mask := 1
@export var vision_shapes: Array[Polygon2D]
@export var debug := false

@export var fov_angle: float = 2*PI/3
@export var vision_range: float = 30.0

var wall_corners: Array[PackedVector2Array] = []
var points: Array[Array]
var target_pos: Array[Vector2] = []
var final_points : Array[Vector2]
var left_edge
var right_edge


const angle_offset = 0.0005

func _ready() -> void:
	wall_points()

func wall_points():
	for wall in get_tree().get_nodes_in_group("walls"):
		wall_corners.append(wall.get_poly())

func calculate():
	sync_to_actor()
	populate_points()
	raycasts()
	draw_shape()
	if debug:
		queue_redraw()

func sync_to_actor() -> void:
	var p := actor.global_position
	global_position = Vector2(p.x, p.z)
	var fwd := -actor.global_basis.z
	global_rotation = Vector2(fwd.x, fwd.z).angle()

func populate_points():
	points.clear()
	var player_angle = global_rotation
	left_edge = player_angle - fov_angle/2
	right_edge = player_angle + fov_angle/2
	
	points.append([global_position, left_edge])
	points.append([global_position, right_edge])
	
	var corner_count = 0
	for corners in wall_corners:
		for pointpos in corners:
			if global_position.distance_to(pointpos) > vision_range:
				continue
			corner_count+=1
			var base_angle = global_position.angle_to_point(pointpos)
			
			if fposmod(base_angle - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle])
			if fposmod(base_angle - angle_offset - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle - angle_offset])
			if fposmod(base_angle + angle_offset - left_edge, PI*2) <= fov_angle:
				points.append([pointpos, base_angle + angle_offset])
	
	if debug:
		print("Corners seen: " + str(corner_count))
	
	points.sort_custom(sort_ascending)

func sort_ascending(a, b):
	return fposmod(a[1] - left_edge, PI*2) < fposmod(b[1] - left_edge, PI*2)

func raycasts():
	target_pos.clear()
	target_pos.append(Vector2.ZERO)
	
	var space := actor.get_world_3d().direct_space_state
	var origin := actor.global_position + Vector3(0,1,0)
	
	var query := PhysicsRayQueryParameters3D.new()
	query.from = origin
	query.collision_mask = vision_mask
	if actor is CollisionObject3D:
		query.exclude = [actor.get_rid()]
		
	for point in points:
		var dir2 := Vector2.from_angle(point[1])
		var dir3 := Vector3(dir2.x, 0.0, dir2.y)
		query.to = origin + dir3 * vision_range
		
		var result := space.intersect_ray(query)
		
		var end : Vector3 = result.position if result else query.to
		target_pos.append(to_local(Vector2(end.x, end.z)))
		
	target_pos.append(Vector2.ZERO)

func draw_shape():
	if target_pos.size() < 3:
		return
	
	#change points to be relative to player's transform
	var adjusted_targets : Array[Vector2]
	for item in target_pos:
		var xform = Transform2D(global_rotation, global_position)
		adjusted_targets.append(xform * item)
	
	#Merges close proximity points to prevent floating point errors from creating overlapping points that make polygons fail to draw
	var no_close = merge_close_points(adjusted_targets,0.02)
	
	#Removes unneccesary collinear points to reduce number of operations (meaning less failure points) and lag
	var no_collinear = remove_collinear_points(no_close,0.0005)
	
	#Send this shape to the fog of war effect so it can subtract it
	for vision_shape in vision_shapes:
		vision_shape.update_vision(no_collinear)
	
	final_points = no_collinear

func _draw():
	#NOTE: this draws the points from before near and collinear points are removed
	if debug and target_pos.size() > 0:
		var last_point = target_pos[0]
		for point in target_pos:
			draw_circle(point,0.1,Color.HOT_PINK,true)
			draw_line(last_point,point,Color.BLUE)
			last_point = point
		
		var point_count = 0
		for point in final_points:
			point_count+=1
		#print(point_count)

func merge_close_points(pts: Array[Vector2], epsilon) -> Array[Vector2]:
	var cleaned: Array[Vector2] = []
	for p in pts:
		if cleaned.is_empty() or cleaned[-1].distance_to(p) > epsilon:
			cleaned.append(p)
	if cleaned.size() > 1 and cleaned[0].distance_to(cleaned[-1]) <= epsilon:
		cleaned.pop_back()
	return cleaned

func remove_collinear_points(pts: Array[Vector2], epsilon) -> Array[Vector2]:
	#This "changed" variable allows the loop to break and continue iterating from the start after changing values (you don't want to edit an array while you iterate through it)
	#If the added time from doing this causes lag in the future, potentially we can save the position and resume from there.
	#A similar function exists in vision_shape that works with PackedVector2Arrays
	var changed := true
	while changed and pts.size() > 3:
		changed = false
		for i in pts.size():
			var a := pts[(i - 1 + pts.size()) % pts.size()]
			var b := pts[i]
			var c := pts[(i + 1) % pts.size()]
			if absf((b - a).cross(c - b)) < epsilon:
				pts.remove_at(i)
				changed = true
				break
	return pts
