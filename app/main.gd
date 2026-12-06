## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

# const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer

const BASE_TICK_SECONDS := 0.15
const WATER_TICK_SECONDS := 0.08
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const POWERUP_SECONDS := 6.0  # how long an effect lasts
const POWERUP_DELAY := 8.0  # pause before the next power-up appears
const POWERUPS := {  # kit mesh name -> {label, tick speed multiplier}
	"shrimp": {"label": "Shrimp Rush", "speed": 0.6},  # shorter tick = faster
	"octopus": {"label": "Octopus Ink", "speed": 1.7},  # longer tick = slow motion
}
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var tick_seconds := BASE_TICK_SECONDS
var session: Session
var level_files: PackedStringArray = []
var level_index := 0
var stage: Stage
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var food_model := MeshInstance3D.new()
var score_label := Label.new()
var status_label := Label.new()
var board: Board
var powerup_model := MeshInstance3D.new()
var powerup := ""  # kind sitting on the board, "" when none
var powerup_cell := Vector2i.ZERO
var effect := ""  # kind currently active, "" when none
var effect_left := 0.0
var spawn_in := POWERUP_DELAY
var _clock := 0.0
var _shake := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	for filename in DirAccess.get_files_at("res://levels"):
		if filename.ends_with(".txt"):
			level_files.append(filename)
	level_files.sort()
	add_child(camera)

	food_model.mesh = meshes["food"]
	add_child(food_model)

	powerup_model.visible = false
	add_child(powerup_model)

	add_child(score_label)
	score_label.position = Vector2(16, 16)
	score_label.add_theme_constant_override("outline_size", 4)

	add_child(status_label)
	status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	status_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	status_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.add_theme_constant_override("outline_size", 3)

	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.20, 0.20, 0.20, 0.60)
	background.set_corner_radius_all(10)
	background.content_margin_left = 24
	background.content_margin_right = 24
	background.content_margin_top = 14
	background.content_margin_bottom = 14
	status_label.add_theme_stylebox_override("normal", background)
	score_label.add_theme_stylebox_override("normal", background)

	get_viewport().size_changed.connect(_update_status_size)
	_update_status_size()

	_restart()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_N:
			level_index = (level_index + 1) % level_files.size()
			_restart()
			return
	if session.over:
		if event.is_action_pressed("ui_accept"):
			_restart()
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	if not session.over:
		_clock += delta
		while _clock >= tick_seconds:
			_clock -= tick_seconds
			var was_over := session.over
			session.tick()
			water_boost()
			_draw_dragon()
			_draw_food_and_score()
			if session.over and not was_over:
				_on_crash()
				break

	_update_powerups(delta)
	_follow(delta)


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	if _shake > 0.0:
		_shake = max(0.0, _shake - delta * 2.5)
		camera.position += Vector3(
			randf_range(-0.35, 0.35) * _shake, 0.0, randf_range(-0.35, 0.35) * _shake
		)

	camera.look_at(camera.position - CAMERA_OFFSET)


func _on_crash() -> void:
	_shake = 1.0
	for i in session.dragon.body.size():
		segments[i].rotation.x = randf_range(-0.06, 0.06)
		segments[i].rotation.z = randf_range(-0.06, 0.06)
	status_label.text = (
		"CRASHED!\n\nFinal Score: %d\nPress Space or Enter to play again" % session.score
	)
	status_label.visible = true


func _restart() -> void:
	if level_files.is_empty():
		push_error("No .txt levels found in res://levels")
		set_process(false)
		set_process_unhandled_input(false)
		return

	var path := "res://levels/" + level_files[level_index]
	board = Level.load_board(path)
	if board == null:
		push_error("Could not load level: " + path)
		set_process(false)
		set_process_unhandled_input(false)
		return

	session = Session.new(board.size, board)

	if stage != null:
		remove_child(stage)
		stage.queue_free()
	stage = Stage.new(board.tiles, meshes)
	add_child(stage)

	tick_seconds = BASE_TICK_SECONDS
	effect = ""
	powerup = ""
	powerup_model.visible = false
	spawn_in = POWERUP_DELAY
	_clock = 0.0
	_shake = 0.0
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET
	_sync_all()


func _update_status_size() -> void:
	var height := get_viewport().get_visible_rect().size.y
	var font_size := clampi(roundi(height * 0.05), 24, 48)
	status_label.add_theme_font_size_override("font_size", font_size)
	score_label.add_theme_font_size_override("font_size", font_size)


func _sync_all() -> void:
	var level_name := level_files[level_index].get_basename()
	status_label.text = "%s\nArrow keys to begin · N for next level" % level_name
	status_label.visible = true
	_draw_food_and_score()
	_draw_dragon()


func _draw_food_and_score() -> void:
	if session.started and not session.over:
		status_label.visible = false
	food_model.visible = session.food != Session.NO_FOOD
	if food_model.visible:
		food_model.position = _center(session.food)
	score_label.text = "Score: %d" % session.score
	if effect != "":
		score_label.text += "   %s %ds" % [POWERUPS[effect]["label"], ceili(effect_left)]


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation = Vector3(0, placed[i][1] * PI / 2, 0)


func water_boost() -> void:
	var head := session.dragon.body[0]
	tick_seconds = (
		WATER_TICK_SECONDS if session.board.kind_at(head) == "water" else BASE_TICK_SECONDS
	)
	if effect != "":
		tick_seconds *= POWERUPS[effect]["speed"]


func _update_powerups(delta: float) -> void:
	if not session.started or session.over:
		return
	effect_left -= delta
	if effect_left <= 0.0:
		effect = ""
	if powerup == "":
		spawn_in -= delta
		if spawn_in <= 0.0:
			_spawn_powerup()
	elif session.dragon.body[0] == powerup_cell:
		effect = powerup
		effect_left = POWERUP_SECONDS
		powerup = ""
		powerup_model.visible = false
		spawn_in = POWERUP_DELAY


func _spawn_powerup() -> void:
	var cell := Vector2i(randi_range(0, board.size.x - 1), randi_range(0, board.size.y - 1))
	if board.kind_at(cell) == "wall" or cell == session.food or cell in session.dragon.body:
		return  # unlucky pick; try again next frame
	powerup = POWERUPS.keys().pick_random()
	powerup_cell = cell
	powerup_model.mesh = meshes[powerup]
	powerup_model.position = _center(cell)
	powerup_model.visible = true


func _tile_at(cell: Vector2i):
	return session.board.tiles[cell.y][cell.x]


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
