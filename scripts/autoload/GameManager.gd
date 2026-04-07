extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal letter_collected(letter: String)
signal cans_changed(new_count: int)
signal game_over
signal game_started(num_players: int)
signal level_completed

enum GameState { TITLE, PLAYER_SELECT, LEVEL_INTRO, PLAYING, PAUSED, RESPAWNING, GAME_OVER }

var state: GameState = GameState.TITLE
var score: int = 0
var lives: int = 3
var current_level: int = 0
var collected_letters: Array[String] = []
var extra_life_thresholds: Array[int] = [10000, 30000, 70000]
var num_players: int = 1

func start_game(players: int = 1) -> void:
	num_players = players
	reset()
	state = GameState.PLAYING
	game_started.emit(num_players)

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)
	_check_extra_life()

func _check_extra_life() -> void:
	for threshold in extra_life_thresholds:
		if score >= threshold:
			lives += 1
			lives_changed.emit(lives)
			extra_life_thresholds.erase(threshold)
			break

func lose_life() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		state = GameState.GAME_OVER
		game_over.emit()
	else:
		state = GameState.RESPAWNING

func collect_letter(letter: String) -> void:
	if letter not in collected_letters:
		collected_letters.append(letter)
		letter_collected.emit(letter)
		if collected_letters.size() == 6:  # T-O-O-B-I-N
			lives += 1
			lives_changed.emit(lives)
			collected_letters.clear()
			add_score(5000)

func next_level() -> void:
	current_level += 1
	collected_letters.clear()
	level_completed.emit()

func reset() -> void:
	score = 0
	lives = 3
	current_level = 0
	collected_letters.clear()
	extra_life_thresholds = [10000, 30000, 70000]
	score_changed.emit(score)
	lives_changed.emit(lives)
