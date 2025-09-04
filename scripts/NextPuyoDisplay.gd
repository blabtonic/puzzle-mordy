extends Node2D

const CELL_SIZE := 16
const DISPLAY_OFFSET := Vector2(8, 8)

var puyo_scene := preload("res://scenes/Puyo.tscn")
var next_colors := []
var display_puyos := []

func _ready() -> void:
	clear_display()

func set_next_colors(color1: int, color2: int) -> void:
	next_colors = [color1, color2]
	update_display()

func update_display() -> void:
	clear_display()
	
	if next_colors.size() != 2:
		return
	
	var puyo1 = puyo_scene.instantiate()
	puyo1.color = next_colors[0]
	puyo1.position = DISPLAY_OFFSET + Vector2(CELL_SIZE / 2, 0)
	add_child(puyo1)
	display_puyos.append(puyo1)
	
	var puyo2 = puyo_scene.instantiate()
	puyo2.color = next_colors[1]
	puyo2.position = DISPLAY_OFFSET + Vector2(CELL_SIZE / 2, CELL_SIZE)
	add_child(puyo2)
	display_puyos.append(puyo2)

func clear_display() -> void:
	for puyo in display_puyos:
		puyo.queue_free()
	display_puyos.clear()
