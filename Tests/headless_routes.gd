extends SceneTree

# Full real-physics traversal: climbs, cave floors and aimed stone-to-stone jumps.
# Enemy damage is disabled here; enemy combat and hazards have separate checks.
var failures := 0
var player
var route
var jumps := 0

func _initialize():
	call_deferred("run_checks")
func frames(count=1):
	for i in range(count):
		await physics_frame
	await process_frame
func release_inputs():
	Input.action_release("Right")
	Input.action_release("Jump")
func walk_to(target: float) -> bool:
	Input.action_press("Right")
	var limit = int(route.length/400.0*60.0*6.0)
	for tick in range(limit):
		Input.action_release("Jump")
		if not is_instance_valid(player) or player.respawning:
			release_inputs()
			return false
		if player.position.x >= target-2:
			release_inputs()
			await frames(5)
			return not player.respawning
		if player.is_on_floor():
			var x = player.position.x
			var column = clampi(int(x/64),0,route.surface_rows.size()-1)
			var ahead = clampi(int((x+75)/64),0,route.surface_rows.size()-1)
			var should_jump = int(route.surface_rows[ahead]) < int(route.surface_rows[column])
			for spike in route.spikes:
				if float(spike)*64-x <= 90 and float(spike)*64-x >= -15:
					should_jump = true
			if should_jump:
				Input.action_press("Jump")
				jumps += 1
		elif player.jumps_used == 1 and player.velocity.y > -180.0:
			# Use the restored air jump for the occasional 128px ledge.
			var x = player.position.x
			var current = clampi(int(x/64),0,route.surface_rows.size()-1)
			var ahead = clampi(int((x+75)/64),0,route.surface_rows.size()-1)
			if int(route.surface_rows[ahead]) < int(route.surface_rows[current]) and float(route.surface_rows[ahead])*64 < player.position.y-8:
				Input.action_press("Jump")
				jumps += 1
		await frames()
	release_inputs()
	return false
func jump_to(point: Array) -> bool:
	release_inputs()
	for tick in range(90):
		if player.is_on_floor():
			break
		await frames()
	if not player.is_on_floor() or player.respawning:
		return false
	Input.action_press("Jump")
	Input.action_press("Right")
	jumps += 1
	await frames(2)
	Input.action_release("Jump")
	for tick in range(100):
		if player.respawning:
			release_inputs()
			return false
		if player.position.x >= float(point[0])-2:
			break
		await frames()
	Input.action_release("Right")
	for tick in range(100):
		if player.respawning:
			return false
		if player.is_on_floor():
			return absf(player.position.x-float(point[0])) < 18 and player.position.y <= float(point[1])+3 and player.position.y >= float(point[1])-192
		await frames()
	return false
func run_checks():
	root.get_node("AdventureFlow").save_enabled = false
	var routes = JSON.parse_string(FileAccess.get_file_as_string("res://Data/level_routes.json"))
	for data in routes:
		route = data
		jumps = 0
		change_scene_to_file("res://Scenes/Levels/Level_0%d.tscn" % int(route.day))
		await frames(12)
		for enemy in get_nodes_in_group("Enemies"):
			enemy.set_physics_process(false)
			enemy.get_node("Hitbox").set_deferred("monitoring",false)
		await frames(2)
		player = current_scene.get_node("Player")
		var passed = true
		for crossing in route.crossings:
			if not await walk_to(float(crossing.start[0])):
				print("FAIL approach: day ",route.day," at ",player.position," target ",crossing.start)
				passed = false
				break
			for point in crossing.targets:
				if not await jump_to(point):
					print("FAIL stone jump: day ",route.day," at ",player.position," target ",point)
					passed = false
					break
			if not passed:
				break
		if passed:
			passed = await walk_to(float(route.length)-196.0)
		var collected = root.get_node("GameManager").level_score
		print("PASS " if passed else "FAIL ","day ",route.day," mountain/cave/lake traversal; x=",player.position.x,"; jumps=",jumps,"; carrots=",collected,"/",route.goal)
		if not passed:
			failures += 1
		if collected < int(route.goal):
			print("FAIL direct route did not collect quota")
			failures += 1
		release_inputs()
		current_scene.queue_free()
		current_scene = null
		await frames(4)
	print("MOUNTAIN ROUTE CHECKS failures=",failures)
	quit(failures)
