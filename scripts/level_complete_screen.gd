extends Control

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var time_bonus_label: Label = $VBoxContainer/TimeBonusLabel
@onready var total_score_label: Label = $VBoxContainer/TotalScoreLabel
@onready var next_level_button: Button = $VBoxContainer/NextLevelButton


func _ready() -> void:
	# Display the player's score and statistics
	_display_results()
	
	# Hide next level button if this was the final level
	if Global.current_level >= Global.max_level:
		next_level_button.text = "View Credits"


# Displays the level completion statistics
func _display_results() -> void:
	# Show the score breakdown
	if score_label:
		score_label.text = "Score: %d" % Global.score
	
	# Calculate and show total
	if total_score_label:
		total_score_label.text = "Total: %d" % Global.score


# Connected to "Next Level" button
func _on_next_level_button_pressed() -> void:
	# Progress to next level (or final screen if all levels complete)
	Global.load_next_level()


# Connected to "Restart Level" button (optional)
func _on_restart_button_pressed() -> void:
	Global.restart_current_level()


# Connected to "Main Menu" button (optional)
func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")
