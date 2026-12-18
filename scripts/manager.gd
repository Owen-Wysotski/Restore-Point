extends Node3D

@export var player : Node3D
@export var world_canvas : CanvasLayer
@export var viewport_canvas : CanvasLayer
@export var camera : Camera3D
@export var vision_calculator : Node2D
@export var crosshair : Node2D
@export var enemy_manager : Node3D
@export var procedural_gen : Node3D
var finished = false
@export var restart_button : Button
var generation_finished = false

func _ready() -> void:
	if procedural_gen:
		await procedural_gen.generate()
		generation_finished = true
	if enemy_manager:
		enemy_manager.create_children()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if !finished:
		player.move(delta)
		camera.sync_camera()
		vision_calculator.calculate()
		if crosshair:
			crosshair.move()
		world_canvas.sync(delta)
		player.aim(delta)
		viewport_canvas.sync(delta)
		enemy_manager.update(delta)
		
		#temp code
		if player.health <=0:
			GameData.successes = 0
			finished=true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			restart_button.show()
		if enemy_manager.get_children().size() <= 0 and generation_finished:
			GameData.successes += 1
			finished=true
			restart_button.get_child(0).text = "LEVEL COMPLETE"
			restart_button.text = "Continue"
			restart_button.get_child(1).text = "Win streak: " + str(GameData.successes)
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			restart_button.show()

func _on_button_pressed() -> void:
	get_tree().reload_current_scene()
