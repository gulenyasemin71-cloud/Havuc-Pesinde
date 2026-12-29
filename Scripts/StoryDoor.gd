extends "res://Scripts/LevelFinishDoor.gd"

@export_range(1, 3) var chapter: int = 1

func _on_body_entered(body):
	if entered or not body.is_in_group("Player") or body.respawning or body.exiting or not AdventureFlow.is_day_unlocked(chapter):
		return
	if GameManager.level_score < required_carrots:
		return
	entered = true
	var harvest: int = GameManager.level_score
	body.enter_exit()
	AudioManager.level_complete_sfx.play()
	await get_tree().create_timer(0.35).timeout
	if chapter == 3:
		# Son gün tamamlandığında final videosunu hikâye ekranından önce oynat.
		AdventureFlow.record_completion(chapter,harvest)
		AdventureFlow.ending_video = true
		var video = COMPLETE_VIDEO.instantiate()
		get_tree().root.add_child(video)
		await video.play_video()
		AdventureFlow.ending_video = false
	AdventureFlow.complete_day(chapter,harvest)
