extends RigidBody3D

@export var health: float = 3.0
@export var mesh :MeshInstance3D
@export var mesh2 :MeshInstance3D
@export var alive = true
@export var vision_area: Node2D
@export var wsl = CanvasLayer
@export var camera = Camera3D
@export var state_machine : Node

func _ready() -> void:
	wsl.camera = camera

func damage(amount, location, normal):
	health -= amount
	if health <=0:
		axis_lock_angular_x = false
		axis_lock_angular_z = false
		apply_impulse(-normal*20, location-global_position)
		if alive:
			alive = false
			Signals.emit_signal("enemy_dies")

func _process(delta: float) -> void:
	vision_area.calculate()
	wsl.sync(delta)
	state_machine.update(delta)
