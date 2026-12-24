extends Node2D
## Runs one level: loads it, counts moves, and handles undo, hints and victory.

enum State { LOADING, PLAYING, THINKING, WON }

## Sizes in board units at zoom 1. See docs/TDD.md, "Screen layout".
const BLOCK_SIZE: Vector2 = Vector2(1080, 1346)
const SHOPS_HEIGHT: float = 330.0
const SIDEWALK_GAP: float = 58.0
const BOARD_LEFT: float = 54.0
const TUTORIAL_LEVELS: int = 2

var _state: State = State.LOADING
var _level: LevelData
var _board: BoardState
var _history: MoveHistory = MoveHistory.new()
var _solver_task: int = -1
var _solution: PuzzleSolver.Solution
var _bubble_tween: Tween

@onready var _background: StreetBackground = $BackgroundLayer/Background
@onready var _board_view: BoardView = $Board
@onready var _bubble: Control = $Board/Bubble
@onready var _bubble_label: Label = $Board/Bubble/Label
@onready var _hud: Hud = $UI/Hud
@onready var _pause_panel: Control = $UI/PausePanel
@onready var _complete_panel: CompletePanel = $UI/CompletePanel


func _ready() -> void:
	_hud.pause_pressed.connect(_open_pause)
	_hud.undo_pressed.connect(_undo)
	_hud.restart_pressed.connect(_restart)
	_hud.hint_pressed.connect(_ask_for_hint)
	_board_view.move_finished.connect(_on_move_finished)
	_board_view.move_blocked.connect(_on_move_blocked)
	_board_view.vehicle_touched.connect(_hide_bubble)
	_board_view.exit_animation_finished.connect(_show_result)
	(%ResumeButton as Button).pressed.connect(_close_pause)
	(%PauseRestartButton as Button).pressed.connect(_restart_from_pause)
	(%PauseLevelsButton as Button).pressed.connect(_leave_to_levels)
	(%PauseMenuButton as Button).pressed.connect(_leave_to_menu)
	_complete_panel.next_pressed.connect(_play_next)
	_complete_panel.replay_pressed.connect(_replay)
	_complete_panel.levels_pressed.connect(_leave_to_levels)
	SceneRouter.back_requested.connect(_on_back_requested)
	get_viewport().size_changed.connect(_update_layout)

	_level = LevelLoader.load_level(SceneRouter.current_level)
	if _level == null:
		_hud.show_message("This level could not be opened.")
		_hud.set_buttons(false, false)
		return
	_board = BoardState.new(_level)
	_background.set_place(PlaceCatalog.place_of(_level.id))
	_hud.show_level(_level.id)
	_start_attempt()
	_update_layout()


func _exit_tree() -> void:
	# A running search must end before its data is freed.
	if _solver_task != -1:
		WorkerThreadPool.wait_for_task_completion(_solver_task)
		_solver_task = -1


func _start_attempt() -> void:
	_board.reset()
	_history.clear()
	_board_view.show_board(_board)
	_state = State.PLAYING
	_refresh_hud()
	_show_bubble()
	if _level.id == 1:
		_show_next_step(true)


func _refresh_hud() -> void:
	var is_playing: bool = _state == State.PLAYING
	_board_view.is_input_enabled = is_playing and not _pause_panel.visible
	_hud.set_buttons(is_playing, _history.size() > 0)
	_hud.show_moves(_history.size(), SaveManager.best_moves_of(_level.id))
	_hud.show_hint_price(SaveManager.hint_price(_level.id))


func _on_move_finished(vehicle_index: int, from_position: int, to_position: int) -> void:
	_history.add(vehicle_index, from_position, to_position)
	_board_view.hide_hint()
	_hud.show_message("")
	AudioManager.play("slide")
	if _board.is_solved():
		_win()
		return
	_refresh_hud()
	if _level.id == 1:
		_show_next_step(true)


func _on_move_blocked() -> void:
	AudioManager.play("blocked")
	AudioManager.vibrate(25)


func _undo() -> void:
	if _state != State.PLAYING:
		return
	_board_view.cancel_drag()
	var vehicle_index: int = _history.undo_on(_board)
	if vehicle_index == BoardState.NO_VEHICLE:
		return
	AudioManager.play("undo")
	_board_view.hide_hint()
	_board_view.refresh_vehicle(vehicle_index)
	_refresh_hud()
	if _level.id == 1:
		_show_next_step(true)


func _restart() -> void:
	if _state != State.PLAYING:
		return
	AudioManager.play("undo")
	_hud.show_message("")
	_start_attempt()


