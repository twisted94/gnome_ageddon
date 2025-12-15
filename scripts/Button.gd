extends Button

@export_file("*.tscn") var next_scene_path: String

func _on_pressed() -> void:
	get_tree().change_scene_to_file(next_scene_path)
