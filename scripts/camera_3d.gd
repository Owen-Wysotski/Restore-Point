extends Camera3D

@export var player: CharacterBody3D
var offset_distance = 2.0
@export var default_offset = 0.0
@export var aim_offset = 8.0
var current_offset : Vector3 = Vector3.ZERO

var min_offset_distance : float
@export var min_default_distance : float
@export var min_aim_distance : float
var max_offset_distance : float
@export var max_default_distance : float
@export var max_aim_distance : float

func sync_camera():
	if player:
		global_position.x = player.global_position.x
		global_position.z = player.global_position.z
	
	var target_dir2 = Vector2(player.distance_to_target.x,player.distance_to_target.z).normalized()
	
	#offset camera in view direction
	var unit_vec =  target_dir2# Vector2.from_angle(-player.rotation.y+PI/2)
	
	#if aiming, increase camera offset
	if Input.is_action_pressed("aim"):
		offset_distance = aim_offset
		min_offset_distance = min_aim_distance
		max_offset_distance = max_aim_distance
	else:
		offset_distance = default_offset
		min_offset_distance = min_default_distance
		max_offset_distance = max_default_distance
	
	#find target pos
	var target = Vector3(unit_vec.x,0,unit_vec.y)*offset_distance
	
	#lerp target pos based on mouse proximity
	var ratio = clamp(inverse_lerp(min_offset_distance,max_offset_distance,player.distance_to_target.length()),0,1)
	target = target*ratio
	
	#Ease camera towards target pos
	var difference = target - current_offset
	current_offset += difference*0.2
	global_position-=current_offset
