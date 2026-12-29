extends SceneTree

# Run with Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_gameplay.gd
# Test physics on temporary tiles, so editing the real map doesn't break these checks.
var failures := 0

func _initialize():
	call_deferred("run_checks")

func frames(count: int):
	for i in range(count):
		await physics_frame
	await process_frame

func check(condition: bool, message: String):
	if not condition:
		failures += 1
		push_error(message)

func check_jump(player, ground):
	var cell = Vector2i(-20, -20)
	ground.set_cell(cell, 0, Vector2i(0, 0))
	await frames(2)
	var surface = ground.to_global(ground.map_to_local(cell)) - Vector2(0, 32)
	player.global_position = surface - Vector2(0, 2)
	player.velocity = Vector2.ZERO
	await frames(8)
	check(player.is_on_floor(), "Test platform has no collision")
	Input.action_press("Jump")
	await frames(2)
	Input.action_release("Jump")
	await frames(8)
	check(not player.is_on_floor() and player.velocity.y < 0, "Jump did not lift player")
	var velocity_before = player.velocity.y
	Input.action_press("Jump")
	await frames(2)
	Input.action_release("Jump")
	check(player.velocity.y > velocity_before, "Second jump occurred in midair")
	check(player.scale.is_equal_approx(Vector2.ONE), "Jump scaled the collision body")
	await frames(65)
	check(player.is_on_floor() and absf(player.global_position.y-surface.y)<2, "Jump did not return to platform")
	ground.erase_cell(cell)

func check_hazard(player, layer, atlas: Vector2i, spawn):
	var cell = Vector2i(-22, -20)
	layer.set_cell(cell, 0, atlas)
	await frames(2)
	var surface = layer.to_global(layer.map_to_local(cell)) - Vector2(0, 32)
	player.global_position = surface - Vector2(0, 8)
	player.velocity = Vector2.ZERO
	await frames(18)
	check(player.respawning, "%s tile %s did not kill on landing" % [layer.name, atlas])
	await frames(55)
	check(not player.respawning and absf(player.global_position.x-spawn.global_position.x)<2, "Hazard respawn did not return to start")
	layer.erase_cell(cell)

func check_lava_visual(player, layer, atlas: Vector2i, spawn):
	var cell = Vector2i(-24,-20)
	layer.set_cell(cell, 0, atlas)
	await frames(2)
	var top = layer.to_global(layer.map_to_local(cell))-Vector2(0,32)
	player.global_position = top-Vector2(0,8)
	player.velocity = Vector2.ZERO
	await frames(18)
	check(not player.respawning and player.global_position.y > top.y+64, "Decorative lava still kills or blocks player")
	layer.erase_cell(cell)
	player.global_position = spawn.global_position
	player.velocity = Vector2.ZERO
	await frames(10)