func _ask_for_hint() -> void:
	if _state != State.PLAYING:
		return
	_board_view.cancel_drag()
	if SaveManager.coins < SaveManager.hint_price(_level.id):
		AudioManager.play("blocked")
		_hud.show_message("Not enough coins for a hint yet.", 2.5)
		return
	_hide_bubble()
	_state = State.THINKING
	_refresh_hud()
	_hud.show_message("Thinking...")
	# The search runs next to the game, so the screen never freezes.
	var copy: BoardState = _board.duplicate_board()
	_solver_task = WorkerThreadPool.add_task(_solve_in_background.bind(copy))
	while not WorkerThreadPool.is_task_completed(_solver_task):
		await get_tree().process_frame
		if not is_inside_tree():
			return
	WorkerThreadPool.wait_for_task_completion(_solver_task)
	_solver_task = -1
	_state = State.PLAYING
	_hud.show_message("")
	if _solution.is_solvable and SaveManager.pay_for_hint(_level.id):
		AudioManager.play("hint")
		_board_view.show_hint(_solution.moves[0].x, _solution.moves[0].y, false)
	_refresh_hud()


func _solve_in_background(board: BoardState) -> void:
	_solution = PuzzleSolver.solve(board)


## Used by the tutorial. Level 1 is so small that this takes no visible time.
func _show_next_step(with_hand: bool) -> void:
	var solution: PuzzleSolver.Solution = PuzzleSolver.solve(_board)
	if solution.is_solvable:
		_board_view.show_hint(solution.moves[0].x, solution.moves[0].y, with_hand)


func _win() -> void:
	_state = State.WON
	var moves: int = _history.size()
	var stars: int = ScoreRules.stars_for(moves, _level.optimal_moves)
	# Saved before the animation, so closing the app now loses nothing.
	var coins_earned: int = SaveManager.complete_level(_level.id, moves, stars)
	_complete_panel.prepare(_level.id, moves, SaveManager.best_moves_of(_level.id), stars, coins_earned)
	_refresh_hud()
	AudioManager.play("engine")
	_board_view.play_exit_animation()


func _show_result() -> void:
	AudioManager.play("win")
	AudioManager.vibrate(60)
	_complete_panel.open()


func _show_bubble() -> void:
	if _bubble_tween != null:
		_bubble_tween.kill()
	_bubble_label.text = _level.neighbor_line
	if _level.id == 1:
		_bubble_label.text = "Slide the cars and get me to the exit!"
	elif _level.id == 2:
		_bubble_label.text = "Clear a path for the long truck first."
	_bubble.modulate.a = 1.0
	_bubble.visible = true
	_bubble.position = _board_view.area_of(BoardState.TARGET, _board.positions[BoardState.TARGET]).position + Vector2(10, -118)
	if _level.id > TUTORIAL_LEVELS:
		_bubble_tween = create_tween()
		_bubble_tween.tween_interval(2.5)
		_bubble_tween.tween_property(_bubble, "modulate:a", 0.0, 0.4)
		_bubble_tween.tween_callback(_bubble.hide)


func _hide_bubble() -> void:
	if _bubble_tween != null:
		_bubble_tween.kill()
	_bubble.visible = false


func _open_pause() -> void:
	if _state == State.WON:
		return
	AudioManager.play("button")
	_board_view.cancel_drag()
	_pause_panel.visible = true
	_board_view.is_input_enabled = false


func _close_pause() -> void:
	AudioManager.play("button")
	_pause_panel.visible = false
	if _level != null:
		_refresh_hud()


func _restart_from_pause() -> void:
	_close_pause()
	_restart()


func _on_back_requested() -> void:
	if _state == State.WON:
		_leave_to_levels()
	elif _pause_panel.visible:
		_close_pause()
	else:
		_open_pause()


func _play_next() -> void:
	SceneRouter.go_to_game(_level.id + 1)


func _replay() -> void:
	SceneRouter.go_to_game(_level.id)


func _leave_to_levels() -> void:
	SceneRouter.go_to_level_select()


func _leave_to_menu() -> void:
	SceneRouter.go_to_main_menu()


## Fits the shops and the board between the top rows and the bottom buttons.
func _update_layout() -> void:
	# The containers need a moment to take their new size.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var area: Rect2 = _hud.board_area()
	var zoom: float = minf(area.size.x / BLOCK_SIZE.x, area.size.y / BLOCK_SIZE.y)
	var top: float = area.position.y + (area.size.y - BLOCK_SIZE.y * zoom) / 2.0
	var left: float = (area.size.x - BLOCK_SIZE.x * zoom) / 2.0
	_board_view.scale = Vector2.ONE * zoom
	_board_view.position = Vector2(left + BOARD_LEFT * zoom, top + (SHOPS_HEIGHT + SIDEWALK_GAP) * zoom)
	_background.set_street(top + SHOPS_HEIGHT * zoom, zoom)
