extends Camera3D

# Follow settings
@export var lerp_speed: float = 3.0
@export var target_path: NodePath
@export var offset: Vector3 = Vector3.ZERO

# Shake parameters
@export var shake_decay: float = 5.0  # Higher value = shake fades faster
@export var shake_frequency: float = 20.0
@export var max_shake_strength: float = 10.0  # Prevents excessive shaking

# Internal state
var target: Node3D = null
var shake_strength: float = 0.0
var shake_time: float = 0.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Find and cache the target node
	if target_path:
		target = get_node(target_path)
		if not target:
			push_error("Camera: Target node not found at path: ", target_path)
	
	# Initialize random number generator
	rng.randomize()


func _physics_process(delta: float) -> void:
	# Early exit if no target is set
	if not target:
		return
	
	# Smoothly follow the target with offset
	_follow_target(delta)
	
	# Apply camera shake effect
	_apply_shake(delta)


# Smoothly interpolates camera position to follow target
func _follow_target(delta: float) -> void:
	# Calculate target position with local offset applied
	var target_transform: Transform3D = target.global_transform.translated_local(offset)
	
	# Smoothly interpolate to target position
	global_transform = global_transform.interpolate_with(
		target_transform, 
		lerp_speed * delta
	)
	
	# Always look at the target's position
	look_at(target.global_position, target.transform.basis.y)


# Applies procedural camera shake effect
func _apply_shake(delta: float) -> void:
	# Skip shake calculations if strength is negligible
	if shake_strength < 0.01:
		shake_strength = 0.0
		return
	
	# Increment shake time for smooth oscillation
	shake_time += delta * shake_frequency
	
	# Generate pseudo-random shake offset using Perlin-like noise
	# Using sine waves with time creates smoother, more natural shake
	var shake_offset := Vector3(
		sin(shake_time * 1.3 + rng.randf_range(0, PI)) * shake_strength,
		sin(shake_time * 1.7 + rng.randf_range(0, PI)) * shake_strength,
		sin(shake_time * 2.1 + rng.randf_range(0, PI)) * shake_strength
	)
	
	# Apply shake as local translation (camera-relative movement)
	translate_object_local(shake_offset * delta)
	
	# Exponentially decay shake strength over time
	shake_strength = lerp(shake_strength, 0.0, shake_decay * delta)


# Adds shake intensity to the camera (callable from external scripts)
# Example: camera.add_shake(5.0) when explosion occurs
func add_shake(intensity: float) -> void:
	# Add intensity but clamp to prevent excessive shaking
	shake_strength = min(shake_strength + intensity, max_shake_strength)
