extends Node3D

@export var vision_calculator : Node2D
@export var walls_parent : NavigationRegion3D
@export var wall_scene : PackedScene
@export var navigation_region :NavigationRegion3D
@export var enemy_manager : Node3D
@export var enemy_scene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RoomData.add_room(0,0,randi_range(20,30),randi_range(20,30))
	RoomData.binary_space_partition(1,4)
	RoomData.add_doors()
	var all_poly :Array[PackedVector2Array]= []
	for key in RoomData.rooms.keys():
		all_poly = all_poly + poly_room(RoomData.rooms[key], Vector2(0.25,0.25))
	
	for poly in all_poly:
		instance_poly(poly)
	
	vision_calculator.wall_points()
	
	#navigation_region.bake_navigation_mesh()
	
	print(RoomData.rooms.size())
	print(walls_parent.get_children().size())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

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
