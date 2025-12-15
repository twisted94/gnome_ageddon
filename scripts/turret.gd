extends Node3D

@export var fire_rate: float = 1.0          # shots per second
@export var projectile_scene: PackedScene   # drag your Bullet.tscn here
@export var detection_range: float = 30.0   # match Area3D radius

var target: Node3D = null
var can_shoot: bool = true

@onready var head = $Base/Barrel
@onready var muzzle = $Base/Barrel/Muzzle
@onready var area = $Area3D

func _ready():
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if target:
		# Aim turret head at target
		head.look_at(target.global_transform.origin, Vector3.UP)

		if can_shoot:
			shoot()


# --- Detection ---
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"): # put your plane in "player" group
		target = body

func _on_body_exited(body: Node) -> void:
	if body == target:
		target = null

# --- Shooting ---
func shoot() -> void:
	if projectile_scene == null or target == null:
		return

	can_shoot = false
	var bullet = projectile_scene.instantiate()
	bullet.global_transform = muzzle.global_transform
	get_tree().current_scene.add_child(bullet)

	# --- Bullet speed ---
	var bullet_speed: float = 40.0
	var bullet_speed_value = bullet.get("speed")
	if bullet_speed_value != null:
		bullet_speed = bullet_speed_value

	# --- Target velocity (optional) ---
	var target_pos: Vector3 = target.global_transform.origin
	var target_vel: Vector3 = Vector3.ZERO
	var vel_value = target.get("velocity")
	if vel_value != null:
		target_vel = vel_value

	# --- Predict intercept ---
	var intercept_point = predict_intercept(
		muzzle.global_transform.origin,
		bullet_speed,
		target_pos,
		target_vel
	)

	var dir = (intercept_point - muzzle.global_transform.origin).normalized()

	# Apply velocity to bullet if it has the property
	var bullet_vel_value = bullet.get("velocity")
	if bullet_vel_value != null:
		bullet.velocity = dir * bullet_speed

	# cooldown
	await get_tree().create_timer(1.0 / fire_rate).timeout
	can_shoot = true


# --- Predictive Aim ---
func predict_intercept(origin: Vector3, bullet_speed: float, target_pos: Vector3, target_vel: Vector3) -> Vector3:
	var displacement = target_pos - origin
	var target_speed_sq = target_vel.length_squared()

	var a = target_speed_sq - bullet_speed * bullet_speed
	var b = 2.0 * displacement.dot(target_vel)
	var c = displacement.length_squared()

	var discriminant = b * b - 4.0 * a * c
	if discriminant < 0.0 or abs(a) < 0.001:
		return target_pos # fallback

	var t1 = (-b + sqrt(discriminant)) / (2.0 * a)
	var t2 = (-b - sqrt(discriminant)) / (2.0 * a)
	var t = max(t1, t2)

	if t < 0.0:
		return target_pos

	return target_pos + target_vel * t
