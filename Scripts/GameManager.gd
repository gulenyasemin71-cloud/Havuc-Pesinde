# This script is an autoload, that can be accessed from any other script!

extends Node2D

var score : int = 0
var level_score : int = 0
var finished := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func finish_run():
	finished = true
	get_tree().paused = true

func _unhandled_key_input(event):
	if not finished or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_R or event.keycode == KEY_R:
		finished = false
		score = 0
		level_score = 0
		get_tree().paused = false
		get_viewport().set_input_as_handled()
		SceneTransition.load_scene(load(ProjectSettings.get_setting("application/run/main_scene")))

# Adds 1 to score variable
func add_score():
	score += 1
	level_score += 1

# Loads next level
func load_next_level(next_scene : PackedScene):
	get_tree().change_scene_to_packed(next_scene)
