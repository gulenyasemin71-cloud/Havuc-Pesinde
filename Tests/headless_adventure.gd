extends SceneTree

# Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_adventure.gd
var failures := 0
var flow
var manager

func _initialize():
	call_deferred("run_checks")

func frames(count: int):
	for i in range(count):
		await physics_frame
	await process_frame

func check(ok: bool, message: String):
	print("PASS " if ok else "FAIL ", message)
	if not ok:
		failures += 1

func scene_is(path: String) -> bool:
	return current_scene != null and current_scene.scene_file_path == path

func run_checks():
	flow = root.get_node("AdventureFlow")
	manager = root.get_node("GameManager")
	var saved_carrots = flow.best_carrots.duplicate()
	var saved_unlocked = flow.unlocked_day
	var saved_completed = flow.completed_days.duplicate()
	var saved_volume = flow.sound_level
	var saved_path = flow.save_path
	flow.save_enabled = false
	flow.tutorial_completed = true
	flow.best_carrots = [0, 0, 0]
	flow.completed_days = [false,false,false]
	flow.unlocked_day = 1
	change_scene_to_file(flow.MENU)
	await frames(5)
	check(scene_is(flow.MENU), "game opens at main menu")
	check(current_scene.get_node("Stage/Stage3Button").disabled, "day 2 begins locked")
	check(current_scene.get_node("Stage/Stage4Button").disabled, "day 3 begins locked")
	flow.start_day(2)
	await frames(3)
	check(scene_is(flow.MENU), "locked day cannot launch")
	current_scene.open_settings()
	var slider = current_scene.get_node("Settings").find_child("SoundSlider",true,false)
	slider.value = 42
	check(is_equal_approx(flow.sound_level, 0.42), "settings slider changes actual sound volume")
	current_scene.get_node("Settings").queue_free()
	await frames(2)
	for day in range(1,4):
		current_scene.get_node("Stage/Stage%dButton" % (day+1)).pressed.emit()
		await frames(8)
		check(scene_is(flow.LEVELS[day-1]), "menu launches day %d" % day)
		var level = current_scene
		var player = level.get_node("Player")
		for enemy in get_nodes_in_group("Enemies"):
			enemy.set_physics_process(false)
			check(enemy.stomps_to_defeat == 2, "day %d enemy retains two-hit defeat" % day)
		player.set_physics_process(false)
		var camera = player.get_node("Camera2D")
		check(camera.limit_right == [3456,5120,7168][day-1], "day %d extended map length" % day)
		check(level.get_node("Coins").get_child_count() >= flow.GOALS[day-1], "day %d has enough carrots for quota" % day)
		check(get_nodes_in_group("Enemies").size() == [3,5,8][day-1], "day %d has progressive enemy count" % day)
		var door = level.get_node("LevelFinishDoor")
		check(door.global_position.x == camera.limit_right-96, "day %d exit moved to end of extension" % day)
		manager.level_score = flow.GOALS[day-1]-1
		door._on_body_entered(player)
		check(not door.entered, "day %d exit rejects insufficient carrots" % day)
		var pause = InputEventKey.new()
		pause.keycode = KEY_ESCAPE
		pause.pressed = true
		flow._unhandled_key_input(pause)
		check(paused and is_instance_valid(flow.pause_layer), "day %d pause menu freezes game" % day)
		flow.close_pause()
		await frames(2)
		check(not paused, "day %d pause resumes" % day)
		manager.level_score = flow.GOALS[day-1]
		door._on_body_entered(player)
		await frames(40)
		if day == 3:
			var finale = root.get_node_or_null("LevelCompleteVideo")
			check(finale != null and paused and flow.ending_video,"original finale video plays after day 3")
			if finale:
				var video = finale.get_node("Frame/Video")
				video.stop()
				video.finished.emit()
				await frames(8)
		check(scene_is(flow.STORY), "day %d exit opens story instead of next level" % day)
		check(flow.last_completed_day == day and flow.last_harvest == flow.GOALS[day-1], "day %d story records correct harvest" % day)
		check(flow.unlocked_day == mini(3,day+1), "day %d unlocks next chapter" % day)
		check(not paused, "day %d story remains interactive" % day)
		current_scene.get_node("Stage/BackToMenuButton").pressed.emit()
		await frames(6)
		check(scene_is(flow.MENU), "day %d story returns to main menu" % day)
	check(flow.pantry_total() == 30 and flow.all_complete(), "final pantry holds all three harvests")
	flow.complete_day(1, 8)
	await frames(5)
	check(flow.pantry_total() == 32, "replaying improves best harvest without duplicating saved food")
	flow.save_path = "/private/tmp/havuc-adventure/test-progress.cfg"
	flow.save_enabled = true
	flow.save_progress()
	flow.best_carrots = [0,0,0]
	flow.completed_days = [false,false,false]
	flow.unlocked_day = 1
	flow.load_progress()
	check(flow.pantry_total() == 32 and flow.unlocked_day == 3, "save reload restores chapter progress")
	flow.save_enabled = false
	flow.save_path = saved_path
	flow.best_carrots = saved_carrots
	flow.unlocked_day = saved_unlocked
	flow.completed_days = saved_completed
	flow.sound_level = saved_volume
	flow.apply_sound()
	flow.close_pause()
	if current_scene:
		current_scene.queue_free()
		current_scene = null
	await frames(5)
	print("ADVENTURE CHECKS COMPLETE; failures=",failures)
	quit(0 if failures == 0 else 1)
