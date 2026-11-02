extends Polygon2D

@export var unseen_area : Polygon2D
var unseen_polys : Array[PackedVector2Array]
@export var unseen_display : Node2D
@export var calculating := false

func update_vision(points:Array[Vector2]):
	polygon = points
	if calculating:
		for child in unseen_display.get_children():
			child.queue_free()
		
		var polygons : Array[PackedVector2Array]
		
		if !unseen_polys:
			polygons = Geometry2D.clip_polygons(unseen_area.polygon,points)
		else:
			polygons = []
			for shape in unseen_polys:
				polygons+=Geometry2D.clip_polygons(shape,points)
		
		var no_holes :Array[PackedVector2Array] = polygons
		
		while has_holes(no_holes):
			no_holes = fix_holes(no_holes)
		
		var count = 0
		for shape in no_holes:
			var is_hole = Geometry2D.is_polygon_clockwise(shape)
			var poly = Polygon2D.new()
			poly.polygon = shape
			if is_hole:
				print("hole removal failed")
				poly.color = Color.BLUE
				unseen_display.add_child(poly)
			else:
				poly.color = Color.BLACK
				unseen_display.add_child(poly)
				count+=1
		unseen_polys = no_holes

func fix_holes(polygons:Array[PackedVector2Array]):
	var holes :Array[PackedVector2Array]= []
	var no_holes :Array[PackedVector2Array] = []
	for shape in polygons:
		var is_hole = Geometry2D.is_polygon_clockwise(shape)
		if is_hole:
			holes.append(shape)
		else:
			no_holes.append(shape)
	Geometry2DUtil.slice_polygons_with_holes(no_holes,holes)
	return no_holes

func has_holes(polygons:Array[PackedVector2Array]):
	for polygon in polygons:
		if Geometry2D.is_polygon_clockwise(polygon):
			return true
	return false
