extends HBoxContainer

@export var rects : Array[ColorRect]
@export var full_color : Color
@export var empty_color : Color

func _init() -> void:
	Signals.connect("speed_change",update_ui)

func update_ui(amount):
	for rect in rects:
		rect.color = empty_color
	
	if amount <= rects.size():
		for i in range(amount):
			rects[i].color = full_color
