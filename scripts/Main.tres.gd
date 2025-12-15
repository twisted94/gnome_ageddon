extends Node3D

# References to UI and timer nodes
@onready var timer: Timer = $Timer
@onready var label: Label = $HUD/TimerLabel
@onready var victory_screen: Control = $VictoryScreen


func _ready() -> void:
	# Initialize game state at the start of the level
	Global.reset_score()
	Global.reset_player_health()
	
	# Start the countdown timer
	timer.start()

	victory_screen.visible = false

# Returns the number of seconds remaining on the timer
func get_time_left() -> int:
	return int(timer.time_left)


func _process(_delta: float) -> void:
	# Check if player has died
	if Global.player_health <= 0:
		_game_over()
		return
	
	# Update the timer display on screen (format: Timer 45)
	label.text = "Timer %02d" % get_time_left()


# Called automatically when the timer reaches zero
func _on_timer_timeout() -> void:
	_game_over()


# Called when player enters the finish zone trigger
func _on_finish_zone_body_entered(body: Node3D) -> void:
	# Only trigger completion if it's the player who entered
	if body.is_in_group("player"):
		victory_screen.visible = true
		timer.stop()
		Global.freeze_player()


# Handles level completion logic
func _level_complete() -> void:
	# Calculate time bonus: each second left = 100 point
	var time_bonus: int = get_time_left()
	
	# Add the time bonus to player's total score
	Global.add_score(time_bonus * 100)
	
	# Transition to the level complete screen
	get_tree().change_scene_to_file("res://completed_level.tscn")


# Handles game over logic (player died or time ran out)
func _game_over() -> void:
	# Transition to the game over screen
	get_tree().change_scene_to_file("res://game_over.tscn")
