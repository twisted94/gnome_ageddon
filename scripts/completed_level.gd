extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel

func _physics_process(_delta: float) -> void:
	score_label.text = "Score: " + str(Global.score)
