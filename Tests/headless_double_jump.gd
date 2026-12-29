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
func tap_jump():
	Input.action_press("Jump")
	await frames(2)
	Input.action_release("Jump")
func run_checks():
	root.get_node("AdventureFlow").save_enabled = false
	change_scene_to_file("res://Scenes/Levels/Level_01.tscn")
	await frames(12)
	var player = current_scene.get_node("Player")
	player.position = Vector2(256,448)
	player.velocity = Vector2.ZERO
	await frames(8)
	check(player.is_on_floor(),"jump fixture starts on clear ground")
	await tap_jump()
	await frames(16)
	check(not player.is_on_floor() and player.jumps_used == 1,"first jump lifts player")
	await tap_jump()
	check(player.jumps_used == 2 and player.velocity.y < -550,"second jump works in midair")
	await frames(4)
	var before = player.velocity.y
	await tap_jump()
	check(player.velocity.y > before and player.jumps_used == 2,"third jump is rejected")
	var highest = player.position.y
	for tick in range(90):
		await frames(1)
		highest = minf(highest,player.position.y)
	check(highest < 268,"double jump clears more than the single-jump height")
	check(player.is_on_floor() and player.jumps_used == 0,"landing restores both jumps")
	player.position.y = 300
	player.velocity = Vector2(0,100)
	player.jumps_used = 0
	await frames(2)
	check(player.jumps_used == 1,"walking off a ledge leaves one air jump")
	await tap_jump()
	check(player.jumps_used == 2 and player.velocity.y < 0,"remaining ledge air jump works")
	player.set_physics_process(false)
	current_scene.queue_free()
	current_scene = null
	await frames(4)
	print("DOUBLE JUMP CHECKS failures=",failures)
	quit(failures)
