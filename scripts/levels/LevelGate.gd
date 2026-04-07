extends Area2D

@export var gate_bonus: int = 1000

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.add_score(gate_bonus)
		GameManager.next_level()
