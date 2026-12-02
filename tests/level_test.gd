extends "res://tests/test_case.gd"


func test_tide_pool_loads_from_text() -> void:
	var board := Level.load_board("res://levels/01_tide_pool.txt")
	assert_true(board != null)
	if board == null:
		return

	assert_eq(board.size, Vector2i(28, 18))
	assert_eq(board.kind_at(Vector2i(0, 0)), "wall")
	assert_eq(board.kind_at(Vector2i(3, 2)), "water")
	assert_eq(board.kind_at(Vector2i(8, 5)), "floor")


func test_every_level_loads_with_a_clear_start() -> void:
	var level_count := 0

	for filename in DirAccess.get_files_at("res://levels"):
		if not filename.ends_with(".txt"):
			continue

		level_count += 1
		var board := Level.load_board("res://levels/" + filename)
		if board == null:
			failures.append("Could not load " + filename)
			continue

		var dragon := Dragon.new(board.size)
		for cell in dragon.body:
			if board.is_solid(cell):
				failures.append("%s: starting body is blocked at %s" % [filename, cell])

	assert_true(level_count >= 3)


func test_session_uses_the_loaded_level() -> void:
	var board := Level.load_board("res://levels/01_tide_pool.txt")
	assert_true(board != null)
	if board == null:
		return

	var session := Session.new(board.size, board)

	assert_eq(session.board, board)
	assert_eq(session.board.kind_at(Vector2i(3, 2)), "water")
	assert_eq(session.dragon.body[0], Vector2i(14, 9))
	assert_true(not session.board.is_solid(session.food))
	assert_true(session.food not in session.dragon.body)
