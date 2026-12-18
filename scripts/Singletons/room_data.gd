extends Node
class_name room_data

# this is a singleton, you can access its data anywhere with RoomData.rooms

var rooms: Dictionary[int, Room] #stores every room with a unique ID
var occupancy: Dictionary[Vector2i, int] #stores the ids of the room at any given position
var minimum_size : int = 4 #minimum room length/height
var minimum_wall_size_for_door : int = 3 #how large a wall needs to be to have a door
var next_key : int = 0

func clear():
	rooms.clear()
	occupancy.clear()
	next_key = 0

func get_room(position) -> Room:
	var int_pos = Vector2i(position.x, position.z)
	if occupancy.keys().has(int_pos):
		return rooms[occupancy[int_pos]]
	return null

func add_room(x:int,y:int,w:int,h:int) -> int:
	next_key+=1
	var id = next_key
	rooms[id] = Room.new(id,x,y,w,h)
	for i in range(x,w+x):
		for j in range(y,h+y):
			occupancy[Vector2i(i,j)] = id
	return id

#doesn't change occupancy, because this is currently only used in the room splitting function which overwrites occupancies anyways
func remove_room(id:int):
	rooms[id].queue_free()
	rooms.erase(id)

func is_occupied(tile:Vector2i) -> bool:
	return occupancy.has(tile)

#O(N)
func adjacent_tiles(room_id:int) -> Array[Vector2i]:
	var array : Array[Vector2i] = []
	
	if !rooms.has(room_id):
		return array
	
	var room = rooms[room_id]
	for i in range(room.w):
		array.append(Vector2i(room.x+i,room.y-1))
		array.append(Vector2i(room.x+i,room.y+room.h))
	for j in range(room.h):
		array.append(Vector2i(room.x-1,room.y+j))
		array.append(Vector2i(room.x+room.w,room.y+j))
	
	var rebuild : Array[Vector2i] = []
	for pos in array:
		if is_occupied(pos):
			rebuild.append(pos)
	
	return rebuild

#O(N)
func split_room(room_id:int, is_vertical:bool) -> Array[int]:
	var room = rooms[room_id]#O(N)
	var new_rooms : Array[int] = []
	
	if !is_vertical:
		if room.w >= minimum_size*2:
			var split = randi_range(minimum_size,room.w-minimum_size)
			new_rooms.append(add_room(room.x,room.y,split,room.h))
			new_rooms.append(add_room(room.x+split,room.y,room.w-split,room.h))
		else:
			print("room was too small to split horizontally")
			return [room_id]
	else:
		if room.h >= minimum_size*2:
			var split = randi_range(minimum_size,room.h-minimum_size)
			new_rooms.append(add_room(room.x,room.y,room.w,split))
			new_rooms.append(add_room(room.x,room.y+split,room.w,room.h-split))
		else:
			print("room was too small to split vertically")
			return [room_id]
	
	remove_room(room_id)
	return new_rooms

#Uses binary space partitioning to split a room into smaller rooms. 
#"times" is the number of iterations it should attempt, although if the
# rooms get too small it can stop before reaching that number.
func binary_space_partition(room_id: int, times:int):
	var room = rooms[room_id]
	var new_rooms
	if (room.w < minimum_size*2 and room.h < minimum_size*2) or times<=0:
		return
	elif room.w >= minimum_size*2 and room.h >= minimum_size*2:
		if bool(randi() & 1): #50/50
			new_rooms = split_room(room_id,true)
		else:
			new_rooms = split_room(room_id,false)
	elif room.w >= minimum_size*2:
		new_rooms = split_room(room_id,false)
	else:
		new_rooms = split_room(room_id,true)
	
	for id in new_rooms:
		binary_space_partition(id,times-1)
	return

func valid_adjacencies(room_id:int) -> Array[int]:
	var ids :Array[int] = []
	
	if !rooms.has(room_id):
		return ids
	
	var array = adjacent_tiles(room_id)
	
	for pos in array:
		if occupancy.keys().has(pos):
			ids.append(occupancy[pos])
	
	var valids: Array[int] = []
	for pos in array:
		if occupancy.keys().has(pos):
			var id = occupancy[pos]
			if !valids.has(id) and ids.count(id) >= minimum_wall_size_for_door:
				valids.append(id)
	
	return valids

func place_doors_in_adjacent_rooms(room1:Room, room2:Room):
	var options = []
	for i in range(room1.x,room1.w+room1.x):
		for j in range(room1.y,room1.h+room1.y):
			var pos = Vector2i(i,j)
			for tile in adjacent_to_tile(pos):
				if occupancy.keys().has(tile):
					if rooms[occupancy[tile]] == room2:
						options.append(pos)
	
	if options.size() < minimum_wall_size_for_door:
		return
	
	var valids = []
	for tile in options:
		var count = 0
		for pos in adjacent_to_tile(tile):
			if options.has(pos):
				count+=1
		if count > 1:
			valids.append(tile)
	
	var tile = valids.pick_random()
	var tile2
	
	for pos in adjacent_to_tile(tile):
		var roomtest = rooms[occupancy[pos]]
		if roomtest == room2:
			tile2 = pos
	
	room1.doors[tile] = room2
	room2.doors[tile2] = room1

func adjacent_to_tile(tile:Vector2i) -> Array[Vector2i]:
	return [
		tile + Vector2i.UP,
		tile + Vector2i.RIGHT,
		tile + Vector2i.LEFT,
		tile + Vector2i.DOWN
	]

func add_doors():
	for key in rooms.keys():
		var room = rooms[key]
		var adj_rooms = []
		for adj in valid_adjacencies(key):
			adj_rooms.append(rooms[adj])
		
		for room2 in adj_rooms:
			if !room.doors.values().has(room2):
				place_doors_in_adjacent_rooms(room,room2)
