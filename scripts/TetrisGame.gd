extends Node2D

const GRID_WIDTH = 10
const GRID_HEIGHT = 20
const CELL_SIZE = 16
const FALL_SPEED = 1.0

var grid: Array = []
var current_piece: TetrisPiece = null
var next_piece_type: int = 0
var score: int = 0
var level: int = 1
var lines_cleared: int = 0
var fall_timer: float = 0.0
var game_over: bool = false
var placed_balls: Array[Sprite2D] = []

@onready var piece_container: Node2D = $GameBoard/PieceContainer
@onready var grid_container: Node2D = $GameBoard/GridContainer
@onready var next_piece_display: Node2D = $NextPieceDisplay
@onready var score_label: Label = $ScoreLabel
@onready var level_label: Label = $LevelLabel
@onready var game_timer: Timer = $GameTimer

const PieceScene = preload("res://scripts/Piece.gd")

func _ready() -> void:
	initialize_grid()
	spawn_new_piece()
	game_timer.wait_time = FALL_SPEED / level
	
func initialize_grid() -> void:
	grid.clear()
	for y: int in range(GRID_HEIGHT):
		var row: Array = []
		for x: int in range(GRID_WIDTH):
			row.append(0)
		grid.append(row)

func spawn_new_piece() -> void:
	current_piece = TetrisPiece.new()
	current_piece.initialize(randi() % 7)
	current_piece.grid_position = Vector2i(GRID_WIDTH / 2 - 1, 0)
	piece_container.add_child(current_piece)
	update_piece_position()
	
	if not is_valid_position(current_piece.grid_position, current_piece.get_blocks()):
		game_over = true
		print("Game Over! Final Score: ", score)

func update_piece_position() -> void:
	current_piece.position = Vector2(
		current_piece.grid_position.x * CELL_SIZE,
		current_piece.grid_position.y * CELL_SIZE
	)

func _input(event: InputEvent) -> void:
	if game_over:
		if event.is_action_pressed("ui_accept"):
			restart_game()
		return
		
	if event.is_action_pressed("ui_left"):
		move_piece(Vector2i(-1, 0))
	elif event.is_action_pressed("ui_right"):
		move_piece(Vector2i(1, 0))
	elif event.is_action_pressed("ui_down"):
		move_piece(Vector2i(0, 1))
	elif event.is_action_pressed("ui_up"):
		rotate_current_piece()
	elif event.is_action_pressed("ui_accept"):
		drop_piece()

func move_piece(direction: Vector2i) -> bool:
	var new_position: Vector2i = current_piece.grid_position + direction
	if is_valid_position(new_position, current_piece.get_blocks()):
		current_piece.grid_position = new_position
		update_piece_position()
		return true
	return false

func rotate_current_piece() -> void:
	var old_data: Array = current_piece.piece_data.duplicate()
	current_piece.rotate_piece()
	
	if not is_valid_position(current_piece.grid_position, current_piece.get_blocks()):
		var kick_offsets: Array[Vector2i] = [
			Vector2i(0, 0), Vector2i(-1, 0), Vector2i(1, 0),
			Vector2i(0, -1), Vector2i(-1, -1), Vector2i(1, -1)
		]
		
		var valid_position_found: bool = false
		for offset: Vector2i in kick_offsets:
			var test_position: Vector2i = current_piece.grid_position + offset
			if is_valid_position(test_position, current_piece.get_blocks()):
				current_piece.grid_position = test_position
				update_piece_position()
				valid_position_found = true
				break
		
		if not valid_position_found:
			current_piece.piece_data = old_data
			current_piece.create_ball_sprites()

func is_valid_position(pos: Vector2i, blocks: Array[Vector2i]) -> bool:
	for block: Vector2i in blocks:
		var grid_x: int = pos.x + block.x
		var grid_y: int = pos.y + block.y
		
		if grid_x < 0 or grid_x >= GRID_WIDTH:
			return false
		if grid_y >= GRID_HEIGHT:
			return false
		if grid_y >= 0 and grid[grid_y][grid_x] != 0:
			return false
	return true

func drop_piece() -> void:
	while move_piece(Vector2i(0, 1)):
		pass
	place_piece()

func place_piece() -> void:
	var blocks: Array[Vector2i] = current_piece.get_blocks()
	var texture_index: int = current_piece.piece_type % TetrisPiece.BALL_TEXTURES.size()
	var texture: Texture2D = load(TetrisPiece.BALL_TEXTURES[texture_index])
	
	for block: Vector2i in blocks:
		var grid_x: int = current_piece.grid_position.x + block.x
		var grid_y: int = current_piece.grid_position.y + block.y
		
		if grid_y >= 0 and grid_y < GRID_HEIGHT and grid_x >= 0 and grid_x < GRID_WIDTH:
			grid[grid_y][grid_x] = current_piece.piece_type + 1
			
			var sprite: Sprite2D = Sprite2D.new()
			sprite.texture = texture
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.position = Vector2(grid_x * CELL_SIZE, grid_y * CELL_SIZE)
			grid_container.add_child(sprite)
			placed_balls.append(sprite)
	
	current_piece.queue_free()
	check_lines()
	spawn_new_piece()

func check_lines() -> void:
	var lines_to_clear: Array[int] = []
	
	for y: int in range(GRID_HEIGHT):
		var full_line: bool = true
		for x: int in range(GRID_WIDTH):
			if grid[y][x] == 0:
				full_line = false
				break
		if full_line:
			lines_to_clear.append(y)
	
	if lines_to_clear.size() > 0:
		clear_lines(lines_to_clear)
		score += lines_to_clear.size() * 100 * level
		lines_cleared += lines_to_clear.size()
		
		if lines_cleared >= level * 10:
			level += 1
			game_timer.wait_time = FALL_SPEED / level
			level_label.text = "Level: " + str(level)
		
		score_label.text = "Score: " + str(score)

func clear_lines(lines: Array[int]) -> void:
	for y: int in lines:
		for x: int in range(GRID_WIDTH):
			grid[y][x] = 0
	
	for sprite: Sprite2D in placed_balls:
		var grid_y: int = int(sprite.position.y / CELL_SIZE)
		if grid_y in lines:
			sprite.queue_free()
	
	placed_balls = placed_balls.filter(func(sprite: Sprite2D) -> bool:
		return sprite != null and not sprite.is_queued_for_deletion()
	)
	
	lines.sort()
	lines.reverse()
	
	for line: int in lines:
		for y: int in range(line, 0, -1):
			for x: int in range(GRID_WIDTH):
				grid[y][x] = grid[y - 1][x]
		
		for x: int in range(GRID_WIDTH):
			grid[0][x] = 0
	
	for sprite: Sprite2D in placed_balls:
		var grid_y: int = int(sprite.position.y / CELL_SIZE)
		var drops: int = 0
		for line: int in lines:
			if grid_y < line:
				drops += 1
		sprite.position.y += drops * CELL_SIZE

func restart_game() -> void:
	game_over = false
	score = 0
	level = 1
	lines_cleared = 0
	score_label.text = "Score: 0"
	level_label.text = "Level: 1"
	
	for sprite: Sprite2D in placed_balls:
		sprite.queue_free()
	placed_balls.clear()
	
	initialize_grid()
	spawn_new_piece()

func _on_game_timer_timeout() -> void:
	if not game_over:
		if not move_piece(Vector2i(0, 1)):
			place_piece()
