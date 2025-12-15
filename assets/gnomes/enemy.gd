extends RigidBody3D

# Health system
@export var max_health: int = 50
var health: int = max_health

# Impact damage settings
@export var impact_threshold: float = 5.0  # Minimum speed required to take damage
@export var damage_multiplier: float = 2.0  # Damage per unit of speed above threshold

# Tracking
var last_velocity: Vector3 = Vector3.ZERO

# Preloaded scenes (currently unused but kept for future use)
var bomb_scene: PackedScene = preload("res://assets/bomb/Bomb.tscn")


func _ready() -> void:
	# Initialize health to maximum at start
	health = max_health


func _physics_process(_delta: float) -> void:
	# Continuously track velocity for impact damage calculations
	# (RigidBody3D velocity updates are handled by physics engine)
	last_velocity = linear_velocity


# Called when the Area3D child node detects a collision
func _on_area_3d_body_entered(body: Node3D) -> void:
	# Handle impact damage from ground or fort pieces
	if body.is_in_group("ground") or body.is_in_group("fort_piece"):
		_handle_impact_damage()
	
	# Handle instant death from bomb collision
	if body.is_in_group("bomb"):
		die()


# Calculates and applies damage based on impact speed
func _handle_impact_damage() -> void:
	# Calculate total impact speed (magnitude of velocity vector)
	var impact_speed: float = last_velocity.length()
	
	# Only apply damage if speed exceeds the threshold
	if impact_speed > impact_threshold:
		# Calculate damage: excess speed * multiplier
		var damage: float = (impact_speed - impact_threshold) * damage_multiplier
		
		# Apply the damage and award points
		apply_damage(damage)
		Global.add_score(int(damage))  # Convert to int for score


# Reduces health and checks for death
func apply_damage(amount: float) -> void:
	health -= int(amount)  # Convert damage to integer for health calculation
	
	# Debug output to track damage
	print("Fall damage taken: ", int(amount), " | Health remaining: ", health)
	
	# Check if gnome has died
	if health <= 0:
		die()


# Handles gnome death
func die() -> void:
	print("Gnome died!")
	Global.add_score(10)
	# Remove gnome from the scene
	queue_free()
