extends Node3D

@export var speed: float = 40.0
var velocity: Vector3 = Vector3.ZERO

func _ready():
	add_to_group("bullet")

func _physics_process(delta: float) -> void:
	global_translate(velocity * delta)

	# Auto-destroy after going too far
	if global_position.length() > 2000:
		queue_free()
		
func _on_hit_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("ground"):
		print("Bullet gone")
		queue_free()
