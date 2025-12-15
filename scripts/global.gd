extends Node

signal score_changed(new_score)
signal player_health_change(update_health)
signal freeze

var score: int = 0
var player_health: int = 100
var timer: float = 20

# Score updates
func add_score(amount: int) -> void:
	score += amount
	emit_signal("score_changed", score)

func reset_score() -> void:
	score = 0
	emit_signal("score_changed", score)

# Player health updates
func damage_player_health(amount: int) -> void:
	player_health -= amount
	emit_signal("player_health_change", player_health)
	
func reset_player_health() -> void:
	player_health = 100
	emit_signal("player_health_change", player_health)

func freeze_player() -> void:
	emit_signal("freeze")
