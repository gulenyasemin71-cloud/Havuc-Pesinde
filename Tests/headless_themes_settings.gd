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
	await frames()
func run_checks():
	var flow = root.get_node("AdventureFlow")
	flow.save_enabled = false
	var sound = flow.sound_level
	flow.completed_days = [false,false,false]
	change_scene_to_file(flow.MENU)
	await frames()
	var settings_button = current_scene.get_node("Stage/SettingsButton")
	check(settings_button.is_visible_in_tree(),"settings button is visible beside level selection")
	await click(settings_button)
	var overlay = current_scene.get_node_or_null("Settings")
	check(overlay != null,"click opens settings")
	var slider = overlay.find_child("SoundSlider",true,false)
	slider.value = 35
	check(is_equal_approx(flow.sound_level,0.35),"sound slider controls volume")
	slider.value = 0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")),"zero sound volume mutes effects")
	slider.value = sound*100
	await click(overlay.find_child("CloseSettingsButton",true,false))
	check(not current_scene.has_node("Settings"),"settings close returns to level circles")
	check(current_scene.get_node("Stage/Stage3Button").disabled and current_scene.get_node("Stage/Stage4Button").disabled,"settings do not unlock later levels")
	var backgrounds = []
	var surfaces = []
	for day in range(1,4):
		change_scene_to_file(flow.LEVELS[day-1])
		await frames(10)
		var image = current_scene.get_node("MintForestBackground/Image")
		backgrounds.append(image.texture.resource_path)
		var material = current_scene.get_node("Level/Ground")
		surfaces.append(material.get_cell_atlas_coords(Vector2i(3,7)))
		check(material.self_modulate.a == 1.0,"day %d has solid readable terrain" % day)
	check(backgrounds[0].ends_with("pastel-forest-level1.png"),"day 1 keeps original green forest")
	check(backgrounds[1].ends_with("alpine-mountain-day2.png"),"day 2 uses alpine mountain panorama")
	check(backgrounds[2].ends_with("frozen-grotto-day3.png"),"day 3 uses frozen grotto panorama")
	check(surfaces == [Vector2i(0,0),Vector2i(0,1),Vector2i(2,1)],"forest, rock and snowy ground use distinct materials")
	current_scene.queue_free()
	current_scene = null
	await frames()
	print("THEME AND SETTINGS CHECKS failures=",failures)
	quit(failures)