func check_level(number: int):
	var level = current_scene
	check(level.scene_file_path.ends_with("Level_0%d.tscn" % number), "Incorrect level order")
	var player = level.get_node("Player")
	var ground = level.get_node("Level/Ground")
	var traps = level.get_node("Level/Traps")
	var spawn = level.get_node("Level/SpawnPoint")
	var door = level.get_node("LevelFinishDoor")
	for text_node in level.find_children("*", "Label", true, false):
		check(text_node.name == "ScoreLabel", "Added text remains: %s" % text_node.name)
	var coins = level.get_node("Coins")
	var manager = root.get_node("GameManager")
	check(player.is_on_floor(), "Spawn is not on safe ground in level %d" % number)
	check(manager.level_score == 0, "Carrot counter did not reset")
	check(coins.get_child_count() >= door.required_carrots, "Not enough carrots for level %d quota" % number)
	check(not level.has_node("Checkpoint"), "Removed checkpoint returned")
	check(not player.has_node("ParticleTrails"), "Removed dust returned")
	for carrot in coins.get_children():
		check(carrot.find_children("*", "CPUParticles2D", true, false).is_empty(), "Carrot has particle effects")
	# Try the real door trigger with one carrot less than the required number.
	if door.required_carrots > 0:
		for nearby_carrot in coins.get_children():
			nearby_carrot.monitoring = false
		await frames(2)
		manager.level_score = door.required_carrots-1
		player.global_position = door.global_position + Vector2(0, 40)
		await frames(8)
		check(current_scene == level and not door.entered, "Door opened below quota")
		if current_scene != level:
			return
		manager.level_score = 0
		player.global_position = spawn.global_position
		player.velocity = Vector2.ZERO
		await frames(10)
		for nearby_carrot in coins.get_children():
			nearby_carrot.monitoring = true
		await frames(2)
	await check_jump(player, ground)
	player.global_position = spawn.global_position
	player.velocity = Vector2.ZERO
	await frames(10)
	await check_hazard(player, traps, Vector2i(0,5), spawn)
	var lava = level.get_node("Level/Lava")
	check(not lava.collision_enabled and not lava.is_in_group("Traps"), "Lava is still a physical trap")
	for layer in [ground,traps,lava]:
		for atlas in [Vector2i(5,0),Vector2i(5,1)]:
			await check_lava_visual(player,layer,atlas,spawn)
	var columns = {}
	for cell in lava.get_used_cells():
		if not columns.has(cell.x):
			columns[cell.x] = [cell.y,cell.y]
		columns[cell.x][0] = mini(columns[cell.x][0],cell.y)
		columns[cell.x][1] = maxi(columns[cell.x][1],cell.y)
	var checked_fall = false
	for x in columns:
		var bounds = columns[x]
		check(traps.get_cell_atlas_coords(Vector2i(x,bounds[1])) == Vector2i(0,5), "Spikes missing underneath lava")
		var blocked = false
		for y in range(bounds[0],bounds[1]+1):
			var tile = ground.get_cell_tile_data(Vector2i(x,y))
			if tile != null and tile.get_collision_polygons_count(0)>0:
				blocked = true
		if not blocked and not checked_fall:
			player.global_position = Vector2(x*64+32,bounds[0]*64-8)
			player.velocity = Vector2.ZERO
			await frames(32)
			check(player.respawning, "Falling through lava did not hit underlying spikes")
			await frames(55)
			check(not player.respawning and absf(player.global_position.x-spawn.global_position.x)<2, "Underlying spike respawn failed")
			checked_fall = true
	check(checked_fall, "No open lava pit tested")
	# Dead players must neither collect carrots nor use the exit.
	var carrot = coins.get_child(0)
	var total_before = manager.score
	player.die()
	carrot._on_body_entered(player)
	check(not carrot.collected and manager.score == total_before, "Dead player collected carrot")
	manager.level_score = door.required_carrots
	door._on_body_entered(player)
	check(not door.entered, "Dead player used exit")
	manager.level_score = 0
	await frames(55)
	# Real physics overlap collects exactly once; duplicate callbacks are ignored.
	player.global_position = carrot.global_position + Vector2(0,32)
	player.velocity = Vector2.ZERO
	await frames(4)
	check(manager.score == total_before+1 and manager.level_score == 1, "Carrot overlap did not score exactly once")
	player.global_position = spawn.global_position
	player.velocity = Vector2.ZERO
	await frames(8)
	if coins.get_child_count() > 0:
		var remaining = coins.get_child(0)
		var before = manager.score
		remaining._on_body_entered(player)
		remaining._on_body_entered(player)
		check(manager.score == before+1, "Duplicate carrot scoring")
		await frames(2)
	# Falling also returns to the original level spawn.
	player.global_position.y = 800
	await frames(70)
	check(not player.respawning and absf(player.global_position.x-spawn.global_position.x)<2, "Falling did not reset player")
	for remaining in coins.get_children():
		if manager.level_score >= door.required_carrots:
			break
		remaining._on_body_entered(player)
	await frames(2)
	check(manager.level_score >= door.required_carrots, "Quota cannot be satisfied")
	player.global_position = door.global_position + Vector2(0,40)
	player.velocity = Vector2.ZERO
	await frames(4)
	var video_overlay = root.get_node_or_null("LevelCompleteVideo")
	if number == 3:
		check(video_overlay != null and paused, "Final completion video did not pause gameplay")
	else:
		check(video_overlay == null and not paused, "Video appeared before final level")
	if video_overlay != null:
		var video = video_overlay.get_node("Frame/Video")
		check(video.is_playing(), "Completion video did not start")
		await video.finished
	await frames(75)
	print("PASS level ", number, ": jump, lava, spikes, respawn, carrots, exit")

func run_checks():
	check(change_scene_to_file("res://Scenes/Levels/Level_01.tscn") == OK, "Cannot open first scene")
	await frames(12)
	for number in range(1,4):
		await check_level(number)
	var last_level = current_scene
	var manager = root.get_node("GameManager")
	check(last_level.scene_file_path.ends_with("Level_03.tscn"), "Third exit restarted automatically")
	check(paused and manager.finished, "Game did not stop after third exit")
	var position_before = last_level.get_node("Player").global_position
	Input.action_press("Right")
	Input.action_press("Jump")
	await frames(15)
	Input.action_release("Right")
	Input.action_release("Jump")
	check(current_scene == last_level and last_level.get_node("Player").global_position == position_before, "Finished game kept moving")
	var restart_key = InputEventKey.new()
	restart_key.physical_keycode = KEY_R
	restart_key.pressed = true
	Input.parse_input_event(restart_key)
	await frames(75)
	check(not paused and not manager.finished, "R did not resume game")
	check(current_scene.scene_file_path.ends_with("Level_01.tscn"), "R did not restart first level")
	check(manager.score == 0 and manager.level_score == 0, "R did not reset score")
	check(current_scene.get_node("Player").movement_enabled, "R restart froze player")
	current_scene.queue_free()
	current_scene = null
	await frames(4)
	print("GAMEPLAY CHECKS COMPLETE; failures=", failures)
	call_deferred("quit", 0 if failures == 0 else 1)
