extends Sprite2D


@export var player : CharacterBody3D

func _process(_delta):
	global_position = get_global_mouse_position()
	#queue_redraw()

#this does not work
#func _draw():
	#var player2 = Vector2(player.position.x,player.position.z)
	#var screen = get_global_transform_with_canvas() * player2
	#draw_line(screen,global_position,Color.RED)
