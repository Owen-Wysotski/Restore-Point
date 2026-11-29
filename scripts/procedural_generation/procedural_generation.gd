extends Node3D

@export var vision_calculator : Node2D
@export var walls_parent : NavigationRegion3D
@export var wall_scene : PackedScene
@export var navigation_region :NavigationRegion3D
@export var enemy_manager : Node3D
@export var enemy_scene: PackedScene
@export var mesh_scene : PackedScene

func generate():
	RoomData.clear()
	RoomData.add_room(0,0,randi_range(20,30),randi_range(20,30))
	RoomData.binary_space_partition(1,4)
	RoomData.add_doors()
	var all_poly :Array[PackedVector2Array]= []
	var all_mesh_poly :Array[PackedVector2Array]=[]
	for key in RoomData.rooms.keys():
		all_poly = all_poly + poly_room(RoomData.rooms[key], Vector2(0.25,0.25),0.05)
		all_mesh_poly = all_mesh_poly + poly_room(RoomData.rooms[key], Vector2(0.3,0.3),0.0)
	
	all_poly = merge_polygons(all_poly)
	
	all_mesh_poly = merge_polygons(all_mesh_poly)
	
	for poly in all_poly:
		instance_poly(poly)
	
	for poly in all_mesh_poly:
		instance_poly_mesh(poly)
	
	vision_calculator.wall_points()
	
	navigation_region.bake_navigation_mesh()
	await navigation_region.bake_finished
	
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()

func instance_poly_mesh(poly):
	var csg :CSGPolygon3D = mesh_scene.instantiate()
	csg.polygon = poly
	await get_tree().process_frame
	var baked_mesh: ArrayMesh = csg.bake_static_mesh()
	
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = baked_mesh
	add_child(mesh_instance)
	mesh_instance.rotation.x = deg_to_rad(90)
	
	csg.queue_free()

func instance_enemy():
	var options : Array[Room] = RoomData.rooms.values()
	
	#NOTE:currently hardcoded to check for the top left room. this will need to change later
	options.erase(RoomData.rooms[RoomData.occupancy[Vector2i(1,1)]])
	var room = options.pick_random()
	
	var enemy = enemy_scene.instantiate()
	enemy_manager.add_child(enemy)
	enemy.position = Vector3(room.x + randf_range(1,room.w-1),1.0, room.y + randf_range(1,room.h-1))
	var observed_door_pos = room.doors.keys().pick_random()
	var target = Vector3(observed_door_pos.x, enemy.global_position.y, observed_door_pos.y) + Vector3(0.5,0.0,0.5)
	enemy.look_at(target, Vector3.UP)

func instance_room(id:int):
	var polys = poly_room(RoomData.rooms[id], Vector2(0.25,0.25), 0.0)
	for poly in polys:
		instance_poly(poly)

func instance_poly(poly:PackedVector2Array):
	var wall = wall_scene.instantiate()
	wall.collision_polygon.polygon = poly
	walls_parent.add_child(wall)

func poly_room(room: Room, thickness : Vector2, door_padding:float) -> Array[PackedVector2Array]:
	var pos = Vector2(room.x,room.y)
	var rect :Array[PackedVector2Array] = [poly_rect(room.w,room.h,pos)]
	var hole :Array[PackedVector2Array] = [poly_rect(room.w-2*thickness.x,room.h-2*thickness.y,pos+thickness)]
	if room.doors.keys().size() > 0:
		var poly = rect
		for door_pos in room.doors.keys():
			var door_pos2 : Vector2 = Vector2(door_pos)
			var door = PackedVector2Array([
				Vector2(-door_padding,-door_padding) + door_pos2,
				Vector2(door_padding,-door_padding) + door_pos2 + Vector2.RIGHT,
				Vector2(door_padding,door_padding) + door_pos2 + Vector2.RIGHT + Vector2.DOWN,
				Vector2(-door_padding,door_padding) + door_pos2 + Vector2.DOWN
				#door_pos2,
				#door_pos2+Vector2.RIGHT,
				#door_pos2+Vector2.RIGHT+Vector2.DOWN,
				#door_pos2+Vector2.DOWN
			])
			var new_poly = []
			for shape in poly:
				new_poly = new_poly + Geometry2D.clip_polygons(shape,door)
			poly = new_poly
		var new_rect :Array[PackedVector2Array]= []
		for shape in poly:
				new_rect = new_rect + Geometry2D.clip_polygons(shape,hole[0])
		rect = new_rect
		return rect
	else:
		Geometry2DUtil.slice_polygons_with_holes(rect,hole)
		return rect

func poly_rect(width:float, height:float, pos: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		pos,
		pos+Vector2(width,0.0),
		pos+Vector2(width,height),
		pos+Vector2(0.0,height),
	])

static func merge_polygons(polygons: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	for p in polygons:
		if p.size() >= 3:
			result.append(p)
	
	var i := 0
	while i < result.size():
		var merged_something := false
		var j := i + 1
		while j < result.size():
			var merged := _try_merge(result[i], result[j])
			if merged.is_empty():
				j += 1
				continue
			
			result[i] = merged
			result.remove_at(j)
			merged_something = true
			j = i + 1
		
		if merged_something:
			i = 0
		else:
			i += 1
	return result

static func _try_merge(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var out: Array[PackedVector2Array] = Geometry2D.merge_polygons(a, b)
	if out.size() != 1:
		return PackedVector2Array()
	return out[0]
