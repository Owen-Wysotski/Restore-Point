extends Node

@export var initial_state: State = null
@export var actor : RigidBody3D

var states = {}

@onready var state: State = (func get_initial_state() -> State:
	return initial_state if initial_state != null else get_child(0)
).call()


func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.transition.connect(_transition_to_next_state)
			child.actor = actor
	await owner.ready
	state.enter("")


func _unhandled_input(event: InputEvent) -> void:
	state.handle_input(event)


func update(delta: float) -> void:
	state.update(delta)


func _physics_process(delta: float) -> void:
	state.physics_update(delta)


func _transition_to_next_state(next_state: String) -> void:
	if not next_state in states:
		print("state " + " does not exist")
		return
	
	state.exit()
	state = states[next_state]
	state.enter(next_state)
