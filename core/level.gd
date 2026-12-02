class_name Level
extends RefCounted

const LEGEND := {
	"#": "wall",
	".": "floor",
	"~": "water",
}


static func load_board(path: String) -> Board:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null

	var board := Board.new()
	var y := 0

	while file.get_position() < file.get_length():
		var row := file.get_line()

		if y == 0:
			board.size.x = row.length()
		if row.is_empty() or row.length() != board.size.x:
			return null

		for x in row.length():
			var symbol := row[x]
			if not LEGEND.has(symbol):
				return null
			board.tiles[Vector2i(x, y)] = LEGEND[symbol]

		y += 1

	if y == 0:
		return null

	board.size.y = y
	return board
