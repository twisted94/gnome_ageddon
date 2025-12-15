extends RigidBody3D

@export var broken_model: PackedScene
@export var health: int = 30

func apply_explosion_damage(origin: Vector3, force: float, radius: float) -> void:
	# Calculate damage based on distance
	var dist = global_transform.origin.distance_to(origin)
	var falloff = 1.0 - (dist / radius)
	if falloff > 0.0:
		var damage = int(force * falloff)
		health -= damage
		print("Damage:", damage, "Health:", health)

		# Apply impulse to intact object BEFORE breaking
		var dir = (global_transform.origin - origin).normalized()
		apply_impulse(dir * force * falloff)

		if health <= 0:
			break_object(origin, force, radius)


func break_object(origin: Vector3, force: float, radius: float):
	var parent = get_parent()

	# Instantiate broken model
	var broken_model_inst: Node3D = broken_model.instantiate()
	parent.add_child(broken_model_inst)
	broken_model_inst.global_transform = self.global_transform

	# Apply impulse to broken pieces
	for child in broken_model_inst.get_children():
		if child is RigidBody3D:
			var dist = child.global_transform.origin.distance_to(origin)
			var falloff = 1.0 - (dist / radius)
			if falloff > 0.0:
				var dir = (child.global_transform.origin - origin).normalized()
				child.apply_impulse(dir * force * falloff)

	# Remove intact object
	queue_free()
