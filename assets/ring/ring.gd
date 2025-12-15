extends Node3D

func _process(_delta: float) -> void:
	$AnimationPlayer.play("Ring Animation")


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		Global.add_score(100)  # Adds points
		queue_free()
