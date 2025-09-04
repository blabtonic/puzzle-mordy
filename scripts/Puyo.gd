extends Node2D

@export var red_texture: Texture2D
@export var green_texture: Texture2D
@export var teal_texture: Texture2D
@export var peach_texture: Texture2D

var color: int = 0 : set = set_color
var grid_x: int = 0
var grid_y: int = 0

# Initialize the puyo sprite with the correct texture when ready
func _ready() -> void:
	update_texture()

# Update the sprite texture based on the current color value
func update_texture() -> void:
	if not has_node("Sprite2D"):
		return
	var sprite = $Sprite2D
	match color:
		0:
			sprite.texture = red_texture
		1:
			sprite.texture = green_texture
		2:
			sprite.texture = teal_texture
		3:
			sprite.texture = peach_texture

# Set the puyo color and update its visual appearance
func set_color(new_color: int) -> void:
	color = new_color
	if is_inside_tree():
		update_texture()
