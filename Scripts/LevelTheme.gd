extends Node2D

# Distinct materials and lighting: green woodland, warm alpine rock, frozen grotto.
func _ready():
	var day: int = $LevelFinishDoor.chapter
	var ground_colors = [Color.WHITE,Color(0.92,0.85,0.74),Color(0.57,0.76,0.97)]
	var rock_colors = [Color(0.92,0.98,0.94),Color(0.78,0.76,0.68),Color(0.47,0.66,0.89)]
	$Level/Ground.self_modulate = ground_colors[day-1]
	$Level/Roof.self_modulate = rock_colors[day-1]
	$Level/Lava.self_modulate = [Color.WHITE,Color(0.91,0.92,0.93),Color(0.67,0.83,1.0)][day-1]
	for platform in $Platforms.get_children():
		platform.get_node("Sprite2D").self_modulate = rock_colors[day-1]
	$BiomeDecor.theme_day = day
	$BiomeDecor.queue_redraw()
