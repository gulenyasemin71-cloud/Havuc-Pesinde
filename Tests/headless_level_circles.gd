extends SceneTree
var failures := 0
func _initialize():
	call_deferred("run_checks")
func frames(count=5):
	for i in range(count):
		await physics_frame
	await process_frame
func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1
func click(button):
	var event = InputEventMouseButton.new()
	event.position = button.get_global_rect().get_center()
	event.global_position = event.position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	await frames(1)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event,true)
	await frames(8)
func open_menu(flow):
	change_scene_to_file(flow.MENU)
	await frames()
func run_checks():
	var flow = root.get_node("AdventureFlow")
	flow.save_enabled = false
	# Real legacy shape: high harvest totals, but no explicit completion records.
	var original_path = flow.save_path
	var legacy = ConfigFile.new()
	legacy.set_value("progress","carrots",[12,13,18])
	legacy.save("/private/tmp/havuc-strict-locks/legacy-test.cfg")
	flow.save_path = "/private/tmp/havuc-strict-locks/legacy-test.cfg"
	flow.load_progress()
	check(flow.best_carrots == [12,13,18],"legacy harvest totals are preserved")
	check(flow.completed_days == [false,false,false] and flow.unlocked_day == 1,"legacy scores do not unlock levels")
	flow.save_path = original_path
	check(not flow.tutorial_completed,"legacy save starts with training")
	flow.tutorial_completed = true
	await open_menu(flow)
	for day in [2,3]:
		var locked = current_scene.get_node("Stage/Stage%dButton" % (day+1))
		check(locked.disabled and locked.mouse_filter == Control.MOUSE_FILTER_IGNORE,"locked circle %d ignores clicks" % day)
		await click(locked)
		check(current_scene.scene_file_path == flow.MENU,"clicking locked level %d cannot open it" % day)
	await click(current_scene.get_node("Stage/Stage2Button"))
	check(current_scene.scene_file_path == flow.LEVELS[0],"clicking available level 1 opens it")
	flow.go_menu()
	await frames(8)
	check(current_scene.get_node("Stage/Stage3Button").disabled,"merely entering level 1 does not unlock level 2")
	var states = [[false,false,false],[true,false,false],[true,true,false],[true,true,true],[false,true,true]]
	var expected = [[true,false,false],[true,true,false],[true,true,true],[true,true,true],[true,false,false]]
	for index in range(states.size()):
		flow.completed_days = states[index].duplicate()
		flow.unlocked_day = 3
		await open_menu(flow)
		var stage = current_scene.get_node("Stage")
		check(stage.get_child_count() == 10,"selection contains title, four circles, captions and settings")
		for day in range(1,4):
			var circle = stage.get_node("Stage%dButton" % (day+1))
			check(circle.text == str(day+1) and circle.disabled == not expected[index][day-1],"completion state %d gates numbered circle %d" % [index,day])
	flow.completed_days = [false,false,false]
	flow.unlocked_day = 3
	flow.start_day(2)
	await frames()
	check(current_scene.scene_file_path == flow.MENU,"cached unlock value cannot bypass first completion")
	flow.complete_day(2,10)
	await frames()
	check(not flow.completed_days[1],"cannot complete level 2 before level 1")
	flow.completed_days = [true,false,true]
	flow.start_day(3)
	await frames()
	check(current_scene.scene_file_path == flow.MENU,"third level requires actual second completion")
	check(not flow.all_complete(),"out of order flags do not finish the game")
	current_scene.queue_free()
	current_scene = null
	await frames()
	print("STRICT CIRCLE SELECTION CHECKS failures=",failures)
	quit(failures)
