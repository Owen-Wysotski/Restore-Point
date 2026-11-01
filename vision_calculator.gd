extends Node2D

@export var actor: Node3D
@export var eye_height := 1.5
@export_flags_3d_physics var vision_mask := 1
@export var vision_shape: Polygon2D
@export var debug := false

@export var fov_angle: float = 2*PI/3
@export var vision_range: float = 30.0

var wall_corners: Array[PackedVector2Array] = []
var points: Array[Array]
var target_pos: Array[Vector2]
var left_edge
var right_edge

const ANGLE_OFFSET = 0.01

func _ready() -> void:
	#this only happens once, so anything that moves needs to sync again
	for wall in get_tree().get_nodes_in_group("walls"):
		wall_corners.append(wall.get_footprint_corners())

func _physics_process(_delta: float) -> void:   # 3D raycasts must happen in physics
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
	
	for corners in wall_corners:
		for pointpos in corners:
			if global_position.distance_to(pointpos) > vision_range:
				continue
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
	
	var space := actor.get_world_3d().direct_space_state
	var origin := actor.global_position + Vector3.UP * eye_height
	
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
		var end3: Vector3 = result.position if result else query.to
		target_pos.append(to_local(Vector2(end3.x, end3.z)))
		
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
