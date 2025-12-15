extends CharacterBody3D

# Optional: naming the class makes it easier to find in other scripts
class_name PlayerPlane

# --- Configuration ---
@export_group("Flight Stats")
## Minimum speed required to stay airborne
@export var min_flight_speed: float = 30.0
## Maximum airspeed possible
@export var max_flight_speed: float = 50.0
## How fast the plane turns left/right
@export var turn_speed: float = 1.0
## How fast the plane noses up/down
@export var pitch_speed: float = 0.75
## How fast the model visually banks when turning
@export var level_speed: float = 4.0
## How fast the throttle setting changes
@export var throttle_delta: float = 30.0
## How fast the actual speed catches up to the throttle
@export var acceleration: float = 6.0

# --- State Variables ---

var player_health: float
var is_dead: bool = false
var grounded: bool = false
var stop_movement = false

# Movement state
var forward_speed: float = 0.0
var target_speed: float = 30.0 # Start at min speed
var turn_input: float = 0.0
var pitch_input: float = 0.0

# --- References ---

@onready var mesh: Node3D = $Plane
@onready var bomb_spawn_point: Node3D = $BombSpawn
var bomb_scene: PackedScene = preload("res://assets/bomb/Bomb.tscn")

# Store spawn location for resetting (if needed later)
var spawn_position: Vector3
var spawn_rotation: Vector3


func _ready() -> void:
	visible = true
	
	# Save initial transform
	spawn_position = global_position
	spawn_rotation = rotation

	Global.connect("freeze", Callable(self, "_on_freeze"))

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	if stop_movement == false:
		_handle_input(delta)
		_apply_movement(delta)
		move_and_slide()
	
	else:
		pass


# Separating Input from Physics makes the code easier to read
func _handle_input(delta: float) -> void:
	# 1. Bomb Input
	if Input.is_action_just_pressed("drop_bomb"):
		drop_bomb()

	# 2. Throttle Input
	# We adjust target_speed, independent of current forward_speed
	if Input.is_action_pressed("throttle_up"):
		target_speed += throttle_delta * delta
	if Input.is_action_pressed("throttle_down"):
		target_speed -= throttle_delta * delta
	
	# Clamp target speed so we can't go infinitely fast or stop completely
	target_speed = clampf(target_speed, min_flight_speed, max_flight_speed)

	# 3. Steering Input
	turn_input = Input.get_axis("roll_right", "roll_left")
	pitch_input = Input.get_axis("pitch_down", "pitch_up")

	# 4. Restart Debug
	if Input.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _apply_movement(delta: float) -> void:
	# Pitch (Local X axis rotation)
	transform.basis = transform.basis.rotated(transform.basis.x, pitch_input * pitch_speed * delta)
	
	# Turn (Global Y axis rotation for standard turning)
	transform.basis = transform.basis.rotated(Vector3.UP, turn_input * turn_speed * delta)

	# Visual Banking (Rotate the mesh child, not the physics body)
	mesh.rotation.z = lerpf(mesh.rotation.z, turn_input, level_speed * delta)

	# Acceleration
	forward_speed = lerpf(forward_speed, target_speed, acceleration * delta)

	# Apply Velocity (Always move forward relative to where we are facing)
	velocity = -transform.basis.z * forward_speed


func drop_bomb() -> void:
	if not bomb_scene:
		return

	var bomb = bomb_scene.instantiate()
	
	# Add to the main scene root so it doesn't move with the plane
	get_tree().current_scene.add_child(bomb)

	# Set Position
	if bomb_spawn_point:
		bomb.global_position = bomb_spawn_point.global_position
	else:
		bomb.global_position = global_position + Vector3(0, -1, 0)

	# Inherit Velocity (Newtonian physics)
	if "linear_velocity" in bomb:
		bomb.linear_velocity = velocity


# Make sure your Area3D node is connected to this function
func _on_hitbox_body_entered(body: Node) -> void:
	if is_dead:
		return

	if body.is_in_group("bullet"):
		_trigger_camera_shake(10.0)
		Global.damage_player_health(20)
	
	elif body.is_in_group("ground") or body.is_in_group("fort_piece"):
		Global.damage_player_health(100) # Instant kill logic
	

# Helper to safely find camera
func _trigger_camera_shake(amount: float) -> void:
	var camera = get_tree().get_first_node_in_group("player_camera")
	if camera and camera.has_method("add_shake"):
		camera.add_shake(amount)
		
func _on_freeze() -> void:
	stop_movement = true
	print("PLAYER FREEZE")
