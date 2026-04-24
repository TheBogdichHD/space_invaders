extends Area3D

signal projectile_destroyed

@export var speed: float = 40.0
@export var max_distance: float = 60.0
@export var precision_coefficient: float = 0.2

@export var direction: Vector3 = Vector3.FORWARD

var _spawn_position: Vector3

var player


func _ready() -> void:
	_spawn_position = global_position


func _physics_process(delta: float) -> void:
	if player:
		var base_direction = direction.normalized()
		var follow_direction = (player.global_position - global_position).normalized()
		var blended_direction = base_direction.lerp(follow_direction, precision_coefficient)
		global_position += blended_direction * speed * delta
	else:
		global_position += direction.normalized() * speed * delta

	if global_position.distance_to(_spawn_position) >= max_distance:
		_destroy_projectile()


func _destroy_projectile():
	projectile_destroyed.emit()
	queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("die"):
		body.die()
	else:
		body.queue_free()
	_destroy_projectile()
