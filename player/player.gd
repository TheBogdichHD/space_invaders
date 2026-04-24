extends CharacterBody3D

@export var speed = 20
@export var projectile_scene: PackedScene = preload("res://projectile/projectile.tscn")
@export var explosion_particle_scene: PackedScene = preload("res://particles/explosion/explosion.tscn")
@export var invulnerability_duration: float = 2.0
@export var shoot_duration: float = 0.4

@onready var shield: MeshInstance3D = $Shield
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

@onready var projectile_spawn_point: Marker3D = $ProjectileSpawnPoint

var _lives: int = 3
var _invulnerability_timer: float = 0.0
var _shoot_timer: float = 0.0

var invulnerable: bool = false
var can_shoot: bool = true

var dead := false


func _physics_process(_delta: float) -> void:
	if dead:
		return
	
	if Input.is_action_just_pressed("shoot") and can_shoot:
		shoot()
	
	_invulnerability_timer -= _delta
	_shoot_timer -= _delta
	
	can_shoot = _shoot_timer < 0
	invulnerable = _invulnerability_timer > 0

	if not invulnerable:
		shield.visible = false

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()


func shoot() -> void:
	_shoot_timer = shoot_duration
	var projectile = projectile_scene.instantiate()
	get_tree().root.add_child(projectile)
	projectile.global_position = projectile_spawn_point.global_position


func die() -> void:
	if invulnerable:
		return

	_lives -= 1

	if _lives >= 0:
		explode()

	if _lives > 0:
		shield.visible = true
	else:
		mesh_instance_3d.visible = false
		speed = 0
		dead = true

	_invulnerability_timer = invulnerability_duration

	GlobalSignal.player_died.emit(_lives)


func explode():
	var explosion_particle = explosion_particle_scene.instantiate()
	explosion_particle.scale *= 2
	get_tree().root.add_child(explosion_particle)

	explosion_particle.global_position = global_position
