extends "res://Scripts/Enemy.gd"

# Hocanin Enemy.gd dosyasindaki yurume ve donme davranisini miras alir.
# Burada sadece ustten ezilme ve yandan temas davranisi eklenir.
@export_range(1, 10) var stomps_to_defeat: int = 2
@export var bounce_multiplier: float = 0.8

var stomp_count: int = 0
var defeated: bool = false
var hit_cooldown: float = 0.0
var damage_tween: Tween

func _physics_process(delta):
	if defeated:
		return
	hit_cooldown = maxf(0.0, hit_cooldown - delta)
	super._physics_process(delta)

func _on_hitbox_body_entered(body):
	if defeated or hit_cooldown > 0.0 or not body.is_in_group("Player"):
		return
	if body.respawning or body.exiting:
		return

	var player_shape = body.get_node("CollisionShape2D")
	var enemy_shape = $CollisionShape2D
	var player_rect: Rect2 = player_shape.global_transform * player_shape.shape.get_rect()
	var enemy_rect: Rect2 = enemy_shape.global_transform * enemy_shape.shape.get_rect()
	var feet: float = player_rect.end.y
	var head: float = enemy_rect.position.y
	var previous_feet: float = feet - body.get_position_delta().y
	var overlaps_body: bool = player_rect.end.x > enemy_rect.position.x + 2.0 and player_rect.position.x < enemy_rect.end.x - 2.0
	var landing_from_above: bool = body.velocity.y > 0.0 and previous_feet <= head + 12.0 and feet <= head + 28.0

	if overlaps_body and landing_from_above:
		stomp_count += 1
		hit_cooldown = 0.12
		# Her basista tavsan yukari seker; sonraki inis ayri bir vurus sayilir.
		body.velocity.y = -body.jump_force * bounce_multiplier
		if body.has_method("reset_air_jump_after_stomp"):
			body.reset_air_jump_after_stomp()
		AudioManager.jump_sfx.play()
		if stomp_count >= stomps_to_defeat:
			defeat()
		else:
			flash_damage()
	else:
		body.die()

func flash_damage():
	if damage_tween:
		damage_tween.kill()
	sprite.modulate = Color(1.0, 0.4, 0.4)
	damage_tween = create_tween()
	damage_tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)

func defeat():
	defeated = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	$Hitbox.set_deferred("monitoring", false)
	$CollisionShape2D.set_deferred("disabled", true)
	sprite.stop()
	if damage_tween:
		damage_tween.kill()
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.2)
	tween.parallel().tween_property(sprite, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
