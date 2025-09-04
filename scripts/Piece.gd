extends Node2D
class_name TetrisPiece

var piece_data := []
var piece_type := 0
var rotation_state := 0
var grid_position: Vector2i = Vector2i(0, 0)
var ball_sprites: Array[Sprite2D] = []

const CELL_SIZE := 16

const PIECES := [
	[[1,1,1,1]],
	[[1,1],[1,1]],
	[[1,1,1],[0,1,0]],
	[[1,1,1],[1,0,0]],
	[[1,1,1],[0,0,1]],
	[[0,1,1],[1,1,0]],
	[[1,1,0],[0,1,1]]
]

const BALL_TEXTURES := [
	"res://assets/ball-pieces/RED-BALL.png",
	"res://assets/ball-pieces/GREEN-BALL.png",
	"res://assets/ball-pieces/TEAL-BALL.png",
	"res://assets/ball-pieces/PEACH-BALL.png"
]

func initialize(type: int) -> void:
	piece_type = type
	piece_data = PIECES[type % PIECES.size()]
	create_ball_sprites()
	
func create_ball_sprites() -> void:
	for sprite: Sprite2D in ball_sprites:
		sprite.queue_free()
	ball_sprites.clear()
	
	var texture_index: int = piece_type % BALL_TEXTURES.size()
	var texture: Texture2D = load(BALL_TEXTURES[texture_index])
	
	for y: int in range(piece_data.size()):
		for x: int in range(piece_data[y].size()):
			if piece_data[y][x] == 1:
				var sprite: Sprite2D = Sprite2D.new()
				sprite.texture = texture
				sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sprite.position = Vector2(x * CELL_SIZE, y * CELL_SIZE)
				add_child(sprite)
				ball_sprites.append(sprite)

func rotate_piece() -> void:
	if piece_type == 1:
		return
		
	var rotated: Array = []
	var rows: int = piece_data.size()
	var cols: int = piece_data[0].size()
	
	for i: int in range(cols):
		var new_row: Array = []
		for j: int in range(rows - 1, -1, -1):
			if j < piece_data.size() and i < piece_data[j].size():
				new_row.append(piece_data[j][i])
			else:
				new_row.append(0)
		rotated.append(new_row)
	
	piece_data = rotated
	rotation_state = (rotation_state + 1) % 4
	create_ball_sprites()

func get_blocks() -> Array[Vector2i]:
	var blocks: Array[Vector2i] = []
	for y: int in range(piece_data.size()):
		for x: int in range(piece_data[y].size()):
			if piece_data[y][x] == 1:
				blocks.append(Vector2i(x, y))
	return blocks
