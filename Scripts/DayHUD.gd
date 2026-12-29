extends CanvasLayer
const UI = preload("res://Scripts/AdventureUI.gd")
var player: CharacterBody2D
var door: Area2D
var route: ProgressBar
var day: int = 1

func _ready():
	layer = 3
	var scene = get_parent()
	player = scene.get_node("Player")
	door = scene.get_node("LevelFinishDoor")
	day = door.chapter
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var badge = UI.panel(Color("15362cdb"),14)
	badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -226
	badge.offset_right = -18
	badge.offset_top = 14
	badge.offset_bottom = 76
	root.add_child(badge)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation",7)
	badge.add_child(column)
	column.add_child(UI.label("%d. Gün" % day,16,UI.CREAM))
	route = ProgressBar.new()
	route.custom_minimum_size.y = 5
	route.show_percentage = false
	route.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route.add_theme_stylebox_override("background",UI.style(Color("385246"),3))
	var fill = StyleBoxFlat.new()
	fill.bg_color = UI.AMBER
	fill.set_corner_radius_all(3)
	route.add_theme_stylebox_override("fill",fill)
	# No padding: a thin route indicator replaces the verbose objective panel.
	var track = StyleBoxFlat.new()
	track.bg_color = Color("385246")
	track.set_corner_radius_all(3)
	route.add_theme_stylebox_override("background",track)
	column.add_child(route)
	var pause = UI.button("II",pause_game,false,35)
	pause.tooltip_text = "Mola · ESC"
	pause.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	pause.offset_left = -74
	pause.offset_right = -18
	pause.offset_top = -53
	pause.offset_bottom = -18
	root.add_child(pause)

func _process(_delta):
	if is_instance_valid(player) and is_instance_valid(door):
		route.value = clampf(player.global_position.x / door.global_position.x * 100.0,0.0,100.0)

func pause_game():
	var event = InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	AdventureFlow._unhandled_key_input(event)
