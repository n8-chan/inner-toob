extends StaticBody2D

@export var drift_speed: float = 0.0

func _ready() -> void:
	add_to_group("obstacle")

func _physics_process(delta: float) -> void:
	if drift_speed != 0.0:
		position.x += drift_speed * delta
