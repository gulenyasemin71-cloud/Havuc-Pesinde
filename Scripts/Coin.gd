extends Area2D

var collected := false

func _on_body_entered(body):
	if body.is_in_group("Player") and not collected:
		if body.respawning or body.exiting:
			return
		collected = true
		AudioManager.coin_pickup_sfx.play()
		GameManager.add_score()
		queue_free()
