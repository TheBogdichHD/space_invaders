extends Control

@onready var score_label: Label = $MarginContainer/ScoreContainer/Score
@onready var lives_label: Label = $MarginContainer/HBoxContainer/Lives
@onready var result: Label = $CenterContainer/ResultContainer/Result
@onready var result_container: VBoxContainer = $CenterContainer/ResultContainer

var _score := 0


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("reload_level"):
		get_tree().get_nodes_in_group("Projectile").all(
			func(projectile):
				projectile.queue_free()
		)
		get_tree().reload_current_scene()


func _update_score(points) -> void:
	_score += points
	score_label.text = str(_score)

	if get_tree().get_node_count_in_group("Enemy") - 1 == 0:
		result_container.visible = true


func _update_lives(lives) -> void:
	lives_label.text = "C ".repeat(max(lives, 0)) + " ".repeat(3 * (3 - max(lives, 0)))

	if lives <= 0:
		result.add_theme_color_override("font_color", Color.RED)
		result.text = "You Failed..."
		result_container.visible = true


func _on_tree_entered() -> void:
	GlobalSignal.alien_died.connect(_update_score)
	GlobalSignal.player_died.connect(_update_lives)


func _on_tree_exiting() -> void:
	GlobalSignal.alien_died.disconnect(_update_score)
	GlobalSignal.player_died.disconnect(_update_lives)
