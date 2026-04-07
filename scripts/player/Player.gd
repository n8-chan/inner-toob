extends CharacterBody2D

@export var paddle_strength: float = 200.0
@export var upstream_strength: float = 120.0
@export var river_current: float = 50.0
@export var drag: float = 0.92
@export var player_index: int = 0
@export var can_scene: PackedScene
@export var max_tube_health: int = 4
@export var throw_cooldown: float = 0.3

var input_prefix: String
var can_count: int = 5
var tube_health: int
var is_invincible: bool = false
var invincible_timer: float = 0.0
var throw_timer: float = 0.0

func _ready() -> void:
	input_prefix = "p1_" if player_index == 0 else "p2_"
	tube_health = max_tube_health
	add_to_group("player")

func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return

	_handle_movement(delta)
	_handle_throwing(delta)
	_check_screen_bounds()
	_update_invincibility(delta)

func _handle_movement(delta: float) -> void:
	var paddle_force := Vector2.ZERO

	var left := Input.is_action_pressed(input_prefix + "paddle_left")
	var right := Input.is_action_pressed(input_prefix + "paddle_right")
	var up := Input.is_action_pressed(input_prefix + "paddle_up")
	var down := Input.is_action_pressed(input_prefix + "paddle_down")

	# Horizontal movement (arm paddling)
	if left and right:
		paddle_force.y += paddle_strength
	elif left:
		paddle_force.x += paddle_strength * 0.7
		paddle_force.y += paddle_strength * 0.4
	elif right:
		paddle_force.x -= paddle_strength * 0.7
		paddle_force.y += paddle_strength * 0.4

	# Vertical fine control
	if up:
		paddle_force.y -= upstream_strength
	elif down:
		paddle_force.y += paddle_strength * 0.5

	# River current
	paddle_force.y += river_current

	# Apply water drag + movement
	velocity = velocity * drag + paddle_force * delta
	move_and_slide()

	# Trigger animations
	if left and not right:
		$AnimatedSprite2D.play("paddle_left")
	elif right and not left:
		$AnimatedSprite2D.play("paddle_right")
	elif left and right:
		$AnimatedSprite2D.play("paddle_both")
	else:
		$AnimatedSprite2D.play("idle")

func _handle_throwing(delta: float) -> void:
	throw_timer -= delta
	if throw_timer > 0.0 or can_count <= 0:
		return

	var throw_l := Input.is_action_just_pressed(input_prefix + "throw_left")
	var throw_r := Input.is_action_just_pressed(input_prefix + "throw_right")

	if throw_l and throw_r:
		_throw_can(Vector2(0.0, 1.0))
	elif throw_l:
		_throw_can(Vector2(-0.7, 1.0).normalized())
	elif throw_r:
		_throw_can(Vector2(0.7, 1.0).normalized())

func _throw_can(dir: Vector2) -> void:
	if can_scene == null:
		return
	can_count -= 1
	throw_timer = throw_cooldown
	var can := can_scene.instantiate()
	can.global_position = global_position
	can.direction = dir
	get_tree().current_scene.get_node("World/Projectiles").add_child(can)
	GameManager.cans_changed.emit(can_count)

func _check_screen_bounds() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var screen_top: float = camera.global_position.y - 120.0  # half viewport height
	if global_position.y < screen_top - 32.0:
		die()

func take_damage(amount: int = 1) -> void:
	if is_invincible:
		return
	tube_health -= amount
	_update_tube_visual()
	if tube_health <= 0:
		die()
	else:
		_start_invincibility(1.5)

func collect_patch() -> void:
	tube_health = min(tube_health + 1, max_tube_health)
	_update_tube_visual()

func _update_tube_visual() -> void:
	# Visual feedback: flash red on damage
	if tube_health < max_tube_health:
		modulate = Color(1, 0.5, 0.5)
		get_tree().create_timer(0.2).timeout.connect(func(): modulate = Color.WHITE)

func _start_invincibility(duration: float) -> void:
	is_invincible = true
	invincible_timer = duration

func _update_invincibility(delta: float) -> void:
	if not is_invincible:
		return
	invincible_timer -= delta
	# Blink effect
	visible = fmod(invincible_timer, 0.2) > 0.1
	if invincible_timer <= 0.0:
		is_invincible = false
		visible = true

func die() -> void:
	GameManager.lose_life()
	if GameManager.lives > 0:
		_respawn()
	else:
		queue_free()

func _respawn() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera:
		global_position = Vector2(168.0, camera.global_position.y + 40.0)
	tube_health = max_tube_health
	velocity = Vector2.ZERO
	_start_invincibility(3.0)
	_update_tube_visual()
	GameManager.state = GameManager.GameState.PLAYING
