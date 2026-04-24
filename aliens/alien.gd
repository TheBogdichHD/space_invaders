extends CharacterBody3D

@export var speed: float = 2.0
@export var move_bound: int = 8
@export var points: int = 10

@export var model_1: ArrayMesh
@export var model_2: ArrayMesh
@export var animation_interval := 0.7

@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D
@export var projectile_scene: PackedScene = preload("res://projectile/projectile.tscn")
@export var explosion_particle_scene: PackedScene = preload("res://particles/explosion/explosion.tscn")
@export var can_shoot: bool = true
@export var shoot_interval_min: float = 5.0
@export var shoot_interval_max: float = 18.0

var _animation_timer := 0.0
var _show_first_model := true
var _move_count: int = 0
var _move_direction: int = 1
var _shoot_timer: float = 0.0
var _player: Node3D


func _ready() -> void:
	_player = _find_player()
	_schedule_next_shot()


func _process(delta: float) -> void:
	_animation_timer += delta
	while _animation_timer >= animation_interval:
		_animation_timer -= animation_interval
		_show_first_model = not _show_first_model
		_play_animation()
		_move(speed * animation_interval)

	if can_shoot:
		_shoot_timer -= delta
		if _shoot_timer <= 0.0:
			_shoot()
			_schedule_next_shot()


func _play_animation() -> void:
	mesh_instance_3d.mesh = model_1 if _show_first_model else model_2


func _move(step_distance: float) -> void:
	if move_bound <= 0:
		return

	_move_count = clampi(_move_count + _move_direction, 0, move_bound)
	position.x += step_distance * _move_direction

	if _move_count == 0 or _move_count == move_bound:
		_move_direction *= -1
		position.z += step_distance


func _shoot() -> void:
	var projectile = projectile_scene.instantiate()
	projectile.player = _player

	get_tree().root.add_child(projectile)
	projectile.global_position = global_position + Vector3(0, -0.4, 0.9)

	var shot_direction := Vector3.FORWARD

	shot_direction = (_player.global_position - global_position).normalized()

	projectile.direction = shot_direction
	projectile.collision_layer = 8
	projectile.collision_mask = 1


func _schedule_next_shot() -> void:
	if shoot_interval_max < shoot_interval_min:
		shoot_interval_max = shoot_interval_min
	_shoot_timer = randf_range(shoot_interval_min, shoot_interval_max)


func _find_player() -> Node3D:
	var scene = get_tree().current_scene
	return scene.get_node_or_null("Player") as Node3D


func die() -> void:
	var explosion_particle = explosion_particle_scene.instantiate()
	get_tree().root.add_child(explosion_particle)

	explosion_particle.global_position = global_position

	GlobalSignal.alien_died.emit(points)
	queue_free()
