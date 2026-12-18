extends Node

var player_reverb: AudioEffectReverb

# Called when the node enters the scene tree for the first time.
func _init() -> void:
	player_reverb = AudioEffectReverb.new()
	var bus_index := AudioServer.get_bus_index("PlayerLocal")
	AudioServer.add_bus_effect(bus_index, player_reverb)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
