extends Area2D

const COMPLETE_VIDEO = preload("res://Scenes/Prefabs/LevelCompleteVideo.tscn")

# Define the next scene to load in the inspector
@export var next_scene : PackedScene
@export var finish_game : bool = false
@export_range(0, 99, 1) var required_carrots : int = 0
var entered := false

func _ready():
	GameManager.level_score = 0

func _process(_delta):
	if not entered and GameManager.level_score >= required_carrots:
		for body in get_overlapping_bodies():
			_on_body_entered(body)

# Load next level scene when player collide with level finish door.
func _on_body_entered(body):
	if body.is_in_group("Player") and not entered:
		if body.respawning or body.exiting:
			return
		if GameManager.level_score < required_carrots:
			return
		var target_scene = next_scene
		if not finish_game and target_scene == null:
			return
		entered = true
		if not finish_game:
			body.enter_exit()
		AudioManager.level_complete_sfx.play()
		if finish_game:
			var completion_video = COMPLETE_VIDEO.instantiate()
			get_tree().root.add_child(completion_video)
			await completion_video.play_video()
			GameManager.finish_run()
			return
		SceneTransition.load_scene(target_scene)
