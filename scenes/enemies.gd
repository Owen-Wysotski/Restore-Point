extends RichTextLabel

var count = 4

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.connect("enemy_dies", update)


func update():
	count -= 1
	text = "Enemies Alive: " + str(count)
