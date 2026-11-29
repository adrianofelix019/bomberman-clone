class_name GameMap
extends TileMapLayer

const BUSH_ON_FIRE_SOURCE_ID := 4
const BREAKABLE_CELL_SOURCE_ID := 3
const GROUND_SOURCE_ID := 0
const BREAKABLE_TILE := Vector2i(0, 0)
const UNBREAKABLE_CELL_SOURCE_ID := 1
const MAP_WIDTH := 18
const MAP_HEIGHT := 16
const BREAK_AMOUNT := 35
const DIRECTIONS := [
	Vector2i.RIGHT,
	Vector2i.LEFT,
	Vector2i.UP,
	Vector2i.DOWN
]

@export var explosion_range := 1
@onready var burning_bush_tscn = preload("res://scenes/burning_bush.tscn")


func _ready() -> void:
	generate_breakable_blocks()


func generate_breakable_blocks() -> void:
	var possible_cells: Array[Vector2i] = []
	
	for y in range(1, MAP_HEIGHT - 1):
		for x in range(1, MAP_WIDTH - 1):
			var cell := Vector2i(x, y)
			
			if get_cell_source_id(cell) == UNBREAKABLE_CELL_SOURCE_ID:
				continue
			
			if is_player_spawn_area(cell):
				continue

			possible_cells.append(cell)
	possible_cells.shuffle()
	
	var amount = min(BREAK_AMOUNT, possible_cells.size())
	for index: int in range(amount):
		set_cell(
			possible_cells[index],
			 BREAKABLE_CELL_SOURCE_ID,
			 BREAKABLE_TILE
		)


func is_player_spawn_area(cell: Vector2i) -> bool:
	var spawn := Vector2i(1, 1)
	
	return (
		cell == spawn
		or cell == spawn + Vector2i.RIGHT
		or cell == spawn + Vector2i.LEFT
	)


func destroy_breakable_block(cell: Vector2i) -> bool:
	var cell_source_id := get_cell_source_id(cell)
	
	if cell_source_id != BREAKABLE_CELL_SOURCE_ID:
		return false
	
	set_bush_on_fire(cell)
	
	set_cell(
		cell,
		GROUND_SOURCE_ID,
		Vector2i.ZERO
	)
	
	return true


func get_explosion_cells(origin: Vector2i) -> Array[Vector2i]:
	var explosions_cells: Array[Vector2i] = [origin]
	
	for direction in DIRECTIONS:
		for i in range(1, explosion_range + 1):
			var cell = origin + direction * i
			
			if is_explosion_blocked(cell):
				break
			
			explosions_cells.append(cell)
			
			if get_cell_source_id(cell) == BREAKABLE_CELL_SOURCE_ID:
				break
	
	return explosions_cells


func is_explosion_blocked(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) == UNBREAKABLE_CELL_SOURCE_ID


func set_bush_on_fire(cell: Vector2i) -> void:
	var fire_bush: Area2D = burning_bush_tscn.instantiate()
	
	fire_bush.global_position = to_global(
		map_to_local(cell)
	)
	
	get_parent().add_child(fire_bush)
	
