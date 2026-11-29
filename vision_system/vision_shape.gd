extends Polygon2D

@export var unseen_area : Polygon2D
var unseen_polys : Array[PackedVector2Array]
@export var unseen_display : Node2D
@export var calculating := false
@export var debug := false
@export var unseen_material : Material

func update_vision(points:Array[Vector2]):
	if Geometry2D.triangulate_polygon(PackedVector2Array(points)).is_empty():
		print("the vision polygon failed to draw")
		pass
	else:
		polygon = points
	if calculating:
		pass
		calculate_unseen_shape(points)

func calculate_unseen_shape(points):
	for child in unseen_display.get_children():
		child.queue_free()
	
	var polygons : Array[PackedVector2Array]
	
	#Subtract vision polygon from unseen poylgon
	if !unseen_polys:
		polygons = Geometry2D.clip_polygons(unseen_area.polygon,points)
	else:
		polygons = []
		for shape in unseen_polys:
			polygons+=Geometry2D.clip_polygons(shape,points)
	
	#remove all holes that result from the subtraction
	var no_holes :Array[PackedVector2Array] = polygons
	while has_holes(no_holes):
		no_holes = fix_holes(no_holes)
	
	#merge close points (This was a bad idea, it made the hole cutting seams visible)
	#var close_removed :Array[PackedVector2Array] = []
	#for poly in no_holes:
		#var merged :PackedVector2Array = merge_close_points(poly,0.01)
		#close_removed.append(merged)
	
	#Remove consecutive collinear points along edges
	var collinear_removed :Array[PackedVector2Array] = []
	for poly in no_holes:
		var simple : PackedVector2Array = remove_collinear_points(poly,0.0005)
		collinear_removed.append(simple)
	
	#Stop attempting to draw or save this frame's polygons if any fail
	for shape in collinear_removed:
		if Geometry2D.triangulate_polygon(shape).is_empty():
			print("an unseen polygon failed to draw")
			print(shape)
			pass
			return
	
	#Instantiate polygon nodes to display all resulting polygons
	var count = 0
	for shape in collinear_removed:
		var is_hole = Geometry2D.is_polygon_clockwise(shape)
		var poly = Polygon2D.new()
		poly.polygon = shape
		if is_hole:
			print("hole removal failed")
			poly.color = Color.BLUE
			unseen_display.add_child(poly)
		else:
			poly.color = Color.BLACK
			if debug:
				poly.color.a = 0.5
			unseen_display.add_child(poly)
			count+=1
			poly.material = unseen_material
	
	#Store the new polygon shapes so that the next frame can subtract from it
	unseen_polys = collinear_removed
	
	#Debugging script that prints total point count
	if debug:
		var point_count = 0
		for poly in no_holes:
			for point in poly:
				point_count+=1
		print("Unseen points: " + str(point_count))
	
	#Draws over edges and points if enabled (except for one line on each polygon)
	if debug:
		queue_redraw()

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

func _draw():
	if debug:
		for poly in unseen_polys:
			var last_point = poly[0]
			for point in poly:
				draw_circle(point,0.1,Color.HOT_PINK,true)
				draw_line(last_point,point,Color.BLUE)
				last_point = point

func merge_close_points(pts: PackedVector2Array, epsilon) -> PackedVector2Array:
	var cleaned := PackedVector2Array()
	for p in pts:
		if cleaned.is_empty() or cleaned[-1].distance_to(p) > epsilon:
			cleaned.append(p)
	return cleaned

func remove_collinear_points(pts: PackedVector2Array, epsilon) -> PackedVector2Array:
	#This "changed" variable allows the loop to break and continue iterating from the start after changing values (you don't want to edit an array while you iterate through it)
	#If the added time from doing this causes lag in the future, potentially we can save the position and resume from there.
	#A similar function exists in vision_calculator that works with Array[Vector2] (sorry idk how to overload functions)
	var changed := true
	while changed and pts.size() > 3:
		changed = false
		for i in pts.size():
			var a := pts[(i - 1 + pts.size()) % pts.size()]
			var b := pts[i]
			var c := pts[(i + 1) % pts.size()]
			if absf((b - a).cross(c - b)) < epsilon:
				pts.remove_at(i)
				changed = true
				break
	return pts
