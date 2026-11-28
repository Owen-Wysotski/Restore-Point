extends Node
class_name Room

var id: int
var x: int
var y: int
var w: int
var h: int
var doors: Dictionary[Vector2i,Room]

func _init(_id:int,_x:int,_y:int,_w:int,_h:int):
	id = _id
	x = _x
	y = _y
	w = _w
	h = _h
