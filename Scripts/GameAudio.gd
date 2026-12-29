extends "res://Scripts/AudioManager.gd"

const MUSIC_BUS = "Music"
const EFFECTS_BUS = "Effects"
var music: AudioStreamPlayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus_name in [MUSIC_BUS,EFFECTS_BUS]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var index = AudioServer.bus_count-1
			AudioServer.set_bus_name(index,bus_name)
			AudioServer.set_bus_send(index,"Master")
	for effect in [jump_sfx,coin_pickup_sfx,death_sfx,respawn_sfx,level_complete_sfx]:
		effect.bus = EFFECTS_BUS
		effect.process_mode = Node.PROCESS_MODE_ALWAYS
	jump_sfx.volume_db = -12
	coin_pickup_sfx.volume_db = -6
	coin_pickup_sfx.max_polyphony = 4
	death_sfx.volume_db = -5
	level_complete_sfx.volume_db = -10
	music = AudioStreamPlayer.new()
	music.name = "BackgroundMusic"
	music.bus = MUSIC_BUS
	music.volume_db = 4
	music.process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		music.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	music.stream = load("res://Assets/Sound/Music/forest_theme.wav")
	add_child(music)
	music.play()

func _process(_delta):
	# Final videosu oynarken arka plan müziğini duraklat.
	var flow = get_node_or_null("/root/AdventureFlow")
	if flow and music and music.stream_paused != flow.ending_video:
		music.stream_paused = flow.ending_video
