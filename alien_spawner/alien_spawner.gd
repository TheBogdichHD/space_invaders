extends Node3D

enum AlienType { SQUID, CRAB, OCTOPUS }

@export var gap = Vector2(4, 6)
@export var cols = 14
@export var rows = 8

@export var squid_scene: PackedScene = preload("res://aliens/squid.tscn")
@export var crab_scene: PackedScene = preload("res://aliens/crab.tscn")
@export var octopus_scene: PackedScene = preload("res://aliens/octopus.tscn")


func _ready() -> void:
	spawn()


func spawn() -> void:
	if cols <= 0 or rows <= 0:
		return

	var start_x = -(cols - 1) * gap.x / 2.0
	var start_z = -(rows - 1) * gap.y / 2.0

	for col in range(cols):
		for row in range(rows):
			spawn_alien(
				start_x + gap.x * col,
				position.y,
				start_z + gap.y * row,
				_get_alien_type_for_row(row),
			)


func _get_alien_type_for_row(row: int) -> AlienType:
	match row:
		0, 1, 2:
			return AlienType.SQUID
		3, 4, 5:
			return AlienType.CRAB
		_:
			return AlienType.OCTOPUS


func spawn_alien(x: float, y: float, z: float, alien_type: AlienType) -> void:
	var alien_instance

	match alien_type:
		AlienType.SQUID:
			alien_instance = squid_scene.instantiate()
		AlienType.CRAB:
			alien_instance = crab_scene.instantiate()
		AlienType.OCTOPUS:
			alien_instance = octopus_scene.instantiate()

	var patrol_span = (
		alien_instance.speed * alien_instance.animation_interval * alien_instance.move_bound
	)
	alien_instance.position = Vector3(x - patrol_span / 2.0, y, z)
	add_child(alien_instance)
