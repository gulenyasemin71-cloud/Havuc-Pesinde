extends SceneTree

# Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_stomps.gd
var failures := 0

func _initialize():
	call_deferred("run_checks")

func frames(count: int):
	for i in range(count):
		await physics_frame
	await process_frame

func check(condition: bool, message: String):
	print("PASS " if condition else "FAIL ", message)
	if not condition:
		failures += 1

func open_level(number: int):
	change_scene_to_file("res://Scenes/Levels/Level_0%d.tscn" % number)
	await frames(12)

func check_two_landings(number: int):
	await open_level(number)
	var player = current_scene.get_node("Player")
	var enemy = current_scene.get_node("Sansar1")
	# Leave physics and signals running; freeze only horizontal patrol for this test.
	# Use the clear starting platform so map edits cannot block the test landing.
	enemy.speed = 0.0
	enemy.global_position = Vector2(256, 448)
	enemy.velocity = Vector2.ZERO
	player.global_position = enemy.global_position - Vector2(0, 180)
	player.velocity = Vector2(0, 100)
	var observed_hits := 0
	var bounced_every_time := true
	var alive_before_second := true
	for i in range(240):
		await frames(1)
		if player.respawning:
			break
		if not is_instance_valid(enemy):
			break
		if enemy.stomp_count > observed_hits:
			observed_hits = enemy.stomp_count
			bounced_every_time = bounced_every_time and player.velocity.y < 0
			if observed_hits < 2:
				alive_before_second = alive_before_second and not enemy.defeated
		if enemy.defeated:
			break
	check(not player.respawning, "level %d top landings keep player alive" % number)
	check(observed_hits == 2, "level %d two distinct landings required" % number)
	check(bounced_every_time, "level %d each stomp bounces the player" % number)
	check(alive_before_second, "level %d first hit leaves enemy alive" % number)
	check(is_instance_valid(enemy) and enemy.defeated, "level %d second hit defeats enemy" % number)
	# Freeze the player before landing so remaining checks isolate enemy removal.
	player.set_physics_process(false)
	await frames(18)
	check(not is_instance_valid(enemy), "level %d defeated enemy disappears" % number)

func check_side_contact():
	await open_level(1)
	var enemy = current_scene.get_node("Sansar1")
	var player = current_scene.get_node("Player")
	# Use the clear starting platform so map edits cannot block the test landing.
	enemy.speed = 0.0
	enemy.global_position = Vector2(256, 448)
	enemy.velocity = Vector2.ZERO
	player.global_position = enemy.global_position - Vector2(110, 0)
	player.velocity = Vector2.ZERO
	await frames(2)
	Input.action_press("Right")
	for i in range(30):
		await frames(1)
		if player.respawning:
			break
	Input.action_release("Right")
	check(player.respawning and enemy.stomp_count == 0, "side contact kills player without damaging enemy")
	await frames(50)
	check(not player.respawning, "side contact uses existing respawn")

func check_contact_from_below():
	await open_level(1)
	var enemy = current_scene.get_node("Sansar1")
	var player = current_scene.get_node("Player")
	enemy.set_physics_process(false)
	enemy.global_position = Vector2(256, 270)
	player.global_position = Vector2(enemy.global_position.x, 400)
	player.velocity = Vector2(0, -650)
	for i in range(20):
		await frames(1)
		if player.respawning:
			break
	check(player.respawning and enemy.stomp_count == 0, "rising into enemy from below is not a stomp")
	await frames(60)

func check_moving_enemy():
	await open_level(3)
	var enemy = current_scene.get_node("Sansar1")
	var player = current_scene.get_node("Player")
	# Track the live patrol from above; vertical movement remains real player physics.
	player.global_position = enemy.global_position - Vector2(0, 180)
	player.velocity = Vector2(0, 100)
	for i in range(60):
		if enemy.stomp_count > 0 or player.respawning:
			break
		player.global_position.x = enemy.global_position.x
		await frames(1)
	check(enemy.stomp_count == 1 and not player.respawning, "moving enemy accepts a top stomp")
	# The same rising bounce must not count as another hit.
	await frames(5)
	check(enemy.stomp_count == 1, "one landing does not count multiple times")

func run_checks():
	for number in range(1, 4):
		await check_two_landings(number)
	await check_side_contact()
	await check_contact_from_below()
	await check_moving_enemy()
	current_scene.queue_free()
	current_scene = null
	await frames(4)
	print("STOMP CHECKS COMPLETE; failures=", failures)
	quit(0 if failures == 0 else 1)
