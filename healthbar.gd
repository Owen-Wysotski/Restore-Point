extends ProgressBar

func _init() -> void:
	Signals.connect("health_change",update_ui)

func update_ui(amount):
	value = value + amount
	
