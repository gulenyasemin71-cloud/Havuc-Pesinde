extends SceneTree
var failures := 0
func _initialize():
	call_deferred("run_checks")
func frames(count):
	for i in range(count):
		await physics_frame
	await process_frame
func run_checks():
	root.get_node("AdventureFlow").save_enabled = false
	for day in range(1,4):
		change_scene_to_file("res://Scenes/Levels/Level_0%d.tscn" % day)
		await frames(15)
		current_scene.get_node("Player").set_physics_process(false)
		var enemies = get_nodes_in_group("Enemies")
		var safe = true
		for sample in range(120):
			await frames(6)
			for enemy in enemies:
				if not is_instance_valid(enemy) or enemy.defeated or not enemy.is_on_floor() or absf(enemy.position.x-enemy.origin_x) > enemy.patrol_distance+4:
					safe = false
		print("PASS " if safe else "FAIL ","day ",day,": ",enemies.size()," enemies keep safe bounded patrols")
		if not safe:
			failures += 1
		current_scene.queue_free()
		current_scene = null
		await frames(3)
	print("PATROL CHECKS failures=",failures)
	quit(failures)
