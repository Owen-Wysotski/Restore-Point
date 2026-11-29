extends RichTextLabel

var count = 6

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.connect("enemy_dies", update)

func update():
	count -= 1
	text = "Enemies Remaining: " + str(count)
