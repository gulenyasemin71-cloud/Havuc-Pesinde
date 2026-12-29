@tool
extends Node2D

@export var cave_regions: Array[Rect2] = []
@export var mountain_regions: Array[Rect2] = []
@export_range(1,3) var theme_day: int = 1

func _ready():
	queue_redraw()

func _draw():
	var backgrounds = [Color("162a30"),Color("302c27"),Color("111f4a88")]
	var insets = [Color("1d3439"),Color("3b3730"),Color("1c326e55")]
	var stones = [Color("33474a"),Color("504c42"),Color("758bb6a0")]
	var lights = [Color("91c5ab88"),Color("ddbc8588"),Color("92e9ffbb")]
	var index = clampi(theme_day-1,0,2)
	for cave in cave_regions:
		draw_rect(cave,backgrounds[index])
		draw_rect(cave.grow(-22),insets[index])
		for x in range(int(cave.position.x)+18,int(cave.end.x),96):
			var variation = abs(sin(x*0.137))
			var top = cave.position.y
			draw_colored_polygon(PackedVector2Array([Vector2(x,top),Vector2(x+28,top),Vector2(x+13,top+12+variation*15)]),stones[index])
			var bottom = cave.end.y
			draw_circle(Vector2(x+34,bottom-13),15,Color(lights[index],0.08))
			draw_circle(Vector2(x+34,bottom-13),4,lights[index])
			var crack_y = top+45+variation*maxf(20,cave.size.y-80)
			draw_line(Vector2(x,crack_y),Vector2(x+21,crack_y+9),Color(stones[index],0.25),2)
			draw_line(Vector2(x+21,crack_y+9),Vector2(x+16,crack_y+23),Color(stones[index],0.25),2)
