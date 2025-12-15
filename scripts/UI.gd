extends Control

@onready var score_label: Label = $ScoreLabel
@onready var health_label: Label = $HealthLabel

func _ready():
	Global.connect("score_changed", Callable(self, "_on_score_changed"))
	Global.connect("player_health_change", Callable(self, "_on_player_health_change"))

func _on_score_changed(new_score):
	score_label.text = "Score: " + str(new_score)

func _on_player_health_change(update_health):
	health_label.text = "Health: " + str(update_health)
