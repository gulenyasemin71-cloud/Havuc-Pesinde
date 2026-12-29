extends Area2D

@export_enum("Su", "Lav") var hazard_kind: int = 0

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("Player") and body.has_method("die"):
		body.die()
	elif body.is_in_group("Enemies") and body.has_method("defeat") and not body.defeated:
		body.defeat()
