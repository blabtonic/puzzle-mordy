extends Node2D

const GRID_WIDTH := 7
const GRID_HEIGHT := 12
const CELL_SIZE := 16
const FALL_SPEED := 2
const MATCH_COUNT := 4

var puyo_scene := preload("res://scenes/Puyo.tscn")
var next_display_scene := preload("res://scenes/NextPuyoDisplay.tscn")

var grid := []
var current_pair := []
var falling_puyos := []
var score := 0
var game_over := false
var fall_timer := 0.0
var next_pair_colors := []
var next_display: Node2D

enum PuyoColor {
	RED,
	GREEN,
	TEAL,
	PEACH
}

# Initialize the game when the scene is ready
func _ready() -> void:
	initialize_grid()
	setup_next_display()
	generate_next_pair()
	spawn_new_pair()

# Create an empty 2D grid array to track puyo positions
func initialize_grid() -> void:
	grid.clear()
	for x in range(GRID_WIDTH):
		var column = []
		for y in range(GRID_HEIGHT):
			column.append(null)
		grid.append(column)

# Setup the next puyo display this is the next display not the node attached wtf?
func setup_next_display() -> void:
	next_display = next_display_scene.instantiate()
	next_display.position = Vector2(202,40)
	add_child(next_display)

# Generate colors for the next pair
func generate_next_pair() -> void:
	next_pair_colors = [randi() % 4, randi() % 4]
	if next_display:
		next_display.set_next_colors(next_pair_colors[0], next_pair_colors[1])

# Spawn a new pair of puyos at the top center of the grid
func spawn_new_pair() -> void:
	if game_over:
		return
	
	var puyo1 = create_puyo(next_pair_colors[0] if next_pair_colors.size() > 0 else randi() % 4)
	var puyo2 = create_puyo(next_pair_colors[1] if next_pair_colors.size() > 1 else randi() % 4)
	
	puyo1.grid_x = GRID_WIDTH / 2
	puyo1.grid_y = 0
	puyo2.grid_x = GRID_WIDTH / 2
	puyo2.grid_y = 1
	
	position_puyo(puyo1)
	position_puyo(puyo2)
	
	current_pair = [puyo1, puyo2]
	
	generate_next_pair()
	
	if not can_place_at(puyo1.grid_x, puyo1.grid_y) or not can_place_at(puyo2.grid_x, puyo2.grid_y):
		game_over = true
		print("Game Over!")

# Create a new puyo instance with the specified color
func create_puyo(color_index) -> Node2D:
	var puyo = puyo_scene.instantiate()
	puyo.color = color_index
	$GameBoard.add_child(puyo)
	return puyo

# Update the visual position of a puyo based on its grid coordinates
func position_puyo(puyo) -> void:
	puyo.position = Vector2(puyo.grid_x * CELL_SIZE, puyo.grid_y * CELL_SIZE)

# Check if a grid position is valid and empty
func can_place_at(x, y) -> bool:
	if x < 0 or x >= GRID_WIDTH or y < 0 or y >= GRID_HEIGHT:
		return false
	return grid[x][y] == null

# Main game loop - handle input and automatic falling
func _process(delta) -> void:
	if game_over or current_pair.is_empty():
		return
	
	handle_input()
	
	fall_timer += delta
	if fall_timer >= 1.0 / FALL_SPEED:
		fall_timer = 0.0
		update_falling_puyos()

# Process player input for movement and rotation
func handle_input() -> void:
	if Input.is_action_just_pressed("LEFT"):
		move_pair(-1, 0)
	elif Input.is_action_just_pressed("RIGHT"):
		move_pair(1, 0)
	elif Input.is_action_just_pressed("DOWN"):
		update_falling_puyos()
	elif Input.is_action_just_pressed("TURN"):
		rotate_pair()

