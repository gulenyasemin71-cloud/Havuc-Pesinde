extends SceneTree
var failures := 0

func _initialize():
	call_deferred("run_checks")
func frames(count):
	for i in range(count):
		await physics_frame
	await process_frame
func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1
func open_level():
	change_scene_to_file("res://Scenes/Levels/Level_01.tscn")
	await frames(12)
func run_checks():
	root.get_node("AdventureFlow").save_enabled = false
	for offset in [-44.0,-24.0,0.0,24.0,44.0]:
		await open_level()
		var enemy = current_scene.get_node("Sansar1")
		var player = current_scene.get_node("Player")
		enemy.speed = 0.0
		enemy.global_position = Vector2(256,448)
		enemy.velocity = Vector2.ZERO
		player.global_position = Vector2(260+offset,268)
		player.velocity = Vector2(0,100)
		var hits = 0
		var alive_after_one = false
		for tick in range(220):
			await frames(1)
			if player.respawning or not is_instance_valid(enemy):
				break
			hits = enemy.stomp_count
			if hits == 1:
				alive_after_one = not enemy.defeated
			if enemy.defeated:
				break
		check(hits == 2 and alive_after_one and not player.respawning and enemy.defeated,"two upper-body hits at horizontal offset %d" % offset)
		player.set_physics_process(false)
		await frames(20)
	for kind in [0,1]:
		await open_level()
		var hazard
		for candidate in current_scene.get_node("Hazards").get_children():
			if candidate.hazard_kind == kind:
				hazard = candidate
		var player = current_scene.get_node("Player")
		player.global_position = Vector2(hazard.global_position.x,hazard.global_position.y-128+12)
		player.velocity = Vector2.ZERO
		await frames(3)
		check(player.respawning,"player dies on %s contact" % ("water" if kind == 0 else "lava"))
		await frames(55)
		check(not player.respawning,"liquid contact uses normal respawn")
		var enemy = current_scene.get_node("Sansar1")
		enemy.set_physics_process(false)
		enemy.global_position = Vector2(hazard.global_position.x,hazard.global_position.y-128+12)
		await frames(3)
		check(enemy.defeated,"enemy dies on %s contact" % ("water" if kind == 0 else "lava"))
		await frames(20)
		check(not is_instance_valid(enemy),"liquid removes defeated enemy")
	if current_scene:
		current_scene.queue_free()
		current_scene = null
	await frames(5)
	print("BODY AND LIQUID CHECKS failures=",failures)
	quit(failures)
