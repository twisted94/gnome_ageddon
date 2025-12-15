extends RigidBody3D

# Health system
@export var max_health: int = 10
var health: int = max_health

# Impact damage settings
@export var impact_threshold: float = 5.0  # Minimum speed to take damage
@export var damage_multiplier: float = 2.0  # Damage per unit of speed

# Explosion parameters
@export var explosion_radius: float = 10.0
@export var explosion_force: float = 30.0
@export var shake_strength: float = 8.0
@export var death_score_reward: int = 100  # Points awarded when barrel explodes

# Visual/Audio effects
@export var explosion_sound: AudioStream
@export var explosion_particles_scene: PackedScene

# Internal state
var last_velocity: Vector3 = Vector3.ZERO
var exploded: bool = false
var sphere_shape: SphereShape3D = SphereShape3D.new()
var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	# Initialize health and explosion shape
	health = max_health
	sphere_shape.radius = explosion_radius
	
	# Setup shape query parameters once (performance optimization)
	query.shape = sphere_shape
	query.collision_mask = collision_mask


func _physics_process(_delta: float) -> void:
	# Continuously track velocity for impact damage calculations
	last_velocity = linear_velocity


# Called when the Area3D child detects a collision
func _on_area_3d_body_entered(body: Node3D) -> void:
	# Only calculate impact damage from ground or fort pieces
	if body.is_in_group("ground") or body.is_in_group("fort_piece"):
		_handle_impact_damage()


# Calculates and applies damage based on impact speed
func _handle_impact_damage() -> void:
	var impact_speed: float = last_velocity.length()
	
	# Only apply damage if speed exceeds threshold
	if impact_speed > impact_threshold:
		var damage: float = (impact_speed - impact_threshold) * damage_multiplier
		take_damage(damage)


# Reduces health and triggers death if needed
func take_damage(amount: float) -> void:
	health -= int(amount)
	print("Barrel took damage: ", int(amount), " | Health remaining: ", health)
	
	# Check if barrel should explode
	if health <= 0:
		die()


# Handles barrel death - triggers explosion and awards points
func die() -> void:
	if exploded:
		return  # Prevent double-explosion
	
	# Award points for destroying the barrel
	Global.add_score(death_score_reward)
	
	# Trigger the explosion effect
	explode()


# Creates an explosion that damages and pushes nearby objects
func explode() -> void:
	if exploded:
		return
	
	exploded = true
	var origin: Vector3 = global_position
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	
	# Update query transform to current position
	query.transform = Transform3D(Basis(), origin)
	
	# Find all objects within explosion radius
	var results: Array = space_state.intersect_shape(query, 64)
	
	# Apply explosion effects to each object found
	for result in results:
		var collider = result.get("collider")
		
		# Skip self and null objects
		if not collider or collider == self:
			continue
		
		# Calculate distance-based falloff (closer = stronger effect)
		var dist: float = origin.distance_to(collider.global_position)
		var falloff: float = 1.0 - clamp(dist / explosion_radius, 0.0, 1.0)
		
		# Skip if object is too far away
		if falloff <= 0.0:
			continue
		
		# Apply damage to objects that can take damage (enemies, other barrels, etc.)
		if collider.has_method("take_damage"):
			var damage: int = roundi(explosion_force * falloff)
			if damage > 0:
				collider.take_damage(damage)
		
		# Apply physical force to push rigid bodies away from explosion
		if collider is RigidBody3D:
			var direction: Vector3 = (collider.global_position - origin).normalized()
			var impulse: Vector3 = direction * explosion_force * falloff
			
			# Apply impulse at the object's center of mass
			collider.apply_impulse(impulse, Vector3.ZERO)
	
	# Spawn visual and audio effects
	_spawn_effects(origin)
	
	# Shake the camera for impact feedback
	_trigger_camera_shake()
	
	# Remove barrel from scene after explosion
	call_deferred("queue_free")


# Spawns explosion sound and particle effects at the explosion origin
func _spawn_effects(origin: Vector3) -> void:
	# Play explosion sound
	if explosion_sound:
		var audio_player := AudioStreamPlayer3D.new()
		get_tree().current_scene.add_child(audio_player)
		audio_player.global_position = origin
		audio_player.stream = explosion_sound
		audio_player.play()
		# Auto-cleanup when sound finishes playing
		audio_player.finished.connect(audio_player.queue_free)
	
	# Spawn explosion particle effect
	if explosion_particles_scene:
		var particles := explosion_particles_scene.instantiate()
		get_tree().current_scene.add_child(particles)
		particles.global_position = origin


# Triggers camera shake effect for player feedback
func _trigger_camera_shake() -> void:
	var camera: Node = get_tree().get_first_node_in_group("player_camera")
	if camera and camera.has_method("add_shake"):
		camera.add_shake(shake_strength)