# Move the current falling pair horizontally or vertically
func move_pair(dx, dy) -> void:
	var can_move = true
	for puyo in current_pair:
		if not can_place_at(puyo.grid_x + dx, puyo.grid_y + dy):
			can_move = false
			break
	
	if can_move:
		for puyo in current_pair:
			puyo.grid_x += dx
			puyo.grid_y += dy
			position_puyo(puyo)

# Rotate the second puyo around the first puyo (90 degrees clockwise)
func rotate_pair() -> void:
	if current_pair.size() != 2:
		return
	
	var puyo1 = current_pair[0]
	var puyo2 = current_pair[1]
	
	var dx = puyo2.grid_x - puyo1.grid_x
	var dy = puyo2.grid_y - puyo1.grid_y
	
	var new_dx = -dy
	var new_dy = dx
	
	var new_x = puyo1.grid_x + new_dx
	var new_y = puyo1.grid_y + new_dy
	
	if can_place_at(new_x, new_y):
		puyo2.grid_x = new_x
		puyo2.grid_y = new_y
		position_puyo(puyo2)

# Update the falling puyos, check for landing, and trigger chain reactions
func update_falling_puyos() -> void:
	var landed = false
	
	for puyo in current_pair:
		if not can_place_at(puyo.grid_x, puyo.grid_y + 1):
			landed = true
			break
	
	if landed:
		for puyo in current_pair:
			grid[puyo.grid_x][puyo.grid_y] = puyo
		current_pair.clear()
		
		apply_gravity()
		check_matches()
		spawn_new_pair()
	else:
		for puyo in current_pair:
			puyo.grid_y += 1
			position_puyo(puyo)

# Make all floating puyos fall down until they land
func apply_gravity() -> void:
	var something_fell = true
	while something_fell:
		something_fell = false
		for x in range(GRID_WIDTH):
			for y in range(GRID_HEIGHT - 2, -1, -1):
				if grid[x][y] != null and grid[x][y + 1] == null:
					grid[x][y + 1] = grid[x][y]
					grid[x][y] = null
					grid[x][y + 1].grid_y = y + 1
					position_puyo(grid[x][y + 1])
					something_fell = true

# Find and remove groups of 4+ connected puyos of the same color
func check_matches() -> void:
	var to_remove = []
	var visited = {}
	
	for x in range(GRID_WIDTH):
		for y in range(GRID_HEIGHT):
			if grid[x][y] != null and not visited.has(Vector2(x, y)):
				var group = find_connected_group(x, y, grid[x][y].color, visited)
				if group.size() >= MATCH_COUNT:
					to_remove.append_array(group)
	
	if to_remove.size() > 0:
		remove_puyos(to_remove)
		score += to_remove.size() * 100
		$ScoreLabel.text = str(score).pad_zeros(8)
		apply_gravity()
		check_matches()

# Find all puyos connected to the given position with the same color
func find_connected_group(x, y, color, visited) -> Array:
	var group = []
	var stack = [Vector2(x, y)]
	
	while stack.size() > 0:
		var pos = stack.pop_back()
		var px = int(pos.x)
		var py = int(pos.y)
		
		if visited.has(pos):
			continue
		
		if px < 0 or px >= GRID_WIDTH or py < 0 or py >= GRID_HEIGHT:
			continue
		
		if grid[px][py] == null or grid[px][py].color != color:
			continue
		
		visited[pos] = true
		group.append(pos)
		
		stack.append(Vector2(px + 1, py))
		stack.append(Vector2(px - 1, py))
		stack.append(Vector2(px, py + 1))
		stack.append(Vector2(px, py - 1))
	
	return group

# Remove puyos at the specified grid positions
func remove_puyos(positions):
	for pos in positions:
		var x = int(pos.x)
		var y = int(pos.y)
		if grid[x][y] != null:
			grid[x][y].queue_free()
			grid[x][y] = null

# Timer callback (currently unused)
func _on_timer_timeout() -> void:
	pass
