extends Control
const UI = preload("res://Scripts/AdventureUI.gd")
var settings: Control

func _ready():
	var stage = UI.stage(self,AdventureFlow.BACKGROUNDS[0])
	var title = UI.label("Havuç Peşinde",55,UI.CREAM,true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(title)
	UI.place(title,Vector2(60,135),Vector2(1032,82))
	for number in range(1,5):
		add_level_circle(stage,number)
	var settings_button = UI.button("Ayarlar",open_settings,false,44)
	settings_button.name = "SettingsButton"
	stage.add_child(settings_button)
	UI.place(settings_button,Vector2(480,548),Vector2(192,46))
	stage.get_node("Stage1Button").grab_focus()

func circle_style(color: Color,border: Color,thickness: int = 2) -> StyleBoxFlat:
	var box = UI.style(color,70,border)
	box.set_border_width_all(thickness)
	return box

func add_level_circle(stage: Control,number: int):
	var available = AdventureFlow.is_stage_unlocked(number)
	var colors = [Color("efbd69"),Color("a9c786"),Color("d3977b"),Color("8fbae0")]
	var circle = Button.new()
	circle.name = "Stage%dButton" % number
	circle.text = str(number)
	circle.disabled = not available
	circle.mouse_filter = Control.MOUSE_FILTER_STOP if available else Control.MOUSE_FILTER_IGNORE
	circle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW
	circle.add_theme_font_override("font",UI.FONT)
	circle.add_theme_font_size_override("font_size",46)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		circle.add_theme_color_override(state,UI.INK)
	circle.add_theme_color_override("font_disabled_color",Color("8f9a90"))
	circle.add_theme_stylebox_override("normal",circle_style(colors[number-1],Color("fff4da99")))
	circle.add_theme_stylebox_override("hover",circle_style(colors[number-1].lightened(0.12),UI.CREAM,3))
	circle.add_theme_stylebox_override("pressed",circle_style(colors[number-1].darkened(0.12),UI.CREAM,3))
	circle.add_theme_stylebox_override("disabled",circle_style(Color("344439"),Color("71817466")))
	circle.add_theme_stylebox_override("focus",circle_style(Color.TRANSPARENT,UI.CREAM,3))
	circle.pressed.connect(func(): AdventureFlow.start_stage(number))
	stage.add_child(circle)
	UI.place(circle,Vector2(206+(number-1)*200,302),Vector2(140,140))
	var names = ["Eğitim Bölümü","Orman","Dağ","Buzlu Mağara"]
	var caption = UI.label(names[number-1],15,UI.CREAM if available else Color("a1ada1"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.add_child(caption)
	UI.place(caption,Vector2(186+(number-1)*200,461),Vector2(180,28))

func open_settings():
	if not is_instance_valid(settings):
		settings = UI.show_settings(self)

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if is_instance_valid(settings):
			settings.queue_free()
		else:
			open_settings()
		get_viewport().set_input_as_handled()
