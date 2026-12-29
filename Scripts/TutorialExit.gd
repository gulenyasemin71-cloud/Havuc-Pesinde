extends "res://Scripts/LevelFinishDoor.gd"

func _on_body_entered(body):
	if not body.is_in_group("Player") or body.respawning or body.exiting:
		return
	get_tree().current_scene.confirm_finish(body)
