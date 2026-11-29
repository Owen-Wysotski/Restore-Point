extends Node3D

@export var vision_calculator : Node2D
@export var walls_parent : NavigationRegion3D
@export var wall_scene : PackedScene
@export var navigation_region :NavigationRegion3D
@export var enemy_manager : Node3D
@export var enemy_scene: PackedScene

func generate():
	RoomData.add_room(0,0,randi_range(20,30),randi_range(20,30))
	RoomData.binary_space_partition(1,4)
	RoomData.add_doors()
	var all_poly :Array[PackedVector2Array]= []
	for key in RoomData.rooms.keys():
		all_poly = all_poly + poly_room(RoomData.rooms[key], Vector2(0.25,0.25))
	
	all_poly = merge_polygons(all_poly)
	
	for poly in all_poly:
		instance_poly(poly)
	
	vision_calculator.wall_points()
	
	navigation_region.bake_navigation_mesh()
	await navigation_region.bake_finished
	
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()
	instance_enemy()
	
	print(RoomData.rooms.size())
	print(walls_parent.get_children().size())
	
	
	

func instance_enemy():
	var room = RoomData.rooms.values().pick_random()
	var enemy = enemy_scene.instantiate()
	enemy_manager.add_child(enemy)
	enemy.position = Vector3(room.x + randf_range(1,room.w-1),1.0, room.y + randf_range(1,room.h-1))
	var observed_door_pos = room.doors.keys().pick_random()
	var target = Vector3(observed_door_pos.x, enemy.global_position.y, observed_door_pos.y) + Vector3(0.5,0.0,0.5)
	enemy.look_at(target, Vector3.UP)

func instance_room(id:int):
	var polys = poly_room(RoomData.rooms[id], Vector2(0.25,0.25))
	for poly in polys:
		instance_poly(poly)

func instance_poly(poly:PackedVector2Array):
	var wall = wall_scene.instantiate()
	wall.collision_polygon.polygon = poly
	walls_parent.add_child(wall)

func poly_room(room: Room, thickness : Vector2) -> Array[PackedVector2Array]:
	var pos = Vector2(room.x,room.y)
	var rect :Array[PackedVector2Array] = [poly_rect(room.w,room.h,pos)]
	var hole :Array[PackedVector2Array] = [poly_rect(room.w-2*thickness.x,room.h-2*thickness.y,pos+thickness)]
	if room.doors.keys().size() > 0:
		var poly = rect[0]
		for door_pos in room.doors.keys():
			var door = PackedVector2Array([
				door_pos,
				door_pos+Vector2i.RIGHT,
				door_pos+Vector2i.RIGHT+Vector2i.DOWN,
				door_pos+Vector2i.DOWN
			])
			poly = Geometry2D.clip_polygons(poly,door)[0]
		rect = Geometry2D.clip_polygons(poly,hole[0])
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
