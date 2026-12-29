extends SceneTree
var flow
var scene
var player
var failures = 0
func _initialize(): call_deferred("run")
func frames(n=1):
	for i in range(n): await physics_frame
	await process_frame
func check(condition:bool,message:String):
	print(("PASS " if condition else "FAIL ")+message)
	if not condition: failures+=1
func release():
	Input.action_release("Right")
	Input.action_release("Jump")
func dismiss():
	release()
	check(scene.is_lesson_open() and paused,"Instruction pauses play")
	var before=player.position
	await frames(5)
	check(player.position==before,"Player stays still while instruction is open")
	scene.lesson.find_child("ContinueButton",true,false).pressed.emit()
	await frames(3)
func walk(target:float):
	Input.action_press("Right")
	for i in range(500):
		if player.respawning or player.position.x >= target or scene.is_lesson_open(): break
		await frames()
	release()
	await frames(3)
func jump_to(target:float,twice=false):
	Input.action_press("Right")
	Input.action_press("Jump")
	await frames(2)
	Input.action_release("Jump")
	for i in range(100):
		if twice and i==17: Input.action_press("Jump")
		if twice and i==19: Input.action_release("Jump")
		if scene.is_lesson_open() or player.respawning: break
		if player.position.x>=target: Input.action_release("Right")
		if i>10 and player.is_on_floor(): break
		await frames()
	release()
	await frames(3)
func run():
	await frames(3)
	flow=root.get_node("AdventureFlow")
	flow.save_enabled=false
	flow.tutorial_completed=false
	flow.completed_days=[false,false,false]
	flow.best_carrots=[0,0,0]
	change_scene_to_file(flow.MENU)
	await frames(5)
	for stage in range(2,5): check(not flow.is_stage_unlocked(stage),"Stage %d locked before training" % stage)
	flow.start_stage(2)
	await frames(4)
	check(current_scene.scene_file_path==flow.MENU,"Locked stage cannot start")
	flow.start_stage(1)
	await frames(8)
	scene=current_scene
	player=scene.get_node("Player")
	check(scene.scene_file_path==flow.TUTORIAL,"Training starts first")
	scene.confirm_finish(player)
	check(not scene.finishing,"Training cannot finish before exercises")
	await dismiss()
	await walk(440)
	check(scene.step==1,"Spike warning appears before spike")
	await dismiss()
	await walk(560)
	await jump_to(810)
	if not scene.is_lesson_open(): await walk(810)
	check(not player.respawning and scene.step==2,"Player jumps over spike and reaches enemy lesson")
	await dismiss()
	await walk(914)
	await jump_to(1210)
	if not scene.is_lesson_open(): await walk(1255)
	check(not player.respawning and scene.step==3,"First enemy can be jumped over")
	await dismiss()
	await walk(1430)
	await jump_to(1536,true)
	await frames(35)
	check(scene.practice_done,"Real double jump collects raised carrot")
	await dismiss()
	# Walk off the raised platform, then approach the stationary practice enemy.
	await walk(2070)
	Input.action_press("Right")
	Input.action_press("Jump")
	await frames(2)
	Input.action_release("Jump")
	for i in range(200):
		if player.position.x>=2208: Input.action_release("Right")
		var enemy=scene.get_node_or_null("PracticeEnemy")
		if not is_instance_valid(enemy) or enemy.defeated: break
		if player.respawning: break
		await frames()
	release()
	await frames(15)
	check(scene.enemy_done and not player.respawning,"Two real landings defeat enemy across its body")
	await walk(2440)
	check(scene.step==5,"Water lesson follows combat")
	await dismiss()
	await walk(2590)
	await jump_to(2784)
	await frames(10)
	await jump_to(2970)
	await walk(3030)
	check(scene.water_done and not player.respawning,"Water crossed using stone and jumps")
	await walk(3360)
	check(scene.finishing and scene.is_lesson_open(),"Exit displays training completion")
	await dismiss()
	await frames(8)
	check(current_scene.scene_file_path==flow.MENU,"Completion returns to stage selection")
	check(flow.tutorial_completed and flow.is_stage_unlocked(2),"Training unlocks forest")
	flow.save_path="/private/tmp/havuc-tutorial/progress.cfg"
	flow.save_enabled=true
	flow.save_progress()
	flow.tutorial_completed=false
	flow.load_progress()
	flow.save_enabled=false
	check(flow.tutorial_completed and flow.is_stage_unlocked(2),"Training completion survives save and reload")
	check(not flow.is_stage_unlocked(3) and not flow.is_stage_unlocked(4),"Mountain and cave remain locked")
	check(current_scene.get_node("Stage/Stage2Button").disabled==false,"Unlocked stage has enabled button")
	check(flow.record_completion(1,6) and flow.is_stage_unlocked(3),"Forest completion unlocks mountain")
	check(not flow.is_stage_unlocked(4),"Cave still locked until mountain completed")
	check(flow.record_completion(2,10) and flow.is_stage_unlocked(4),"Mountain completion unlocks cave")
	var game=root.get_node("GameManager")
	check(game.score==0,"Training carrots do not enter story pantry")
	print("TUTORIAL CHECKS: %d failures" % failures)
	quit(1 if failures else 0)
