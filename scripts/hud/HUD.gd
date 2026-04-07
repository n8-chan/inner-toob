extends CanvasLayer

@onready var score_label: Label = $MarginContainer/VBoxContainer/ScoreLabel
@onready var lives_label: Label = $MarginContainer/VBoxContainer/LivesLabel
@onready var cans_label: Label = $MarginContainer/VBoxContainer/CansLabel
@onready var letters_label: Label = $MarginContainer/VBoxContainer/LettersLabel

func _ready() -> void:
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	GameManager.cans_changed.connect(_on_cans_changed)
	GameManager.letter_collected.connect(_on_letter_collected)
	_refresh()

func _refresh() -> void:
	_on_score_changed(GameManager.score)
	_on_lives_changed(GameManager.lives)
	_on_cans_changed(5)
	_update_letters()

func _on_score_changed(new_score: int) -> void:
	score_label.text = "SCORE: %d" % new_score

func _on_lives_changed(new_lives: int) -> void:
	lives_label.text = "LIVES: %d" % new_lives

func _on_cans_changed(new_count: int) -> void:
	cans_label.text = "CANS: %d" % new_count

func _on_letter_collected(_letter: String) -> void:
	_update_letters()

func _update_letters() -> void:
	var toobin := "TOOBIN"
	var display := ""
	for c in toobin:
		if c in GameManager.collected_letters:
			display += c
		else:
			display += "_"
	letters_label.text = display
