extends Control

@onready var score_texture = %Score/ScoreTexture
@onready var score_label = %Score/ScoreLabel
@onready var door = owner.get_node_or_null("LevelFinishDoor")

func _process(_delta):
	if is_instance_valid(door):
		score_label.text = "%d / %d" % [GameManager.level_score, door.required_carrots]
	else:
		score_label.text = str(GameManager.level_score)
