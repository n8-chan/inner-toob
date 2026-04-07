extends Area2D

@export var speed: float = 400.0

var direction: Vector2

func _ready() -> void:
	add_to_group("projectile")
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		area.hit_by_can()
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("obstacle"):
		queue_free()
