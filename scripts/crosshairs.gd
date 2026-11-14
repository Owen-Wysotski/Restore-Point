extends Node2D

@export var minimum_size :float=0.03
@export var player : CharacterBody3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func move():
	queue_redraw()

func _draw() -> void:
	var mouse_pos := get_global_mouse_position()
	var player_pos := Vector2(player.global_position.x, player.global_position.z)
	var dist := (mouse_pos - player_pos).length()
	
	var radius = dist * rad_to_deg(tan(deg_to_rad(player.accuracy)))
	radius = clampf(radius, minimum_size, 30)
	
	draw_circle(mouse_pos, 0.03, Color.WHITE, true)
	
	var pos2 = player_pos - Vector2.from_angle(-player.rotation.y + PI / 2) * dist
	draw_circle(pos2, radius, Color.WHITE, false)
