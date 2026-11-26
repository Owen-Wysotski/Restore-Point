extends Node
class_name room_data
var rooms: Dictionary[int, Room]
var occupancy: Dictionary[Vector2i, int]

func add_room(id:int,x:int,y:int,w:int,h:int):
	rooms[id] = Room.new(id,x,y,w,h)
	for i in range(x,w+x):
		for j in range(y,h+y):
			occupancy[Vector2i(i,j)] = id

func is_occupied(tile:Vector2i) -> bool:
	return occupancy.has(tile)

func adjacent_tiles(room_id:int) -> Array[Vector2]:
	var array : Array[Vector2] = []
	
	if !rooms.has(room_id):
		return array
	
	var room = rooms[room_id]
	for i in range(room.w):
		array.append(Vector2i(room.x+i,room.y-1))
		array.append(Vector2i(room.x+i,room.y+room.h))
	for j in range(room.h):
		array.append(Vector2i(room.x-1,room.y+j))
		array.append(Vector2i(room.x+room.w,room.y+j))
	
	var build : Array[Vector2] = []
	for pos in array:
		if !is_occupied(pos):
			build.append(pos)
	
	return build
