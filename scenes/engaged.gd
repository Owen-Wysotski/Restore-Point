extends State

var actor : RigidBody3D

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	if actor.alive:
		var player = get_tree().get_first_node_in_group("player")
		actor.look_at(player.global_position)

func physics_update(_delta: float) -> void:
	pass

func enter(previous_state_path: String, data := {}) -> void:
	print("entered")

func exit() -> void:
	pass
