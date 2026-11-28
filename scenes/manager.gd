extends Node3D

@export var player : Node3D
@export var world_canvas : CanvasLayer
@export var viewport_canvas : CanvasLayer
@export var camera : Camera3D
@export var vision_calculator : Node2D
@export var crosshair : Node2D
@export var enemy_manager : Node3D
@export var procedural_gen : Node3D

func _ready() -> void:
	if procedural_gen:
		await procedural_gen.generate()
	if enemy_manager:
		enemy_manager.create_children()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	player.move(delta)
	camera.sync_camera()
	vision_calculator.calculate()
	if crosshair:
		crosshair.move()
	world_canvas.sync(delta)
	player.aim(delta)
	viewport_canvas.sync(delta)
	enemy_manager.update(delta)
