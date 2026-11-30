extends Node3D

@export var audio : AudioStreamPlayer3D

var delta_dist = 0.0
var step_dist := 1.0

func moved(dist:float):
	if dist == 0.0:
		delta_dist = 0.0
	delta_dist += dist
	if delta_dist >= step_dist:
		delta_dist = 0.0
		
		play()

func play():
	audio.pitch_scale = randf_range(0.80,1.10)
	var room = RoomData.get_room(global_position)
	
	AudioManager.player_reverb.room_size = lerpf(0.15, 0.92, get_room_factor(room.h*room.w))
	
	audio.play()

func get_room_factor(volume: float, min_vol: float = 9.0, max_vol: float = 100.0) -> float:
	var clamped := clampf(volume, min_vol, max_vol)
	return log(clamped / min_vol) / log(max_vol / min_vol)
