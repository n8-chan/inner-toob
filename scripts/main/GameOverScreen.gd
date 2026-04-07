extends Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("confirm"):
		get_tree().reload_current_scene()
