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
const CACTUS_COVERAGE := 0.10
const CACTUS_TEXTURE := preload("res://assets/temp/cactus/cactus.png")
const DIRECTIONS := [
	Vector2i.RIGHT,
	Vector2i.LEFT,
	Vector2i.UP,
	Vector2i.DOWN
]

var secret_door_position: Vector2i
var has_secret_door := false
var secret_door: StaticBody2D

@export var explosion_range := 1
@onready var burning_bush_tscn = preload("res://scenes/burning_bush.tscn")
@onready var secret_door_tscn = preload("res://scenes/magic-door.tscn")


func _ready() -> void:
	generate_breakable_blocks()
	place_cacti_on_unbreakable_cells()
	place_secret_door()


func place_cacti_on_unbreakable_cells() -> void:
	var unbreakable_cells: Array[Vector2i] = []
	var map_bounds := get_used_rect()

	for cell in get_used_cells():
		var is_inside_border := (
			cell.x > map_bounds.position.x
			and cell.x < map_bounds.end.x - 1
			and cell.y > map_bounds.position.y
			and cell.y < map_bounds.end.y - 1
		)
		var is_alternating_wall := cell.x % 2 == 0 and cell.y % 2 == 0

		if (
			get_cell_source_id(cell) == UNBREAKABLE_CELL_SOURCE_ID
			and is_inside_border
			and is_alternating_wall
		):
			unbreakable_cells.append(cell)

	unbreakable_cells.shuffle()
	var cactus_amount := roundi(unbreakable_cells.size() * CACTUS_COVERAGE)

	for index in range(cactus_amount):
		var cactus := Sprite2D.new()
		cactus.texture = CACTUS_TEXTURE
		cactus.position = map_to_local(unbreakable_cells[index])
		cactus.z_index = 1
		add_child(cactus)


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
	if has_secret_door and cell == secret_door_position:
		reveal_secret_door()
	
	set_cell(
		cell,
		GROUND_SOURCE_ID,
		Vector2i.ZERO
	)
	
	return true


func reveal_secret_door() -> void:
	secret_door.reveal()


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


func place_secret_door() -> void:
	var bush_positions: Array[Vector2i] = []
	
	for row in range(MAP_WIDTH):
		for column in range(MAP_HEIGHT):
			var cell := Vector2i(row, column)
			if is_bush(cell):
				bush_positions.append(cell)
	if bush_positions.is_empty():
		return
		
	secret_door_position = bush_positions.pick_random()
	has_secret_door = true
	if has_secret_door:
		draw_secret_door()


func draw_secret_door() -> void:
	secret_door = secret_door_tscn.instantiate()
	secret_door.position = map_to_local(secret_door_position)
	secret_door.visible = false
	add_child(secret_door)


func is_bush(cell_position) -> bool:
	return get_cell_source_id(cell_position) == BREAKABLE_CELL_SOURCE_ID
