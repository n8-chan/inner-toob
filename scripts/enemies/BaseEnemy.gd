extends Area2D

@export var health: int = 1
@export var points: int = 100
@export var damage: int = 1

func _ready() -> void:
	add_to_group("enemy")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(damage)

func hit_by_can() -> void:
	health -= 1
	if health <= 0:
		GameManager.add_score(points)
		queue_free()
