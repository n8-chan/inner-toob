extends Area2D

enum Type { CAN, PATCH, TREASURE, LETTER, SPEED_BOOST }

@export var type: Type = Type.TREASURE
@export var point_value: int = 50
@export var letter_char: String = ""

func _ready() -> void:
	add_to_group("collectible")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		match type:
			Type.CAN:
				body.can_count += 3
				GameManager.cans_changed.emit(body.can_count)
			Type.PATCH:
				body.collect_patch()
			Type.TREASURE:
				GameManager.add_score(point_value)
			Type.LETTER:
				GameManager.collect_letter(letter_char)
			Type.SPEED_BOOST:
				body.velocity.y += 100.0
		queue_free()
