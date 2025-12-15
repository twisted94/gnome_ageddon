extends StaticBody3D

func hit_by_bomb(origin: Vector3, force: float, radius: float) -> void:
	get_parent().destroy_object(origin, force, radius)
