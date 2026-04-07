extends Node2D

const VIEWPORT_W := 336
const VIEWPORT_H := 240
const TILE_SIZE := 16
const RIVER_MIN_WIDTH := 8  # in tiles
const RIVER_MAX_WIDTH := 14
const RIVER_CENTER_X := 10  # tile index for center (approx 160px)
const GENERATE_AHEAD := 60  # tiles ahead of camera to generate
const CLEANUP_BEHIND := 30  # tiles behind camera to clean up

var generated_up_to_y := 0  # furthest Y tile row generated
var river_center_x: float = 10.0
var river_width: float = 12.0
var rng := RandomNumberGenerator.new()

# Spawning
var next_obstacle_y := 10  # tile row for next obstacle
var next_collectible_y := 8

@onready var camera: Camera2D = $World/Camera2D
@onready var tilemap_banks: TileMapLayer = $World/River/BankLayer
@onready var tilemap_water: TileMapLayer = $World/River/WaterLayer
@onready var obstacles_node: Node2D = $World/Obstacles
@onready var collectibles_node: Node2D = $World/Collectibles
@onready var players_node: Node2D = $World/Players
@onready var projectiles_node: Node2D = $World/Projectiles

var rock_scene := preload("res://scenes/obstacles/Rock.tscn")
var log_scene := preload("res://scenes/obstacles/Log.tscn")
var collectible_scene := preload("res://scenes/collectibles/Collectible.tscn")
var player_scene := preload("res://scenes/player/Player.tscn")

func _ready() -> void:
	rng.randomize()
	_setup_tileset()
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over.connect(_on_game_over)
	# Position camera at start
	camera.global_position = Vector2(VIEWPORT_W / 2.0, VIEWPORT_H / 2.0)
	# Generate initial river
	_generate_river_rows(0, GENERATE_AHEAD * 2)
	# Show title
	$UILayer/TitleScreen.visible = true
	$UILayer/GameOverScreen.visible = false

func _on_game_started(num_players: int) -> void:
	$UILayer/TitleScreen.visible = false
	$UILayer/GameOverScreen.visible = false
	_spawn_players(num_players)

func _on_game_over() -> void:
	$UILayer/GameOverScreen.visible = true

func _physics_process(_delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	var camera_tile_y := int(camera.global_position.y / TILE_SIZE)
	# Generate ahead
	if camera_tile_y + GENERATE_AHEAD > generated_up_to_y:
		_generate_river_rows(generated_up_to_y, camera_tile_y + GENERATE_AHEAD)
	# Cleanup behind (remove obstacles that are far behind camera)
	_cleanup_behind(camera.global_position.y - CLEANUP_BEHIND * TILE_SIZE)

func _setup_tileset() -> void:
	var tileset := RiverSetup.create_river_tileset()
	tilemap_banks.tile_set = tileset
	tilemap_water.tile_set = tileset

func _generate_river_rows(from_y: int, to_y: int) -> void:
	for y in range(from_y, to_y):
		# Wander the river center
		river_center_x += rng.randf_range(-0.3, 0.3)
		river_center_x = clampf(river_center_x, 4.0, 17.0)

		# Vary width slightly
		river_width += rng.randf_range(-0.1, 0.1)
		river_width = clampf(river_width, float(RIVER_MIN_WIDTH), float(RIVER_MAX_WIDTH))

		var left_bank := int(river_center_x - river_width / 2.0)
		var right_bank := int(river_center_x + river_width / 2.0)

		for x in range(0, 21):  # 21 tiles * 16 = 336 pixels
			var tile_pos := Vector2i(x, y)
			if x <= left_bank or x >= right_bank:
				# Bank tile (brown)
				tilemap_banks.set_cell(tile_pos, 0, Vector2i(1, 0))
			else:
				# Water tile (blue)
				tilemap_water.set_cell(tile_pos, 0, Vector2i(0, 0))

		# Spawn obstacles
		if y >= next_obstacle_y:
			_maybe_spawn_obstacle(y, left_bank, right_bank)
			next_obstacle_y = y + rng.randi_range(3, 8)

		# Spawn collectibles
		if y >= next_collectible_y:
			_maybe_spawn_collectible(y, left_bank, right_bank)
			next_collectible_y = y + rng.randi_range(5, 12)

	generated_up_to_y = to_y

func _maybe_spawn_obstacle(tile_y: int, left: int, right: int) -> void:
	if right - left < 4:
		return
	var x_tile := rng.randi_range(left + 2, right - 2)
	var pos := Vector2(x_tile * TILE_SIZE + TILE_SIZE / 2, tile_y * TILE_SIZE + TILE_SIZE / 2)

	var obstacle: Node2D
	if rng.randf() < 0.5:
		obstacle = rock_scene.instantiate()
	else:
		obstacle = log_scene.instantiate()
	obstacle.global_position = pos
	obstacles_node.add_child(obstacle)

func _maybe_spawn_collectible(tile_y: int, left: int, right: int) -> void:
	if right - left < 4:
		return
	var x_tile := rng.randi_range(left + 2, right - 2)
	var pos := Vector2(x_tile * TILE_SIZE + TILE_SIZE / 2, tile_y * TILE_SIZE + TILE_SIZE / 2)

	var item: Area2D = collectible_scene.instantiate()
	# Randomly pick type
	var roll := rng.randf()
	if roll < 0.4:
		item.type = item.Type.TREASURE
		item.point_value = rng.randi_range(50, 200)
	elif roll < 0.7:
		item.type = item.Type.CAN
	elif roll < 0.85:
		item.type = item.Type.PATCH
	else:
		item.type = item.Type.LETTER
		var letters := ["T", "O", "O", "B", "I", "N"]
		item.letter_char = letters[rng.randi() % letters.size()]

	item.global_position = pos
	collectibles_node.add_child(item)

func _cleanup_behind(min_y: float) -> void:
	for child in obstacles_node.get_children():
		if child.global_position.y < min_y:
			child.queue_free()
	for child in collectibles_node.get_children():
		if child.global_position.y < min_y:
			child.queue_free()
	for child in projectiles_node.get_children():
		if child.global_position.y < min_y:
			child.queue_free()

func _spawn_players(num_players: int) -> void:
	# Clear existing players
	for child in players_node.get_children():
		child.queue_free()

	var start_y: float = camera.global_position.y + 40.0

	var p1 := player_scene.instantiate()
	p1.player_index = 0
	p1.global_position = Vector2(VIEWPORT_W / 2.0, start_y)
	players_node.add_child(p1)

	if num_players >= 2:
		var p2 := player_scene.instantiate()
		p2.player_index = 1
		p2.global_position = Vector2(VIEWPORT_W / 2.0 + 40.0, start_y)
		players_node.add_child(p2)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if GameManager.state == GameManager.GameState.PLAYING:
			GameManager.state = GameManager.GameState.PAUSED
			get_tree().paused = true
		elif GameManager.state == GameManager.GameState.PAUSED:
			GameManager.state = GameManager.GameState.PLAYING
			get_tree().paused = false
