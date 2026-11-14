extends Node2D

@export var minimum_size :float=0.03
@export var player : CharacterBody3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _process(_delta):
	position = get_global_mouse_position()
	queue_redraw()


func _draw() -> void:
	var radius = player.distance_to_target.length() * rad_to_deg(tan(deg_to_rad(player.accuracy)))
	radius = clampf(radius,minimum_size,30)
	draw_circle(Vector2.ZERO,radius,Color.WHITE,false)
