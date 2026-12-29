extends CanvasLayer
const UI = preload("res://Scripts/AdventureUI.gd")
var settings: Control

func _ready():
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var shade = ColorRect.new()
	shade.color = Color("0d251bdb")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel = UI.panel(Color("1b392f"))
	panel.custom_minimum_size = Vector2(390, 0)
	center.add_child(panel)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 15)
	panel.add_child(column)
	column.add_child(UI.label("Kısa bir mola", 31, UI.CREAM, true))
	column.add_child(UI.paragraph("Pofuduk seni burada bekliyor.", 17))
	var resume = UI.button("Yola devam et", AdventureFlow.close_pause, true)
	column.add_child(resume)
	column.add_child(UI.button("Ayarlar", func():
		if not is_instance_valid(settings):
			settings = UI.show_settings(root)))
	column.add_child(UI.button("Seviye seç", AdventureFlow.go_menu))
	column.add_child(UI.paragraph("Bu günün tamamlanmamış havuçları kilere eklenmez.", 14))
	resume.grab_focus()
