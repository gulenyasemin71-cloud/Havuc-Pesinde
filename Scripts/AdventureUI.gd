extends RefCounted

const CREAM = Color("fff5dd")
const MUTED = Color("d1d9b5")
const AMBER = Color("f6bb62")
const GREEN = Color("254c3e")
const INK = Color("132c26")
const FONT = preload("res://Assets/Fonts/Star Choco.ttf")

static func style(color: Color, radius: int = 18, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var box = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.set_border_width_all(1 if border.a > 0 else 0)
	box.border_color = border
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box

static func label(text: String, size: int = 18, color: Color = CREAM, display_font: bool = false) -> Label:
	var node = Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	if display_font:
		node.add_theme_font_override("font", title_font())
	return node

static func paragraph(text: String, size: int = 18, color: Color = MUTED) -> Label:
	var node = label(text, size, color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node

static func button(text: String, action: Callable, primary: bool = false, height: int = 46) -> Button:
	var node = Button.new()
	node.text = text
	node.custom_minimum_size.y = height
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_size_override("font_size", 17)
	node.add_theme_color_override("font_color", INK if primary else CREAM)
	node.add_theme_color_override("font_hover_color", INK if primary else CREAM)
	node.add_theme_color_override("font_pressed_color", INK if primary else CREAM)
	node.add_theme_color_override("font_focus_color", INK if primary else CREAM)
	node.add_theme_color_override("font_disabled_color", Color("8b9b8a"))
	var normal = AMBER if primary else Color("294a3a")
	node.add_theme_stylebox_override("normal", style(normal, 14, Color("58715a") if not primary else Color.TRANSPARENT))
	node.add_theme_stylebox_override("hover", style(normal.lightened(0.13), 14, AMBER))
	node.add_theme_stylebox_override("pressed", style(normal.darkened(0.12), 14, AMBER))
	node.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, 14, CREAM))
	node.add_theme_stylebox_override("disabled", style(Color("273d34"), 14))
	node.pressed.connect(action)
	return node

static func panel(color: Color = Color("18362de8"), radius: int = 22) -> PanelContainer:
	var node = PanelContainer.new()
	node.add_theme_stylebox_override("panel", style(color, radius, Color("81946855")))
	return node

static func texture(path: String, minimum: Vector2 = Vector2(72, 72)) -> TextureRect:
	var node = TextureRect.new()
	node.texture = load(path)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = minimum
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func rabbit(minimum: Vector2 = Vector2(210, 210)) -> TextureRect:
	var node = texture("res://Assets/Spritesheet/tavşan.png", minimum)
	var atlas = AtlasTexture.new()
	atlas.atlas = node.texture
	atlas.region = Rect2(0, 0, 128, 128)
	atlas.filter_clip = true
	node.texture = atlas
	return node

static func stage(root: Control, background_path: String) -> Control:
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background = texture(background_path)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(background)
	var shade = ColorRect.new()
	shade.color = Color("0d251bbd")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var design = Control.new()
	design.name = "Stage"
	design.size = Vector2(1152, 648)
	root.add_child(design)
	var fit = func():
		var view = root.get_viewport_rect().size
		var factor = minf(view.x / 1152.0, view.y / 648.0)
		design.scale = Vector2.ONE * factor
		design.position = (view - Vector2(1152, 648) * factor) * 0.5
	root.get_viewport().size_changed.connect(fit)
	fit.call()
	return design

static func place(node: Control, position: Vector2, dimensions: Vector2):
	node.position = position
	node.size = dimensions

static func show_settings(parent: Node) -> Control:
	var flow = parent.get_node("/root/AdventureFlow")
	var overlay = Control.new()
	overlay.name = "Settings"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(overlay)
	var veil = ColorRect.new()
	veil.color = Color("071b17e8")
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(veil)
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card = panel(Color("1b392f"))
	card.custom_minimum_size = Vector2(470, 0)
	center.add_child(card)
	var content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 15)
	card.add_child(content)
	content.add_child(label("Ayarlar", 30, CREAM, true))
	add_volume_control(content,"Müzik","MusicSlider",flow.music_level,flow.set_music)
	add_volume_control(content,"Ses efektleri","SoundSlider",flow.sound_level,flow.set_sound)
	var motion = CheckButton.new()
	motion.text = "Hareketi azalt"
	motion.button_pressed = flow.reduce_motion
	motion.add_theme_color_override("font_color", CREAM)
	motion.add_theme_font_size_override("font_size", 17)
	motion.toggled.connect(func(value):
		flow.reduce_motion = value
		flow.save_progress()
		if parent.has_method("refresh_motion"):
			parent.refresh_motion())
	content.add_child(motion)
	content.add_child(paragraph("A / D: yürü  ·  Boşluk ×2: çift zıpla", 16))
	var close = button("Tamam", overlay.queue_free, true)
	close.name = "CloseSettingsButton"
	content.add_child(close)
	close.grab_focus()
	return overlay

static func add_volume_control(content: VBoxContainer, title: String, control_name: String, value: float, setter: Callable):
	var row = HBoxContainer.new()
	content.add_child(row)
	var heading = label(title,17)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	var percentage = label("%d%%" % int(value*100),17,AMBER)
	row.add_child(percentage)
	var slider = HSlider.new()
	slider.name = control_name
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = value*100
	content.add_child(slider)
	slider.value_changed.connect(func(amount):
		setter.call(amount/100.0)
		percentage.text = "%d%%" % int(amount))

static func title_font() -> Font:
	# Web builds cannot rely on system fonts for missing Turkish characters.
	var font = FONT.duplicate()
	font.fallbacks = [ThemeDB.fallback_font]
	return font
