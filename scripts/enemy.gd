extends CharacterBody3D

@export var health: float = 3.0
@export var mesh :MeshInstance3D
@export var mesh2 :MeshInstance3D
@export var alive = true
@export var vision_area: Node2D
@export var wsl : CanvasLayer
@export var camera : Camera3D
@export var state_machine : Node
@export var nav : NavigationAgent3D
@export var nav_region : NavigationRegion3D
@export var gun_manager : Node3D
@export var default_accuracy:float
var accuracy : float
var vision_calc_timer = 0

func _ready() -> void:
	accuracy = deg_to_rad(default_accuracy)

func damage(amount, _location, normal):
	health -= amount
	if health <=0:
		axis_lock_angular_x = false
		axis_lock_angular_z = false
		velocity = -normal*20
		if alive:
			alive = false
			Signals.emit_signal("enemy_dies")
			queue_free()

func update(delta: float) -> void:
	vision_calc_timer+=delta
	if vision_calc_timer > 0.4:
		vision_calc_timer = 0.0
		vision_area.calculate()
	wsl.sync(delta)
	state_machine.update(delta)
