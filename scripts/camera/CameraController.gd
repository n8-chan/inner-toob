extends Camera2D

@export var scroll_speed: float = 60.0
@export var speed_increase_per_level: float = 10.0

var current_scroll_speed: float

func _ready() -> void:
	current_scroll_speed = scroll_speed
	make_current()

func _physics_process(delta: float) -> void:
	if GameManager.state == GameManager.GameState.PLAYING:
		position.y += current_scroll_speed * delta

func set_level_speed(level: int) -> void:
	current_scroll_speed = scroll_speed + (level * speed_increase_per_level)
