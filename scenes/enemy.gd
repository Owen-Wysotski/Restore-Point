extends RigidBody3D

@export var health: float = 3.0

func damage(amount, location, normal):
	health -= amount
	if health <=0:
		axis_lock_angular_x = false
		axis_lock_angular_z = false
		apply_impulse(-normal*20, location-global_position)
