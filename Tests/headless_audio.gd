extends SceneTree
var failures = 0
func _initialize(): call_deferred("run")
func frames(n=3):
	for i in range(n): await physics_frame
	await process_frame
func check(ok:bool,message:String):
	print(("PASS " if ok else "FAIL ")+message)
	if not ok: failures+=1
func run():
	await frames()
	var flow = root.get_node("AdventureFlow")
	var manager = root.get_node("AudioManager")
	flow.save_enabled=false
	var music_bus=AudioServer.get_bus_index("Music")
	var effects_bus=AudioServer.get_bus_index("Effects")
	check(music_bus>0 and effects_bus>0,"Separate music and effect buses exist")
	check(manager.music.playing,"Background music starts automatically")
	check(manager.music.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"Music loops continuously")
	check(manager.music.stream.get_length()>59,"Music has full length")
	change_scene_to_file(flow.MENU)
	await frames()
	current_scene.open_settings()
	var settings=current_scene.get_node("Settings")
	var full_screen_found=false
	for node in settings.find_children("*","CheckButton",true,false):
		if node.text=="Tam ekran": full_screen_found=true
	check(not full_screen_found,"No fullscreen option in settings")
	var music_slider=settings.find_child("MusicSlider",true,false)
	var effects_slider=settings.find_child("SoundSlider",true,false)
	music_slider.value=0
	effects_slider.value=65
	check(AudioServer.is_bus_mute(music_bus) and not AudioServer.is_bus_mute(effects_bus),"Music can mute independently")
	music_slider.value=55
	effects_slider.value=0
	check(not AudioServer.is_bus_mute(music_bus) and AudioServer.is_bus_mute(effects_bus),"Effects can mute independently")
	check(not AudioServer.is_bus_mute(0),"Master stays available for independent channels")
	effects_slider.value=75
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/private/tmp/havuc-audio/settings.png")
	var music_id=manager.music.get_instance_id()
	change_scene_to_file(flow.LEVELS[0])
	await frames(5)
	check(manager.music.get_instance_id()==music_id and manager.music.playing,"Music continues across scene changes")
	var player=current_scene.get_node("Player")
	player.set_physics_process(false)
	var carrot=current_scene.get_node("Coins/Carrot1")
	carrot._on_body_entered(player)
	check(manager.coin_pickup_sfx.playing and manager.coin_pickup_sfx.bus=="Effects","Collecting carrot triggers effect")
	check(manager.coin_pickup_sfx.volume_db>=-10,"Carrot effect is audible")
	player.die()
	check(manager.death_sfx.playing and manager.death_sfx.bus=="Effects","Death triggers effect")
	check(manager.death_sfx.volume_db>=-10,"Death effect is audible")
	flow.ending_video=true
	await frames()
	check(manager.music.stream_paused,"Music pauses during original finale video")
	flow.ending_video=false
	await frames()
	check(not manager.music.stream_paused,"Music resumes after finale video")
	flow.save_path="/private/tmp/havuc-audio/settings-test.cfg"
	flow.save_enabled=true
	flow.set_music(0.37)
	flow.set_sound(0.62)
	flow.music_level=0
	flow.sound_level=0
	flow.load_progress()
	flow.apply_sound()
	check(is_equal_approx(flow.music_level,0.37) and is_equal_approx(flow.sound_level,0.62),"Separate volumes survive save and reload")
	flow.save_enabled=false
	print("AUDIO CHECKS failures=",failures)
	quit(failures)
