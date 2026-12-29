extends Node

const MENU = "res://Scenes/Interface/MainMenu.tscn"
const STORY = "res://Scenes/Interface/ChapterStory.tscn"
const TUTORIAL = "res://Scenes/Levels/Tutorial.tscn"
const LEVELS = ["res://Scenes/Levels/Level_01.tscn", "res://Scenes/Levels/Level_02.tscn", "res://Scenes/Levels/Level_03.tscn"]
const GOALS = [6, 10, 14]
const TITLES = ["Yeşil orman", "Kayalık dağlar", "Buzlu mağara"]
const BACKGROUNDS = ["res://Assets/Textures/pastel-forest-level1.png", "res://Assets/Textures/alpine-mountain-day2.png", "res://Assets/Textures/frozen-grotto-day3.png"]

var best_carrots: Array = [0, 0, 0]
var completed_days: Array = [false, false, false]
var tutorial_completed: bool = false
var unlocked_day: int = 1
var active_day: int = 1
var last_completed_day: int = 0
var last_harvest: int = 0
var sound_level: float = 0.75
var music_level: float = 0.55
var reduce_motion: bool = false
var pause_layer: CanvasLayer
var changing_scene: bool = false
var ending_video: bool = false
var save_enabled: bool = true
var save_path: String = "user://winter_journey.cfg"

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_progress()
	apply_sound()

func pantry_total() -> int:
	var total := 0
	for amount in best_carrots:
		total += int(amount)
	return total

func is_day_unlocked(day: int) -> bool:
	if not tutorial_completed:
		return false
	if day < 1 or day > LEVELS.size():
		return false
	for previous in range(day-1):
		if not completed_days[previous]:
			return false
	return true

func all_complete() -> bool:
	for day in range(3):
		if not completed_days[day]:
			return false
	return true

func suggested_day() -> int:
	return 1 if all_complete() else unlocked_day

func is_stage_unlocked(stage: int) -> bool:
	return stage == 1 or (stage >= 2 and stage <= 4 and is_day_unlocked(stage-1))

func start_stage(stage: int):
	if changing_scene or not is_stage_unlocked(stage):
		return
	if stage == 1:
		start_tutorial()
	else:
		start_day(stage-1)

func start_tutorial():
	if changing_scene:
		return
	active_day = 0
	GameManager.finished = false
	GameManager.level_score = 0
	GameManager.score = pantry_total()
	close_pause()
	change_to(TUTORIAL)

func complete_tutorial():
	if changing_scene:
		return
	tutorial_completed = true
	GameManager.level_score = 0
	GameManager.score = pantry_total()
	save_progress()
	go_menu()

func start_day(day: int):
	if changing_scene or not is_day_unlocked(day):
		return
	active_day = day
	GameManager.finished = false
	GameManager.level_score = 0
	GameManager.score = pantry_total()
	close_pause()
	change_to(LEVELS[day - 1])

func record_completion(day: int, harvest: int) -> bool:
	if not is_day_unlocked(day) or harvest < GOALS[day-1]:
		return false
	best_carrots[day-1] = maxi(int(best_carrots[day-1]),harvest)
	completed_days[day-1] = true
	unlocked_day = 1
	for previous in range(2):
		if completed_days[previous] and unlocked_day == previous+1:
			unlocked_day = previous+2
	save_progress()
	return true

func complete_day(day: int, harvest: int):
	if changing_scene or not record_completion(day,harvest):
		return
	last_completed_day = day
	last_harvest = harvest
	GameManager.finished = false
	change_to(STORY)

func go_menu():
	close_pause()
	GameManager.finished = false
	change_to(MENU)

func change_to(path: String):
	if changing_scene:
		return
	changing_scene = true
	get_tree().paused = false
	get_tree().call_deferred("change_scene_to_file", path)
	await get_tree().process_frame
	await get_tree().process_frame
	changing_scene = false

func apply_sound():
	# Separate buses keep music audible when effects are muted, and vice versa.
	AudioServer.set_bus_mute(0,false)
	AudioServer.set_bus_volume_db(0,0.0)
	apply_bus_volume("Effects",sound_level)
	apply_bus_volume("Music",music_level)

func apply_bus_volume(bus_name: String,value: float):
	var index = AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_mute(index,value <= 0.001)
	AudioServer.set_bus_volume_db(index,linear_to_db(maxf(value,0.001)))

func set_sound(value: float):
	sound_level = clampf(value,0.0,1.0)
	apply_sound()
	save_progress()

func set_music(value: float):
	music_level = clampf(value,0.0,1.0)
	apply_sound()
	save_progress()

func save_progress():
	if not save_enabled:
		return
	var config = ConfigFile.new()
	config.set_value("progress", "carrots", best_carrots)
	config.set_value("progress", "completed_days", completed_days)
	config.set_value("progress", "tutorial_completed", tutorial_completed)
	config.set_value("settings", "sound", sound_level)
	config.set_value("settings", "music", music_level)
	config.set_value("settings", "reduce_motion", reduce_motion)
	config.save(save_path)

func load_progress():
	var config = ConfigFile.new()
	if config.load(save_path) != OK:
		return
	tutorial_completed = bool(config.get_value("progress","tutorial_completed",false))
	var saved = config.get_value("progress", "carrots", [0, 0, 0])
	if saved is Array and saved.size() == 3:
		for i in range(3):
			best_carrots[i] = maxi(0, int(saved[i]))
	# Legacy harvest totals do not prove completion of the redesigned levels.
	# Preserve those scores, but only new explicit completion records open a level.
	completed_days = [false,false,false]
	var saved_completed = config.get_value("progress","completed_days",[false,false,false])
	if saved_completed is Array and saved_completed.size() == 3:
		for i in range(3):
			completed_days[i] = bool(saved_completed[i])
	unlocked_day = 1
	for i in range(2):
		if completed_days[i] and unlocked_day == i+1:
			unlocked_day = i+2

	sound_level = clampf(float(config.get_value("settings", "sound", 0.75)), 0.0, 1.0)
	music_level = clampf(float(config.get_value("settings","music",0.55)),0.0,1.0)
	reduce_motion = bool(config.get_value("settings", "reduce_motion", false))

func _unhandled_key_input(event):
	if ending_video:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		var scene = get_tree().current_scene
		if scene and scene.has_method("is_lesson_open") and scene.is_lesson_open():
			get_viewport().set_input_as_handled()
			return
		if scene and (scene.scene_file_path in LEVELS or scene.scene_file_path == TUTORIAL):
			if is_instance_valid(pause_layer):
				close_pause()
			else:
				pause_layer = CanvasLayer.new()
				pause_layer.layer = 40
				pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
				pause_layer.set_script(load("res://Scripts/AdventurePause.gd"))
				get_tree().root.add_child(pause_layer)
				get_tree().paused = true
			get_viewport().set_input_as_handled()

func close_pause():
	get_tree().paused = false
	if is_instance_valid(pause_layer):
		pause_layer.queue_free()
	pause_layer = null
