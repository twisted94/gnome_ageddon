extends RigidBody3D

# Explosion parameters
@export var explosion_radius: float = 10.0
@export var explosion_force: float = 30.0
@export var explosion_upward_bias: float = 0.3  # Adds upward force to explosion (0-1)
@export var shake_strength: float = 8.0

# Detonation settings
@export var explode_on_contact: bool = true
@export var fuse_time: float = 0.0  # Time delay before auto-explosion (0 = disabled)
@export var arm_delay: float = 0.2  # Time before bomb can explode (prevents instant detonation on drop)

# Visual/Audio effects
@export var explosion_sound: AudioStream
@export var explosion_particles_scene: PackedScene
@export var fuse_particles_scene: PackedScene  # Optional: sparks/smoke while falling

# Scoring
@export var direct_hit_bonus: int = 50  # Bonus points for hitting destructible objects

# Internal state
var exploded: bool = false
var armed: bool = false
var fuse_timer: float = 0.0
var sphere_shape: SphereShape3D = SphereShape3D.new()
var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	# Enable contact detection for impact-based detonation
	contact_monitor = true
	max_contacts_reported = 1
	
	# Setup explosion detection sphere once for performance
	sphere_shape.radius = explosion_radius
	query.shape = sphere_shape
	query.collision_mask = collision_mask
	
	# Start arm delay timer to prevent instant explosion on spawn
	get_tree().create_timer(arm_delay).timeout.connect(_arm_bomb)
	
	# Spawn fuse visual effect if available
	if fuse_particles_scene:
		var fuse_fx := fuse_particles_scene.instantiate()
		add_child(fuse_fx)


func _physics_process(delta: float) -> void:
	# Handle fuse timer countdown (if enabled)
	if fuse_time > 0.0 and armed:
		fuse_timer += delta
		if fuse_timer >= fuse_time:
			explode()


func _integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	# Explode on contact with any surface (if armed and enabled)
	if explode_on_contact and armed and not exploded and get_contact_count() > 0:
		explode()


# Arms the bomb after the safety delay
func _arm_bomb() -> void:
	armed = true


# Triggers the bomb explosion
func explode() -> void:
	# Prevent multiple explosions
	if exploded:
		return
	
	exploded = true
	var origin: Vector3 = global_position
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	
	# Update query position to current bomb location
	query.transform = Transform3D(Basis(), origin)
	
	# Find all objects within explosion radius
	var results: Array = space_state.intersect_shape(query, 64)
	
	# Track if we hit any destructible targets for bonus points
	var targets_hit: int = 0
	
	# Apply explosion effects to nearby objects
	for result in results:
		var collider = result.get("collider")
		
		# Skip self and invalid objects
		if not collider or collider == self:
			continue
		
		# Calculate distance-based falloff (closer = more damage/force)
		var dist: float = origin.distance_to(collider.global_position)
		var falloff: float = 1.0 - clamp(dist / explosion_radius, 0.0, 1.0)
		
		# Skip objects outside effective range
		if falloff <= 0.0:
			continue
		
		# Apply damage to destructible objects (enemies, barrels, structures, etc.)
		if collider.has_method("take_damage"):
			var damage: int = roundi(explosion_force * falloff)
			if damage > 0:
				collider.take_damage(damage)
				targets_hit += 1  # Count for bonus scoring
		
		# Apply physics force to push rigid bodies away from explosion
		if collider is RigidBody3D:
			var direction: Vector3 = (collider.global_position - origin).normalized()
			
			# Add upward bias to make explosions more dramatic
			direction.y += explosion_upward_bias
			direction = direction.normalized()
			
			var impulse: Vector3 = direction * explosion_force * falloff
			collider.apply_impulse(impulse, Vector3.ZERO)
	
	# Award bonus points for direct hits on destructible targets
	if targets_hit > 0:
		Global.add_score(direct_hit_bonus * targets_hit)
	
	# Spawn visual and audio effects at explosion point
	_spawn_effects(origin)
	
	# Shake camera for player feedback
	_trigger_camera_shake()
	
	# Remove bomb from scene after explosion
	call_deferred("queue_free")


# Spawns explosion visual and audio effects
func _spawn_effects(origin: Vector3) -> void:
	# Play 3D positional explosion sound
	if explosion_sound:
		var audio_player := AudioStreamPlayer3D.new()
		get_tree().current_scene.add_child(audio_player)
		audio_player.global_position = origin
		audio_player.stream = explosion_sound
		audio_player.play()
		# Automatically free audio player when sound finishes
		audio_player.finished.connect(audio_player.queue_free)
	
	# Spawn explosion particle system
	if explosion_particles_scene:
		var particles := explosion_particles_scene.instantiate()
		get_tree().current_scene.add_child(particles)
		particles.global_position = origin


# Triggers screen shake effect for dramatic impact
func _trigger_camera_shake() -> void:
	var camera: Node = get_tree().get_first_node_in_group("player_camera")
	if camera and camera.has_method("add_shake"):
		camera.add_shake(shake_strength)
