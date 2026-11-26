extends Node3D

@export var vision_calculator : Node2D
@export var walls_parent : NavigationRegion3D
@export var wall_scene : PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RoomData.add_room(0,0,0,10,10)
	var polys = poly_room(RoomData.rooms[0], Vector2(0.5,0.5))
	for poly in polys:
		var wall = wall_scene.instantiate()
		wall.collision_polygon.polygon = poly
		walls_parent.add_child(wall)
	vision_calculator.wall_points()
	print(RoomData.adjacent_tiles(0))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func poly_room(room: Room, thickness : Vector2) -> Array[PackedVector2Array]:
	var rect :Array[PackedVector2Array] = [poly_rect(room.w,room.h,Vector2.ZERO)]
	var hole :Array[PackedVector2Array] = [poly_rect(room.w-2*thickness.x,room.h-2*thickness.y,thickness)]
	Geometry2DUtil.slice_polygons_with_holes(rect,hole)
	return rect

func poly_rect(width:float, height:float, pos: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		pos,
		pos+Vector2(width,0.0),
		pos+Vector2(width,height),
		pos+Vector2(0.0,height),
	])
