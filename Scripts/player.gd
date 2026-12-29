extends CharacterBody2D

# --------- VARIABLES ---------- #

@export var move_speed : float = 400
@export var jump_force : float = 650
@export var gravity : float = 30
var is_grounded : bool = false
var movement_enabled : bool = true
var respawning := false
var exiting := false

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var death_particles = $DeathParticles

# --------- BUILT-IN FUNCTIONS ---------- #

func _physics_process(_delta):
	if respawning or exiting:
		return
	movement()
	if global_position.y > 760:
		die()

func _process(_delta):
	if respawning or exiting:
		return
	player_animations()
	flip_player()
	
# --------- CUSTOM FUNCTIONS ---------- #

# <-- Player Movement Code -->
func movement():
	# Gravity
	if !is_on_floor():
		velocity.y += gravity
	
	handle_jumping()
	
	# Move Player
	var inputAxis = 0.0
	if movement_enabled:
		inputAxis = Input.get_axis("Left", "Right")
	velocity.x = inputAxis * move_speed
	move_and_slide()

# One jump per landing; additional presses in the air are ignored.
func handle_jumping():
	if Input.is_action_just_pressed("Jump") and movement_enabled and is_on_floor():
		jump()

# Player jump
func jump():
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force

# Handle Player Animations
func player_animations():
	
	if is_on_floor():
		if abs(velocity.x) > 0:
			player_sprite.play("Walk", 1.5)
		else:
			player_sprite.play("Idle")
	else:
		# Select the airborne animation once. Replaying a paused animation every
		# frame resets its pose before selecting the next one.
		if player_sprite.animation != &"Jump":
			player_sprite.animation = &"Jump"
			player_sprite.pause()
		if velocity.y < -400:
			player_sprite.frame = 1
		elif velocity.y < -120:
			player_sprite.frame = 2
		elif velocity.y < 120:
			player_sprite.frame = 3
		else:
			player_sprite.frame = 4

# Flip player sprite based on X velocity
func flip_player():
	if velocity.x < 0: 
		player_sprite.flip_h = true
	elif velocity.x > 0:
		player_sprite.flip_h = false

# Tween Animations
func death_tween():
	if respawning or exiting:
		return
	respawning = true
	movement_enabled = false
	velocity = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(player_sprite, "position", Vector2.ZERO, 0.15)
	await tween.finished
	global_position = spawn_point.global_position
	scale = Vector2.ONE
	await get_tree().create_timer(0.3).timeout
	movement_enabled = true
	respawning = false
	respawn_tween()

func respawn_tween():
	var tween = create_tween()
	tween.stop(); tween.play()
	tween.tween_property(player_sprite, "scale", Vector2.ONE, 0.15) 
	tween.parallel().tween_property(player_sprite, "position", Vector2(0,-64), 0.15)

func enter_exit():
	exiting = true
	movement_enabled = false
	velocity = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.25)

func die():
	if respawning or exiting:
		return
	AudioManager.death_sfx.play()
	death_particles.emitting = true
	death_tween()

# --------- SIGNALS ---------- #

# Reset the player's position to the current level spawn point if collided with any trap
func _on_collision_body_entered(body):
	if body.is_in_group("Traps"):
		die()
