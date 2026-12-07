class_name Session
extends RefCounted

signal crashed

const NO_FOOD := Vector2i(-1, -1)

const POWERUP_SECONDS := 6.0  # how long an effect lasts
const POWERUP_DELAY := 8.0  # pause before the next power-up appears

var powerups := Powerups.new()
var board: Board
var dragon: Dragon
var food := NO_FOOD
var score := 0
var started := false
var over := false
var powerup := ""  # kind sitting on the board, "" when none
var powerup_cell := Vector2i.ZERO
var effect := ""  # kind currently active, "" when none
var effect_left := 0.0
var spawn_in := POWERUP_DELAY
var rng := RandomNumberGenerator.new()


func _init(grid_size: Vector2i, level_board: Board = null) -> void:
	if level_board == null:
		board = Board.bordered(grid_size)
	else:
		board = level_board

	dragon = Dragon.new(board.size)
	rng.seed = 121
	_place_food()


func turn(direction: Vector2i) -> void:
	if over:
		return

	started = true
	dragon.turn(direction)


func tick() -> void:
	if not started or over:
		return

	var old_tail: Vector2i = dragon.body.back()
	dragon.tick()

	var head := dragon.body[0]
	if board.is_solid(head) or head in dragon.body.slice(1):
		over = true
		crashed.emit()
		return

	if head == food:
		dragon.body.append(old_tail)
		score += 1
		_place_food()


func _place_food() -> void:
	var free_cells: Array[Vector2i] = []
	for cell: Vector2i in board.tiles:
		if not board.is_solid(cell) and cell not in dragon.body:
			free_cells.append(cell)

	if free_cells.is_empty():
		food = NO_FOOD
	else:
		food = free_cells[rng.randi_range(0, free_cells.size() - 1)]


func update_powerups(delta: float) -> void:
	if not started or over:
		return
	effect_left -= delta
	if effect_left <= 0.0:
		effect = ""
	if powerup == "":
		spawn_in -= delta
		if spawn_in <= 0.0:
			_spawn_powerup()
	elif dragon.body[0] == powerup_cell:
		effect = powerup
		effect_left = POWERUP_SECONDS
		powerup = ""
		spawn_in = POWERUP_DELAY


func _spawn_powerup() -> void:
	var cell := Vector2i(randi_range(0, board.size.x - 1), randi_range(0, board.size.y - 1))
	if board.kind_at(cell) == "wall" or cell == food or cell in dragon.body:
		return  # unlucky pick; try again next frame
	powerup = powerups.pickups.keys().pick_random()
	powerup_cell = cell
