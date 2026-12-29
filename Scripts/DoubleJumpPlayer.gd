extends "res://Scripts/player.gd"

var jumps_used: int = 0

func handle_jumping():
	if is_on_floor():
		jumps_used = 0
	elif jumps_used == 0:
		# Walking off a ledge leaves one air jump, not two extra jumps.
		jumps_used = 1
	if movement_enabled and Input.is_action_just_pressed("Jump") and jumps_used < 2:
		jump()
		jumps_used += 1

func reset_air_jump_after_stomp():
	jumps_used = 1
